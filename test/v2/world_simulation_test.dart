import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/application/character_engine.dart';
import 'package:storyloom/v2/domain/character_profile.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/narrative_models.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/simulation_models.dart';
import 'package:storyloom/v2/domain/world_event.dart';
import 'package:storyloom/v2/domain/world_records.dart';
import 'package:storyloom/v2/domain/world_simulation.dart';
import 'package:storyloom/v2/domain/world_state.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_catalog.dart';

const _engine = WorldSimulation();
String _actor(int index) => 'npc:${index.toString().padLeft(2, '0')}';

ScenarioDefinition _fixture({
  int actors = 3,
  Map<String, Object?> config = const {},
  bool beliefs = false,
}) => ScenarioDefinition(
  id: 'simulation-fixture',
  revision: 1,
  title: 'Simulation fixture',
  rating: AudienceRating.general,
  rpgEnabled: false,
  actors: [
    for (var i = 0; i < actors; i++)
      ScenarioEntity(
        id: _actor(i),
        name: 'Actor $i',
        source: {
          'character': {
            'ageYears': 25,
            'initialLocationId': 'hall',
            'goals': [
              {
                'id': 'repair',
                'objective': 'Repair the lantern.',
                'priority': 60,
                'activity': 'work',
                'public': true,
              },
            ],
            if (beliefs && i == 0) 'knowledge': ['The north bridge is closed.'],
            if (beliefs && i == 0) 'secrets': ['SECRET_MEETING'],
          },
        },
      ),
  ],
  locations: [
    for (final id in ['hall', 'garden', 'vault'])
      ScenarioEntity(id: id, name: id, source: {}),
  ],
  source: {'worldSimulation': config},
);

WorldState _initial(
  ScenarioDefinition scenario, {
  bool active = false,
  String playerLocation = 'hall',
  ExperienceMode mode = ExperienceMode.livingWorld,
}) {
  var state = WorldState.initial(
    scenario,
    mode: mode,
    playerName: 'Player',
    randomSeed: 7,
  );
  state = reduceWorld(
    state,
    const CharacterEngine().bootstrap(scenario, state, 1),
  );
  return reduceWorld(state, [
    WorldEvent.moveActor('player', playerLocation),
    if (active) ...[
      WorldEvent.updateCharacterGoal(
        _actor(0),
        'repair',
        GoalStatus.active,
        0,
        1,
        'setup',
      ),
      WorldEvent.setCharacterActivity(
        _actor(0),
        CharacterActivity.work,
        1,
        'setup',
      ),
    ],
  ]);
}

({WorldState state, List<WorldEvent> events}) _turn(
  ScenarioDefinition scenario,
  WorldState before, {
  required int minutes,
  required int revision,
  PlayerAction? action,
  List<WorldEvent> preparation = const [],
  int simulationRulesVersion = legacySimulationRulesVersion,
}) {
  final prefix = [
    if (minutes > 0) WorldEvent.advanceTime(minutes),
    ...preparation,
  ];
  final planned = reduceWorld(before, prefix);
  final simulation = _engine.plan(
    scenario: scenario,
    before: before,
    planned: planned,
    action:
        action ??
        (minutes > 0
            ? PlayerAction.wait(minutes)
            : PlayerAction.continueStory()),
    revision: revision,
    requestId: 'request-$revision',
    simulationRulesVersion: simulationRulesVersion,
  );
  return (state: reduceWorld(planned, simulation), events: simulation);
}

Map<String, Object?> _task({
  String location = 'hall',
  int duration = 30,
  Map<String, Object?> extra = const {},
}) => {
  'id': 'repair-task',
  'actorId': _actor(0),
  'goalId': 'repair',
  'locationId': location,
  'durationMinutes': duration,
  'progress': 25,
  'completionFacts': {'lantern': 'repaired'},
  'publicNotice': 'The lantern is repaired.',
  ...extra,
};

void main() {
  test('old snapshots remain unchanged and scheduler clocks are immutable and bounded', () {
    final scenario = _fixture();
    final before = _initial(scenario);
    final encoded = canonicalJson(before.toJson());
    expect(before.toJson().containsKey('simulation'), isFalse);
    expect(
      canonicalJson(WorldState.fromJson(before.toJson()).toJson()),
      encoded,
    );
    final state = SimulationState(
      revision: 2,
      minute: 15,
      actorMinutes: {_actor(1): 0, _actor(0): 15},
      taskMinutes: {'task': 0},
    );
    expect(state.actorMinutes.keys, [_actor(0), _actor(1)]);
    expect(
      canonicalJson(SimulationState.fromJson(state.toJson()).toJson()),
      canonicalJson(state.toJson()),
    );
    expect(() => state.actorMinutes[_actor(2)] = 15, throwsUnsupportedError);
    expect(
      () =>
          SimulationState(revision: 1, minute: 1, actorMinutes: {_actor(0): 2}),
      throwsFormatException,
    );
    expect(
      () => SimulationState(revision: 0, minute: 0),
      throwsFormatException,
    );
    expect(
      () => SimulationState(revision: 1, minute: 0, nextActorIndex: 257),
      throwsFormatException,
    );
    expect(canonicalJson(before.toJson()), encoded);
  });

  test('opening, metadata, zero elapsed time and Character Mode do no autonomous work', () {
    final scenario = _fixture(
      config: {
        'timedEvents': [
          {
            'id': 'due',
            'dueMinute': 0,
            'facts': {'deadline': 'passed'},
          },
        ],
      },
    );
    final before = _initial(scenario);
    expect(
      _turn(
        scenario,
        before,
        minutes: 0,
        revision: 2,
        action: PlayerAction.opening(),
      ).events,
      isEmpty,
    );
    expect(_turn(scenario, before, minutes: 0, revision: 2).events, isEmpty);
    expect(
      _turn(
        scenario,
        before,
        minutes: 0,
        revision: 2,
        action: PlayerAction.chooseArc('some-arc', ArcChoice.defer),
      ).events,
      isEmpty,
    );
    final focused = _initial(scenario, mode: ExperienceMode.character);
    expect(_turn(scenario, focused, minutes: 60, revision: 2).events, isEmpty);
    expect(before.scheduled, isEmpty);
    expect(before.simulation, isNull);
  });

  test('due boundaries preserve unknown queues and only visible public notices reach player', () {
    final scenario = _fixture(
      config: {
        'timedEvents': [
          {
            'id': 'bell',
            'dueMinute': 15,
            'facts': {'bell': 'rang'},
            'publicNotice': 'The hall bell rings.',
            'witnessLocationId': 'hall',
          },
          {
            'id': 'secret',
            'dueMinute': 16,
            'facts': {'hidden': 'SECRET_OUTCOME'},
            'publicNotice': 'A vault door opens.',
            'witnessLocationId': 'vault',
          },
        ],
      },
    );
    var before = _initial(scenario);
    before = reduceWorld(before, [
      WorldEvent.schedule(
        ScheduledWorldEvent(
          id: 'legacy-queue',
          dueMinute: 0,
          kind: 'legacy.unknown',
          payload: {'data': 'untouched'},
        ),
      ),
    ]);
    var turn = _turn(scenario, before, minutes: 14, revision: 2);
    expect(turn.state.facts, isEmpty);
    expect(turn.state.scheduled, hasLength(3));
    expect(
      turn.events.where((e) => e.kind == WorldEventKind.schedule),
      hasLength(2),
    );
    turn = _turn(scenario, turn.state, minutes: 1, revision: 3);
    expect(turn.state.facts['bell'], 'rang');
    expect(turn.state.facts.containsKey('hidden'), isFalse);
    final player = turn.state.knowledge.values
        .where((k) => k.holderId == 'player')
        .toList();
    expect(player.single.claim, 'The hall bell rings.');
    expect(player.single.origin, KnowledgeOrigin.witnessed);
    expect(player.single.source, 'turn:request-3');
    turn = _turn(scenario, turn.state, minutes: 1, revision: 4);
    expect(turn.state.facts['hidden'], 'SECRET_OUTCOME');
    expect(
      turn.state.knowledge.values
          .where((k) => k.holderId == 'player')
          .any((k) => k.claim.contains('vault')),
      isFalse,
    );
    expect(turn.state.scheduled.keys, ['legacy-queue']);
    expect(turn.state.actorLocations['player'], 'hall');
    expect(turn.state.randomState, before.randomState);
  });

  test('overdue bootstrap preserves authored chronology rather than alphabetical ID order', () {
    final scenario = _fixture(
      config: {
        'timedEvents': [
          {
            'id': 'z-open',
            'dueMinute': 10,
            'facts': {'door': 'open'},
          },
          {
            'id': 'a-close',
            'dueMinute': 20,
            'facts': {'door': 'closed'},
          },
        ],
      },
    );
    final turn = _turn(scenario, _initial(scenario), minutes: 30, revision: 2);
    expect(turn.state.facts['door'], 'closed');
    expect(
      turn.events
          .where((e) => e.kind == WorldEventKind.resolveScheduled)
          .map((e) => e.data['id']),
      ['world:timed:z-open', 'world:timed:a-close'],
    );
  });

  test(
    'fixed due budget retains backlog and one-shot definitions never reseed',
    () {
      final scenario = _fixture(
        config: {
          'timedEvents': [
            for (var i = 0; i < 10; i++)
              {
                'id': 'event-${i.toString().padLeft(2, '0')}',
                'dueMinute': i + 1,
                'facts': {'outcome-$i': 'done'},
              },
            {
              'id': 'future',
              'dueMinute': 60,
              'facts': {'future': 'done'},
            },
          ],
        },
      );
      var turn = _turn(scenario, _initial(scenario), minutes: 30, revision: 2);
      expect(
        turn.events.where((e) => e.kind == WorldEventKind.resolveScheduled),
        hasLength(WorldSimulation.maxDueEvents),
      );
      expect(turn.state.facts, hasLength(8));
      expect(turn.state.scheduled, hasLength(3));
      turn = _turn(scenario, turn.state, minutes: 1, revision: 3);
      expect(turn.state.facts, hasLength(10));
      expect(turn.state.scheduled.keys, ['world:timed:future']);
      expect(
        turn.events.any((e) => e.kind == WorldEventKind.schedule),
        isFalse,
      );
      turn = _turn(scenario, turn.state, minutes: 29, revision: 4);
      expect(turn.state.scheduled, isEmpty);
      expect(turn.state.facts, hasLength(11));
    },
  );

  test('explicit dialogue defers a whole conflicting event without blocking unrelated work', () {
    final scenario = _fixture(
      config: {
        'timedEvents': [
          {
            'id': 'depart',
            'dueMinute': 1,
            'facts': {'departed': 'yes'},
            'moves': [
              {'actorId': _actor(1), 'locationId': 'garden'},
            ],
            'activities': [
              {'actorId': _actor(1), 'activity': 'travel'},
            ],
          },
          {
            'id': 'unrelated',
            'dueMinute': 1,
            'facts': {'bell': 'rang'},
          },
        ],
      },
    );
    var turn = _turn(
      scenario,
      _initial(scenario),
      minutes: 1,
      revision: 2,
      action: PlayerAction.sayTo(_actor(1), 'Hello.'),
    );
    expect(turn.state.actorLocations[_actor(1)], 'hall');
    expect(turn.state.characters[_actor(1)]?.activity, CharacterActivity.idle);
    expect(turn.state.facts.containsKey('departed'), isFalse);
    expect(turn.state.facts['bell'], 'rang');
    expect(turn.state.scheduled.keys, ['world:timed:depart']);
    turn = _turn(scenario, turn.state, minutes: 1, revision: 3);
    expect(turn.state.actorLocations[_actor(1)], 'garden');
    expect(
      turn.state.characters[_actor(1)]?.activity,
      CharacterActivity.travel,
    );
    expect(turn.state.facts['departed'], 'yes');
    expect(turn.state.scheduled, isEmpty);
  });

  test('round-robin actor budget is fair and short turns accumulate fictional time', () {
    final scenario = _fixture(actors: 12);
    var state = _initial(scenario);
    for (var revision = 2; revision <= 15; revision++) {
      state = _turn(scenario, state, minutes: 1, revision: revision).state;
    }
    expect(state.minute, 14);
    expect(state.simulation!.actorMinutes.values.every((m) => m == 0), isTrue);
    state = _turn(scenario, state, minutes: 1, revision: 16).state;
    expect(
      state.simulation!.actorMinutes.values.where((m) => m == 15),
      hasLength(8),
    );
    final next = _turn(scenario, state, minutes: 15, revision: 17).state;
    expect(next.simulation!.actorMinutes.values.every((m) => m > 0), isTrue);
    expect(
      next.simulation!.actorMinutes.values.where((m) => m == 30),
      hasLength(8),
    );
    final longWait = _turn(scenario, next, minutes: 1440, revision: 18).state;
    expect(
      longWait.simulation!.actorMinutes.values.where((m) => m == 1470),
      hasLength(8),
    );
  });

  test('daily routines select the current segment and wrap at midnight', () {
    final scenario = _fixture(
      config: {
        'routines': [
          {
            'actorId': _actor(0),
            'segments': [
              {'minuteOfDay': 0, 'locationId': 'hall', 'activity': 'work'},
              {'minuteOfDay': 720, 'locationId': 'garden', 'activity': 'rest'},
              {'minuteOfDay': 1380, 'locationId': 'vault', 'activity': 'rest'},
            ],
          },
        ],
      },
    );
    var state = _turn(
      scenario,
      _initial(scenario),
      minutes: 730,
      revision: 2,
    ).state;
    expect(state.actorLocations[_actor(0)], 'garden');
    expect(state.characters[_actor(0)]?.activity, CharacterActivity.rest);
    state = _turn(scenario, state, minutes: 700, revision: 3).state;
    expect(state.actorLocations[_actor(0)], 'vault');
    state = _turn(scenario, state, minutes: 30, revision: 4).state;
    expect(state.actorLocations[_actor(0)], 'hall');
    expect(state.characters[_actor(0)]?.activity, CharacterActivity.work);
    expect(state.actorLocations['player'], 'hall');
  });

  test('authored tasks require continuous work and advance only one bounded step per turn', () {
    final scenario = _fixture(
      beliefs: true,
      config: {
        'tasks': [
          _task(
            extra: {
              'requiresFacts': {'materials': 'ready'},
              'requiresKnowledge': ['The north bridge is closed.'],
            },
          ),
        ],
      },
    );
    var state = reduceWorld(_initial(scenario, active: true), [
      WorldEvent.setFact('materials', 'ready'),
    ]);
    state = _turn(scenario, state, minutes: 15, revision: 2).state;
    expect(state.characters[_actor(0)]!.goals['repair']!.progress, 0);
    state = _turn(scenario, state, minutes: 15, revision: 3).state;
    expect(state.characters[_actor(0)]!.goals['repair']!.progress, 25);
    state = _turn(scenario, state, minutes: 30, revision: 4).state;
    expect(state.characters[_actor(0)]!.goals['repair']!.progress, 50);
    state = _turn(scenario, state, minutes: 1440, revision: 5).state;
    expect(state.characters[_actor(0)]!.goals['repair']!.progress, 75);
    state = _turn(scenario, state, minutes: 30, revision: 6).state;
    expect(
      state.characters[_actor(0)]!.goals['repair']!.status,
      GoalStatus.completed,
    );
    expect(state.facts['lantern'], 'repaired');
    expect(
      state.knowledge.values
          .where((k) => k.holderId == 'player')
          .any((k) => k.claim == 'The lantern is repaired.'),
      isTrue,
    );
    final after = _turn(scenario, state, minutes: 30, revision: 7);
    expect(
      after.events.where((e) => e.kind == WorldEventKind.updateCharacterGoal),
      isEmpty,
    );
  });

  test('a long wait crossing routine rest cannot award work merely from matching endpoints', () {
    final scenario = _fixture(
      config: {
        'tasks': [_task()],
        'routines': [
          {
            'actorId': _actor(0),
            'segments': [
              {'minuteOfDay': 0, 'locationId': 'hall', 'activity': 'work'},
              {'minuteOfDay': 720, 'locationId': 'garden', 'activity': 'rest'},
            ],
          },
        ],
      },
    );
    var state = _turn(
      scenario,
      _initial(scenario, active: true),
      minutes: 1440,
      revision: 2,
    ).state;
    expect(state.actorLocations[_actor(0)], 'hall');
    expect(state.characters[_actor(0)]!.activity, CharacterActivity.work);
    expect(state.characters[_actor(0)]!.goals['repair']!.progress, 0);
    state = _turn(scenario, state, minutes: 30, revision: 3).state;
    expect(state.characters[_actor(0)]!.goals['repair']!.progress, 25);
  });

  test('arrival, missing requirements, and idle routine time cannot award work retroactively', () {
    final scenario = _fixture(
      config: {
        'tasks': [_task(location: 'garden')],
      },
    );
    var state = _initial(scenario, active: true);
    state = _turn(
      scenario,
      state,
      minutes: 60,
      revision: 2,
      preparation: [WorldEvent.moveActor(_actor(0), 'garden')],
    ).state;
    expect(state.characters[_actor(0)]!.goals['repair']!.progress, 0);
    state = _turn(scenario, state, minutes: 15, revision: 3).state;
    expect(state.characters[_actor(0)]!.goals['repair']!.progress, 0);
    state = _turn(scenario, state, minutes: 15, revision: 4).state;
    expect(state.characters[_actor(0)]!.goals['repair']!.progress, 25);

    final gated = _fixture(
      config: {
        'tasks': [
          _task(
            extra: {
              'requiresFacts': {'materials': 'ready'},
            },
          ),
        ],
      },
    );
    var waiting = _turn(
      gated,
      _initial(gated, active: true),
      minutes: 60,
      revision: 2,
    ).state;
    waiting = _turn(
      gated,
      waiting,
      minutes: 60,
      revision: 3,
      preparation: [WorldEvent.setFact('materials', 'ready')],
    ).state;
    expect(waiting.characters[_actor(0)]!.goals['repair']!.progress, 0);
    waiting = _turn(gated, waiting, minutes: 30, revision: 4).state;
    expect(waiting.characters[_actor(0)]!.goals['repair']!.progress, 25);

    final idle = _fixture(
      config: {
        'tasks': [_task()],
        'routines': [
          {
            'actorId': _actor(0),
            'segments': [
              {'minuteOfDay': 0, 'locationId': 'hall', 'activity': 'idle'},
            ],
          },
        ],
      },
    );
    final idleState = _turn(
      idle,
      _initial(idle, active: true),
      minutes: 1440,
      revision: 2,
    ).state;
    expect(idleState.characters[_actor(0)]!.goals['repair']!.progress, 0);
  });

  test(
    'NPC encounters are bounded, spaced, nonromantic, and exclude busy actors',
    () {
      final scenario = _fixture(actors: 6);
      final initial = _initial(scenario);
      var turn = _turn(scenario, initial, minutes: 5, revision: 2);
      expect(turn.state.relationships, isEmpty);
      turn = _turn(scenario, turn.state, minutes: 10, revision: 3);
      expect(
        turn.events.where((e) => e.kind == WorldEventKind.socialInteraction),
        hasLength(8),
      );
      expect(
        turn.state.relationships.values.every(
          (e) => e.dimensions['attraction'] == 0,
        ),
        isTrue,
      );
      final old = turn
          .state
          .relationships[canonicalJson([_actor(0), _actor(1)])]!
          .toJson();
      turn = _turn(scenario, turn.state, minutes: 1, revision: 4);
      expect(
        canonicalJson(
          turn.state.relationships[canonicalJson([_actor(0), _actor(1)])]!
              .toJson(),
        ),
        canonicalJson(old),
      );
      expect(
        turn.events
            .where((e) => e.kind == WorldEventKind.socialInteraction)
            .length,
        lessThanOrEqualTo(8),
      );

      final busy = _fixture(
        config: {
          'routines': [
            {
              'actorId': _actor(0),
              'segments': [
                {'minuteOfDay': 0, 'locationId': 'hall', 'activity': 'work'},
              ],
            },
            {
              'actorId': _actor(1),
              'segments': [
                {'minuteOfDay': 0, 'locationId': 'hall', 'activity': 'rest'},
              ],
            },
            {
              'actorId': _actor(2),
              'segments': [
                {'minuteOfDay': 0, 'locationId': 'hall', 'activity': 'travel'},
              ],
            },
          ],
        },
      );
      expect(
        _turn(
          busy,
          _initial(busy),
          minutes: 60,
          revision: 2,
        ).state.relationships,
        isEmpty,
      );
    },
  );

  test('version two spreads encounters across distinct NPCs and rotates partners', () {
    final scenario = _fixture(actors: 6);
    final initial = _initial(scenario);
    final before = canonicalJson(initial.toJson());
    final legacy = _turn(scenario, initial, minutes: 15, revision: 2);
    final current = _turn(scenario, initial, minutes: 15, revision: 2,
      simulationRulesVersion: currentSimulationRulesVersion);
    List<WorldEvent> encounters(List<WorldEvent> events) => events
        .where((event) => event.kind == WorldEventKind.socialInteraction).toList();
    final first = encounters(current.events);
    expect(first, hasLength(6));
    expect(first.map((event) => event.data['from']).toSet(), hasLength(6));
    expect(encounters(legacy.events), hasLength(8));
    expect(encounters(legacy.events).map((event) => event.data['from']).toSet().length,
      lessThan(8));
    final next = _turn(scenario, current.state, minutes: 15, revision: 3,
      simulationRulesVersion: currentSimulationRulesVersion);
    final nextPairs = encounters(next.events)
        .map((event) => canonicalJson([event.data['from'], event.data['to']])).toSet();
    final firstPairs = first.map((event) =>
      canonicalJson([event.data['from'], event.data['to']])).toSet();
    expect(nextPairs.difference(firstPairs), isNotEmpty);
    final replay = _turn(scenario, initial, minutes: 15, revision: 2,
      simulationRulesVersion: currentSimulationRulesVersion);
    expect(canonicalJson(replay.events.map((e) => e.toJson()).toList()),
      canonicalJson(current.events.map((e) => e.toJson()).toList()));
    expect(canonicalJson(initial.toJson()), before);
  });

  test('version two prioritizes current public news over old lore without remote leakage', () {
    final scenario = _fixture(actors: 2, beliefs: true);
    final initial = _initial(scenario, playerLocation: 'garden');
    final news = WorldEvent.recordKnowledge(KnowledgeRecord(
      id: 'world:request-2:notice:bridge:witness:0',
      holderId: _actor(0), claim: 'The bridge has reopened.',
      source: 'turn:request-2', confidence: 100, origin: KnowledgeOrigin.witnessed,
    ));
    final legacy = _turn(scenario, initial, minutes: 15, revision: 2,
      preparation: [news]);
    final current = _turn(scenario, initial, minutes: 15, revision: 2,
      preparation: [news], simulationRulesVersion: currentSimulationRulesVersion);
    final oldReport = legacy.state.knowledge.values.singleWhere((k) =>
      k.holderId == _actor(1) && k.origin == KnowledgeOrigin.reported);
    final newReport = current.state.knowledge.values.singleWhere((k) =>
      k.holderId == _actor(1) && k.origin == KnowledgeOrigin.reported);
    expect(oldReport.claim, 'The north bridge is closed.');
    expect(newReport.claim, 'The bridge has reopened.');
    expect(newReport.sourceKnowledgeId, 'world:request-2:notice:bridge:witness:0');
    expect(current.state.knowledge.values.where((k) => k.holderId == 'player'), isEmpty);
    expect(current.state.knowledge.values.where((k) => k.isSecret), hasLength(1));
  });

  test('rumors use only pre-encounter sources and never transmit secrets or private remote changes', () {
    final scenario = _fixture(beliefs: true);
    final before = _initial(scenario);
    final turn = _turn(scenario, before, minutes: 15, revision: 2);
    final reports = turn.state.knowledge.values
        .where((k) => k.origin == KnowledgeOrigin.reported)
        .toList();
    expect(reports, isNotEmpty);
    expect(
      reports.every((k) => before.knowledge.containsKey(k.sourceKnowledgeId)),
      isTrue,
    );
    expect(
      reports.every((k) => k.claim == 'The north bridge is closed.'),
      isTrue,
    );
    expect(reports.every((k) => k.confidence == 80), isTrue);
    expect(reports.where((k) => k.holderId == 'player'), hasLength(1));
    expect(turn.state.knowledge.values.where((k) => k.isSecret), hasLength(1));
    final remote = _turn(
      scenario,
      _initial(scenario, playerLocation: 'garden'),
      minutes: 15,
      revision: 2,
    ).state;
    expect(
      remote.knowledge.values.where((k) => k.holderId == 'player'),
      isEmpty,
    );
    expect(
      remote.knowledge.values.where(
        (k) => k.origin == KnowledgeOrigin.reported,
      ),
      isNotEmpty,
    );
  });

  test('a witnessed offscreen completion can be reported later without leaking its private facts', () {
    final scenario = _fixture(
      config: {
        'tasks': [_task(duration: 15)],
      },
    );
    var state = _initial(scenario, active: true, playerLocation: 'garden');
    for (var revision = 2; revision <= 5; revision++) {
      state = _turn(scenario, state, minutes: 15, revision: revision).state;
    }
    expect(state.facts['lantern'], 'repaired');
    expect(
      state.knowledge.values.where((k) => k.holderId == 'player'),
      isEmpty,
    );
    final witness = state.knowledge.values.singleWhere(
      (k) => k.claim == 'The lantern is repaired.',
    );
    expect(witness.holderId, _actor(0));
    expect(witness.origin, KnowledgeOrigin.witnessed);
    state = _turn(
      scenario,
      state,
      minutes: 15,
      revision: 6,
      preparation: [WorldEvent.moveActor('player', 'hall')],
    ).state;
    final learned = state.knowledge.values.singleWhere(
      (k) => k.holderId == 'player',
    );
    expect(learned.claim, witness.claim);
    expect(learned.origin, KnowledgeOrigin.reported);
    expect(learned.sourceKnowledgeId, witness.id);
    expect(learned.confidence, 90);
    expect(state.facts.keys, ['lantern']);
  });

  test('returning player can overhear a notice both NPCs already witnessed without duplicating their knowledge', () {
    final scenario = _fixture(
      actors: 2,
      config: {
        'timedEvents': [
          {
            'id': 'bell',
            'dueMinute': 15,
            'publicNotice': 'The hall bell rings.',
            'witnessLocationId': 'hall',
          },
        ],
      },
    );
    var state = _turn(
      scenario,
      _initial(scenario, playerLocation: 'garden'),
      minutes: 15,
      revision: 2,
    ).state;
    final witnesses = state.knowledge.values.toList();
    expect(witnesses, hasLength(2));
    expect(
      witnesses.every((k) => k.origin == KnowledgeOrigin.witnessed),
      isTrue,
    );
    expect(witnesses.every((k) => k.holderId != 'player'), isTrue);
    state = _turn(
      scenario,
      state,
      minutes: 15,
      revision: 3,
      preparation: [WorldEvent.moveActor('player', 'hall')],
    ).state;
    final reports = state.knowledge.values
        .where((k) => k.origin == KnowledgeOrigin.reported)
        .toList();
    expect(reports, hasLength(1));
    expect(reports.single.holderId, 'player');
    expect(reports.single.claim, 'The hall bell rings.');
    expect(reports.single.confidence, 90);
    expect(
      witnesses.any((k) => k.id == reports.single.sourceKnowledgeId),
      isTrue,
    );
    expect(
      state.knowledge.values.where((k) => k.holderId != 'player'),
      hasLength(2),
    );
  });

  test('delimited definition and request IDs cannot collide with witness knowledge suffixes', () {
    final scenario = _fixture(
      actors: 2,
      config: {
        'timedEvents': [
          {
            'id': 'a',
            'dueMinute': 15,
            'publicNotice': 'The bell rings.',
            'witnessLocationId': 'hall',
          },
          {
            'id': 'a:witness:0',
            'dueMinute': 15,
            'publicNotice': 'A second bell rings.',
            'witnessLocationId': 'hall',
          },
        ],
      },
    );
    final before = _initial(scenario);
    final planned = reduceWorld(before, [WorldEvent.advanceTime(15)]);
    final events = _engine.plan(
      scenario: scenario,
      before: before,
      planned: planned,
      action: PlayerAction.wait(15),
      revision: 2,
      requestId: 'request:with:colons',
    );
    final state = reduceWorld(planned, events);
    expect(state.knowledge, hasLength(6));
    expect(state.knowledge.keys.toSet(), hasLength(6));
    expect(
      state.knowledge.keys.every(
        (id) => id.startsWith('world:request%3Awith%3Acolons:'),
      ),
      isTrue,
    );
    expect(
      state.knowledge.values.where((k) => k.holderId == 'player'),
      hasLength(2),
    );
    final replayed = reduceWorld(
      planned,
      events.map((e) => WorldEvent.fromJson(e.toJson())),
    );
    expect(canonicalJson(replayed.toJson()), canonicalJson(state.toJson()));
  });

  test('typed authoring rejects player control, invalid references, duplicate tasks and excessive effects', () {
    final invalid = <Map<String, Object?>>[
      {
        'timedEvents': [
          {
            'id': 'player-move',
            'dueMinute': 1,
            'moves': [
              {'actorId': 'player', 'locationId': 'garden'},
            ],
          },
        ],
      },
      {
        'timedEvents': [
          {
            'id': 'missing',
            'dueMinute': 1,
            'moves': [
              {'actorId': _actor(0), 'locationId': 'nowhere'},
            ],
          },
        ],
      },
      {
        'timedEvents': [
          {
            'id': 'many',
            'dueMinute': 1,
            'facts': {for (var i = 0; i < 9; i++) 'fact-$i': 'value'},
          },
        ],
      },
      {
        'routines': [
          {
            'actorId': _actor(0),
            'segments': [
              {'minuteOfDay': 1440, 'locationId': 'hall', 'activity': 'work'},
            ],
          },
        ],
      },
      {
        'tasks': [
          _task(),
          _task(extra: {'id': 'second-task'}),
        ],
      },
      {
        'tasks': [
          _task(extra: {'progress': 26}),
        ],
      },
      {
        'tasks': [
          _task(extra: {'goalId': 'missing-goal'}),
        ],
      },
      {'forbiddenEffect': 'anything'},
    ];
    for (final config in invalid) {
      expect(
        () => WorldSimulationDefinition.fromScenario(_fixture(config: config)),
        throwsFormatException,
      );
    }
  });

  test('simulation event replay and retries are deterministic while branches remain isolated', () {
    final scenario = _fixture(
      config: {
        'timedEvents': [
          {
            'id': 'later',
            'dueMinute': 30,
            'facts': {'event': 'happened'},
          },
        ],
      },
    );
    final before = _initial(scenario, active: true);
    final original = canonicalJson(before.toJson());
    final first = _turn(scenario, before, minutes: 30, revision: 2);
    final retry = _turn(scenario, before, minutes: 30, revision: 2);
    expect(
      canonicalJson(first.events.map((e) => e.toJson()).toList()),
      canonicalJson(retry.events.map((e) => e.toJson()).toList()),
    );
    final replayed = reduceWorld(
      reduceWorld(before, [WorldEvent.advanceTime(30)]),
      first.events.map((e) => WorldEvent.fromJson(e.toJson())),
    );
    expect(
      canonicalJson(replayed.toJson()),
      canonicalJson(first.state.toJson()),
    );
    expect(
      canonicalJson(WorldState.fromJson(first.state.toJson()).toJson()),
      canonicalJson(first.state.toJson()),
    );
    final branch = _turn(scenario, before, minutes: 5, revision: 2).state;
    expect(branch.facts, isEmpty);
    expect(branch.scheduled, hasLength(1));
    expect(first.state.facts['event'], 'happened');
    expect(first.state.characters[_actor(0)]!.goals['repair']!.progress, 0);
    expect(canonicalJson(before.toJson()), original);
    expect(
      () => reduceWorld(first.state, [first.events.last]),
      throwsFormatException,
    );
  });

  test('all sixteen unchanged legacy scenarios accept bounded simulation without invented outcomes', () {
    final catalog = LegacyScenarioCatalog().load();
    expect(catalog, hasLength(16));
    for (final scenario in catalog) {
      final original = canonicalJson(scenario.toJson());
      var state = WorldState.initial(
        scenario,
        mode: ExperienceMode.story,
        playerName: 'Player',
        randomSeed: 1,
        adultOptIn: scenario.rating == AudienceRating.mature,
      );
      state = reduceWorld(
        state,
        const CharacterEngine().bootstrap(scenario, state, 1),
      );
      final turn = _turn(scenario, state, minutes: 15, revision: 2);
      expect(turn.state.facts, isEmpty);
      expect(turn.state.actorLocations['player'], isNull);
      expect(
        turn.state.characters.values
            .expand((c) => c.goals.values)
            .every((g) => g.progress == 0),
        isTrue,
      );
      expect(canonicalJson(scenario.toJson()), original);
    }
  });
}
