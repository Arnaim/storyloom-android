import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/character_engine.dart';
import 'package:storyloom/v2/application/local_turn_planner.dart';
import 'package:storyloom/v2/application/turn_context.dart';
import 'package:storyloom/v2/application/turn_journal.dart';
import 'package:storyloom/v2/domain/character_profile.dart';
import 'package:storyloom/v2/domain/experience_policy.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/narrative_models.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/world_event.dart';
import 'package:storyloom/v2/domain/world_state.dart';

const _planner = LocalTurnPlanner();
const _context = TurnContextBuilder();
final _profile = AiProfile(
  id: 'mode-fixture',
  provider: AiProvider.openRouter,
  model: 'openrouter/free',
  freeOnly: true,
);

String _id(int index) => 'npc:${index.toString().padLeft(2, '0')}';

ScenarioDefinition _scenario({
  int actors = 12,
  bool routines = false,
  bool goals = false,
  bool deadlines = false,
  bool arc = false,
  Set<String> remoteActors = const {},
  Map<String, Object?> experience = const {},
}) => ScenarioDefinition(
  id: 'mode-integration',
  revision: 1,
  title: 'Mode integration',
  rating: AudienceRating.general,
  rpgEnabled: false,
  actors: [
    for (var i = 0; i < actors; i++)
      ScenarioEntity(
        id: _id(i),
        name: 'Actor $i',
        source: {
          'character': {
            'ageYears': 25,
            'initialLocationId': remoteActors.contains(_id(i))
                ? 'vault'
                : 'hall',
            'public': {
              'description':
                  'Required profile for actor $i. ${'Distinct public detail. ' * 12}',
            },
            'knowledge': ['PRIVATE_KNOWLEDGE_$i'],
            'secrets': ['PRIVATE_SECRET_$i'],
            if (goals)
              'goals': [
                {
                  'id': 'goal',
                  'objective': 'PRIVATE_ACTIVE_GOAL_$i',
                  'priority': 50,
                  'public': true,
                  'activity': 'work',
                },
              ],
          },
        },
      ),
  ],
  locations: [
    for (final id in ['hall', 'garden', 'vault'])
      ScenarioEntity(id: id, name: id, source: {}),
  ],
  source: {
    'experience': {'entryLocationId': 'hall', ...experience},
    'worldSimulation': {
      if (routines)
        'routines': [
          for (var i = 0; i < actors; i++)
            {
              'actorId': _id(i),
              'segments': [
                {'minuteOfDay': 0, 'locationId': 'garden', 'activity': 'work'},
              ],
            },
        ],
      if (deadlines)
        'timedEvents': [
          for (var i = 0; i < 10; i++)
            {
              'id': 'deadline-${i.toString().padLeft(2, '0')}',
              'dueMinute': i + 1,
              'facts': {'deadline-$i': 'passed'},
            },
        ],
    },
    if (arc)
      'narrativeArcs': [
        {
          'id': 'favor',
          'publicTitle': 'An optional favor',
          'steps': [
            {
              'id': 'help',
              'publicHint': 'A favor is available.',
              'completeWhen': [
                {'kind': 'factEquals', 'key': 'favor_done', 'value': 'yes'},
              ],
            },
          ],
        },
      ],
  },
);

WorldState _genesis(ScenarioDefinition scenario, ExperienceMode mode) =>
    WorldState.initial(
      scenario,
      mode: mode,
      playerName: 'Player',
      randomSeed: 17,
    );

LocalTurnPlan _plan(
  ScenarioDefinition scenario,
  WorldState before,
  PlayerAction action,
  int revision,
) => _planner.plan(
  scenario: scenario,
  before: before,
  action: action,
  revision: revision,
  requestId: 'mode-$revision',
);

AiRequest _request(
  ScenarioDefinition scenario,
  WorldState before,
  WorldState planned,
  PlayerAction action,
  int revision, {
  int budget = 8000,
}) => _context.narration(
  intent: TurnIntent(
    requestId: 'mode-$revision',
    sourceId: 'root',
    expectedHead: revision - 1,
    action: action,
    profile: _profile,
    inputTokenBudget: budget,
  ),
  scenario: scenario,
  before: before,
  planned: planned,
  history: const [],
);

void main() {
  test('the shared planner applies distinct actor, encounter and goal budgets in each mode', () {
    final scenario = _scenario(
      routines: true,
      goals: true,
      experience: {'focusActorId': _id(0)},
    );
    final expected = <ExperienceMode, (int, int, int, int)>{
      ExperienceMode.character: (0, 0, 0, 1),
      ExperienceMode.story: (4, 2, 2, 4),
      ExperienceMode.livingWorld: (8, 4, 4, 4),
    };
    for (final entry in expected.entries) {
      final (actors, encounters, goals, profiles) = entry.value;
      final opened = _plan(
        scenario,
        _genesis(scenario, entry.key),
        PlayerAction.opening(),
        1,
      ).state;
      final action = PlayerAction.wait(15);
      final turn = _plan(scenario, opened, action, 2);
      expect(turn.state.minute, 15);
      expect(
        turn.state.actorLocations.entries.where(
          (e) => e.key != 'player' && e.value == 'garden',
        ),
        hasLength(actors),
      );
      expect(
        turn.events.where((e) => e.kind == WorldEventKind.setCharacterActivity),
        hasLength(actors),
      );
      expect(
        turn.events.where((e) => e.kind == WorldEventKind.updateCharacterGoal),
        hasLength(goals),
      );
      expect(
        turn.state.characters.values.where(
          (actor) => actor.activeGoalId != null,
        ),
        hasLength(goals),
      );
      expect(
        turn.state.characters.values
            .expand((actor) => actor.goals.values)
            .every((goal) => goal.progress == 0),
        isTrue,
      );
      expect(
        turn.events.where((e) => e.kind == WorldEventKind.socialInteraction),
        hasLength(encounters * 2),
      );
      if (entry.key == ExperienceMode.character) {
        expect(turn.state.simulation, isNull);
      } else {
        expect(
          turn.state.simulation!.actorMinutes.values.where(
            (minute) => minute == 15,
          ),
          hasLength(actors),
        );
      }
      final request = _request(scenario, opened, turn.state, action, 2);
      final data = decodeObject(request.messages.last.text);
      expect(data['narratorCharacterProfiles'], hasLength(profiles));
      expect(
        request.messages.first.text,
        contains(ModePolicy.forMode(entry.key).guidance),
      );
      expect(turn.state.randomState, opened.randomState);
    }
  });

  test('Story and Living World retain the same eight due outcomes and backlog despite different activity budgets', () {
    final scenario = _scenario(actors: 2, deadlines: true);
    final results = <String>[];
    for (final mode in [ExperienceMode.story, ExperienceMode.livingWorld]) {
      final opened = _plan(
        scenario,
        _genesis(scenario, mode),
        PlayerAction.opening(),
        1,
      ).state;
      final turn = _plan(scenario, opened, PlayerAction.wait(15), 2);
      expect(
        turn.events.where((e) => e.kind == WorldEventKind.resolveScheduled),
        hasLength(8),
      );
      expect(turn.state.facts, hasLength(8));
      expect(turn.state.scheduled, hasLength(2));
      results.add(
        canonicalJson({
          'facts': turn.state.facts,
          'queue': turn.state.scheduled.map(
            (id, event) => MapEntry(id, event.toJson()),
          ),
        }),
      );
      final next = _plan(scenario, turn.state, PlayerAction.wait(1), 3);
      expect(next.state.facts, hasLength(10));
      expect(next.state.scheduled, isEmpty);
    }
    expect(results[0], results[1]);
    final character = _plan(
      scenario,
      _genesis(scenario, ExperienceMode.character),
      PlayerAction.opening(),
      1,
    ).state;
    final quiet = _plan(scenario, character, PlayerAction.wait(15), 2).state;
    expect(quiet.minute, 15);
    expect(quiet.facts, isEmpty);
    expect(quiet.scheduled, isEmpty);
  });

  test('remote authored focus has exactly one required static profile without dynamic or knowledge leakage', () {
    final scenario = _scenario(
      actors: 2,
      goals: true,
      remoteActors: {_id(1)},
      experience: {'focusActorId': _id(1)},
    );
    var before = _plan(
      scenario,
      _genesis(scenario, ExperienceMode.character),
      PlayerAction.opening(),
      1,
    ).state;
    before = reduceWorld(before, [
      WorldEvent.updateCharacterGoal(
        _id(1),
        'goal',
        GoalStatus.active,
        0,
        1,
        'old-checkpoint',
      ),
      WorldEvent.setCharacterActivity(
        _id(1),
        CharacterActivity.work,
        1,
        'old-checkpoint',
      ),
    ]);
    final action = PlayerAction.say('Hello.');
    final planned = _plan(scenario, before, action, 2).state;
    final request = _request(scenario, before, planned, action, 2);
    final data = decodeObject(request.messages.last.text);
    final views = requireList(data['narratorCharacterProfiles'], 'profiles');
    expect(views, hasLength(1));
    final view = jsonObject(views.single);
    expect(view['id'], _id(1));
    expect(view['presence'], 'unconfirmed');
    expect(view['description'], startsWith('Required profile for actor 1.'));
    for (final field in [
      'activity',
      'mood',
      'tension',
      'energy',
      'hasOwnActiveGoal',
      'publicGoal',
      'sharedBeliefs',
      'relationshipGuidance',
    ]) {
      expect(
        view.containsKey(field),
        isFalse,
        reason: 'Remote $field must stay scoped',
      );
    }
    expect(request.messages.last.text, isNot(contains('PRIVATE_')));
    expect(planned.characters[_id(1)]!.activity, CharacterActivity.work);
    expect(
      planned.knowledge.keys.any((id) => id.startsWith('speech:mode-2:')),
      isFalse,
    );
    // With no history or optional memories, this boundary would fit only if
    // the required partner profile were silently dropped. It must fail.
    expect(
      () => _request(
        scenario,
        before,
        planned,
        action,
        2,
        budget: request.estimatedInputTokens - 1,
      ),
      throwsA(
        isA<AiFailure>().having(
          (error) => error.kind,
          'kind',
          AiFailureKind.budget,
        ),
      ),
    );
  });

  test(
    'implicit authored or sole-NPC focus never creates a remote speech channel',
    () {
      for (final authored in [true, false]) {
        final target = authored ? _id(1) : _id(0);
        final scenario = _scenario(
          actors: authored ? 2 : 1,
          remoteActors: {target},
          experience: {if (authored) 'focusActorId': target},
        );
        final opened = _plan(
          scenario,
          _genesis(scenario, ExperienceMode.character),
          PlayerAction.opening(),
          1,
        ).state;
        final action = PlayerAction.say('Can you hear this?');
        final policy = ExperiencePolicy.fromScenario(scenario);
        expect(policy.focusedActorId(opened, action), target);
        expect(
          const CharacterEngine().dialogueTarget(
            opened,
            action,
            focusActorId: target,
          ),
          isNull,
        );
        final turn = _plan(scenario, opened, action, 2);
        expect(
          turn.events.where((e) => e.kind == WorldEventKind.shareKnowledge),
          isEmpty,
        );
        expect(
          turn.events.where((e) => e.kind == WorldEventKind.socialInteraction),
          isEmpty,
        );
        expect(
          () => _plan(scenario, opened, PlayerAction.sayTo(target, 'Hello'), 2),
          throwsFormatException,
        );
      }
    },
  );

  test('an unfocused multi-character conversation does not infer a listener from free prose', () {
    final scenario = _scenario(actors: 2);
    final before = _plan(
      scenario,
      _genesis(scenario, ExperienceMode.character),
      PlayerAction.opening(),
      1,
    ).state;
    final action = PlayerAction.say('Actor 0 is standing in the hall.');
    final turn = _plan(scenario, before, action, 2);
    final data = decodeObject(
      _request(scenario, before, turn.state, action, 2).messages.last.text,
    );
    expect(data['conversationFocusId'], isNull);
    expect(data.containsKey('narratorCharacterProfiles'), isFalse);
    expect(
      turn.events.where((e) => e.kind == WorldEventKind.shareKnowledge),
      isEmpty,
    );
    final directed = _plan(
      scenario,
      before,
      PlayerAction.sayTo(_id(1), 'Hello'),
      2,
    );
    expect(
      directed.events.where((e) => e.kind == WorldEventKind.shareKnowledge),
      hasLength(1),
    );
  });

  test('opening entry is an event while planner enforces subsequent authored routes and action permissions', () {
    final scenario = _scenario(
      actors: 2,
      experience: {
        'allowedModes': ['story'],
        'allowedActions': ['say', 'move'],
        'allowedLocationIds': ['hall', 'garden'],
        'travelLinks': [
          {'from': 'hall', 'to': 'garden'},
        ],
      },
    );
    final initial = _genesis(scenario, ExperienceMode.story);
    final original = canonicalJson(initial.toJson());
    final opened = _plan(scenario, initial, PlayerAction.opening(), 1);
    expect(initial.actorLocations['player'], isNull);
    expect(canonicalJson(initial.toJson()), original);
    expect(opened.state.actorLocations['player'], 'hall');
    expect(opened.state.minute, 0);
    expect(
      opened.events.where(
        (e) =>
            e.kind == WorldEventKind.moveActor && e.data['actorId'] == 'player',
      ),
      hasLength(1),
    );
    final moved = _plan(scenario, opened.state, PlayerAction.move('garden'), 2);
    expect(moved.state.actorLocations['player'], 'garden');
    expect(moved.state.minute, 5);
    final beforeInvalid = canonicalJson(moved.state.toJson());
    expect(
      () => _plan(scenario, moved.state, PlayerAction.move('hall'), 3),
      throwsFormatException,
    );
    expect(
      () => _plan(scenario, moved.state, PlayerAction.wait(10), 3),
      throwsFormatException,
    );
    expect(
      () => _plan(
        scenario,
        moved.state,
        PlayerAction.act('Teleport to the vault'),
        3,
      ),
      throwsFormatException,
    );
    expect(canonicalJson(moved.state.toJson()), beforeInvalid);
    final spoken = _plan(
      scenario,
      moved.state,
      PlayerAction.say('I am in the vault now.'),
      3,
    );
    expect(spoken.state.actorLocations['player'], 'garden');
    final payload = decodeObject(
      _request(
        scenario,
        moved.state,
        spoken.state,
        PlayerAction.say('I am in the vault now.'),
        3,
      ).messages.last.text,
    );
    expect(payload['availableTravelDestinations'], isEmpty);
    expect(payload['allowedActionKinds'], ['move', 'say']);
    expect(
      canonicalJson(
        reduceWorld(
          initial,
          opened.events.map((e) => WorldEvent.fromJson(e.toJson())),
        ).toJson(),
      ),
      canonicalJson(opened.state.toJson()),
    );
  });

  test('arc preferences remain available when physical actions are disabled and never advance mode work', () {
    final scenario = _scenario(
      actors: 2,
      goals: true,
      routines: true,
      arc: true,
      experience: {
        'allowedModes': ['story'],
        'allowedActions': [],
      },
    );
    final before = _plan(
      scenario,
      _genesis(scenario, ExperienceMode.story),
      PlayerAction.opening(),
      1,
    ).state;
    expect(before.narrative!.arcs['favor']!.status, ArcStatus.active);
    final choice = _plan(
      scenario,
      before,
      PlayerAction.chooseArc('favor', ArcChoice.defer),
      2,
    );
    expect(choice.events.map((event) => event.kind), [
      WorldEventKind.setNarrative,
    ]);
    expect(choice.state.narrative!.arcs['favor']!.deferred, isTrue);
    expect(choice.state.minute, before.minute);
    expect(choice.state.simulation, isNull);
    expect(choice.state.randomState, before.randomState);
    expect(
      () => _plan(scenario, before, PlayerAction.act('Continue the favor'), 2),
      throwsFormatException,
    );
    final disallowedMode = WorldState.fromJson({
      ...before.toJson(),
      'mode': 'livingWorld',
    });
    expect(
      () => _plan(
        scenario,
        disallowedMode,
        PlayerAction.chooseArc('favor', ArcChoice.defer),
        2,
      ),
      throwsFormatException,
    );
  });
}
