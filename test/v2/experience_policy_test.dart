import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/domain/experience_policy.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/narrative_models.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/world_event.dart';
import 'package:storyloom/v2/domain/world_state.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_catalog.dart';

ScenarioDefinition _scenario({
  Map<String, Object?>? experience,
  Map<String, Object?> extra = const {},
  int actors = 2,
}) => ScenarioDefinition(
  id: 'experience-fixture',
  revision: 1,
  title: 'Experience fixture',
  rating: AudienceRating.general,
  rpgEnabled: false,
  actors: [
    for (var i = 0; i < actors; i++)
      ScenarioEntity(id: 'npc:$i', name: 'Actor $i', source: {}),
  ],
  locations: [
    for (final id in ['hall', 'garden', 'vault'])
      ScenarioEntity(id: id, name: id, source: {}),
  ],
  source: {...extra, 'experience': ?experience},
);

WorldState _state(
  ScenarioDefinition scenario, {
  ExperienceMode mode = ExperienceMode.story,
  String? location,
}) {
  final state = WorldState.initial(
    scenario,
    mode: mode,
    playerName: 'Player',
    randomSeed: 1,
    adultOptIn: scenario.rating == AudienceRating.mature,
  );
  return location == null
      ? state
      : reduceWorld(state, [WorldEvent.moveActor('player', location)]);
}

void main() {
  test(
    'fixed mode limits distinguish focus, story momentum and balanced autonomy',
    () {
      final expected = <ExperienceMode, List<int>>{
        ExperienceMode.character: [0, 0, 0, 1, 0],
        ExperienceMode.story: [4, 2, 2, 4, 8],
        ExperienceMode.livingWorld: [8, 4, 4, 4, 8],
      };
      final policy = ExperiencePolicy.fromScenario(_scenario());
      for (final entry in expected.entries) {
        final limits = policy.modeLimits(entry.key);
        expect(limits.mode, entry.key);
        expect([
          limits.actorUpdates,
          limits.encounters,
          limits.goalActivations,
          limits.narratorActors,
          limits.dueEvents,
        ], entry.value);
        expect(limits.guidance, contains('canonical events'));
        expect(limits.guidance, contains('consent'));
        expect(limits.guidance.length, lessThan(800));
      }
      expect(
        ModePolicy.forMode(ExperienceMode.story).dueEvents,
        ModePolicy.forMode(ExperienceMode.livingWorld).dueEvents,
      );
    },
  );

  test('absent policy preserves known destinations and ordinary actions without prose inference', () {
    final scenario = _scenario(
      extra: {
        'rules': 'The protagonist should never leave the hall.',
        'rpg': {
          'unrelatedRulebookField': 'not interpreted by experience policy',
        },
      },
    );
    final policy = ExperiencePolicy.fromScenario(scenario);
    final state = _state(scenario);
    expect(policy.allowedModes, containsAll(ExperienceMode.values));
    expect(policy.allowedActions, isNot(contains(PlayerActionKind.opening)));
    for (final action in [
      PlayerAction.say('Hello'),
      PlayerAction.act('Look around'),
      PlayerAction.wait(10),
      PlayerAction.continueStory(),
      PlayerAction.move('garden'),
    ]) {
      expect(() => policy.validateAction(state, action), returnsNormally);
    }
    expect(policy.travelLinks, isNull);
    expect(policy.allowedLocationIds, isNull);
    expect(policy.entryLocationId, isNull);
    expect(policy.focusActorId, isNull);
    expect(
      () => policy.validateAction(state, PlayerAction.move('unknown')),
      throwsFormatException,
    );
  });

  test('authored mode and action restrictions apply while opening and arc preferences remain available', () {
    final scenario = _scenario(
      experience: {
        'allowedModes': ['story'],
        'allowedActions': ['say'],
      },
    );
    final policy = ExperiencePolicy.fromScenario(scenario);
    final state = _state(scenario);
    expect(() => policy.validateMode(ExperienceMode.story), returnsNormally);
    expect(
      () => policy.validateMode(ExperienceMode.livingWorld),
      throwsFormatException,
    );
    expect(
      () => policy.modeLimits(ExperienceMode.character),
      throwsFormatException,
    );
    expect(
      () => policy.validateAction(state, PlayerAction.say('Hello')),
      returnsNormally,
    );
    expect(
      () => policy.validateAction(state, PlayerAction.wait(10)),
      throwsFormatException,
    );
    expect(
      () => policy.validateAction(state, PlayerAction.act('Search')),
      throwsFormatException,
    );
    expect(
      () => policy.validateAction(state, PlayerAction.opening()),
      returnsNormally,
    );
    expect(
      () => policy.validateAction(
        state,
        PlayerAction.chooseArc('arc', ArcChoice.defer),
      ),
      returnsNormally,
    );
    expect(
      () => policy.validateAction(
        state,
        PlayerAction.chooseArc('arc', ArcChoice.resume),
      ),
      returnsNormally,
    );
    final wrongMode = WorldState.fromJson({
      ...state.toJson(),
      'mode': 'livingWorld',
    });
    expect(
      () => policy.validateAction(wrongMode, PlayerAction.opening()),
      throwsFormatException,
    );
  });

  test('an empty physical action set means only opening and metadata rather than unrestricted play', () {
    final scenario = _scenario(experience: {'allowedActions': []});
    final policy = ExperiencePolicy.fromScenario(scenario);
    final state = _state(scenario);
    expect(policy.allowedActions, isEmpty);
    expect(
      () => policy.validateAction(state, PlayerAction.opening()),
      returnsNormally,
    );
    expect(
      () => policy.validateAction(
        state,
        PlayerAction.chooseArc('arc', ArcChoice.defer),
      ),
      returnsNormally,
    );
    for (final action in [
      PlayerAction.say('Hi'),
      PlayerAction.move('hall'),
      PlayerAction.continueStory(),
    ]) {
      expect(() => policy.validateAction(state, action), throwsFormatException);
    }
  });

  test('directed travel links do not imply a reverse route or treat null origins as wildcards', () {
    final scenario = _scenario(
      experience: {
        'travelLinks': [
          {'from': null, 'to': 'hall'},
          {'from': 'hall', 'to': 'garden'},
        ],
      },
    );
    final policy = ExperiencePolicy.fromScenario(scenario);
    expect(
      () => policy.validateAction(_state(scenario), PlayerAction.move('hall')),
      returnsNormally,
    );
    expect(
      () =>
          policy.validateAction(_state(scenario), PlayerAction.move('garden')),
      throwsFormatException,
    );
    expect(
      () => policy.validateAction(
        _state(scenario, location: 'hall'),
        PlayerAction.move('garden'),
      ),
      returnsNormally,
    );
    expect(
      () => policy.validateAction(
        _state(scenario, location: 'garden'),
        PlayerAction.move('hall'),
      ),
      throwsFormatException,
    );
    expect(policy.travelLinks!.first.toJson(), {'from': null, 'to': 'hall'});
    expect(policy.travelLinks!.map((link) => link.key).toSet(), hasLength(2));
  });

  test('explicit empty route or destination lists disable movement without changing the checkpoint', () {
    for (final config in <Map<String, Object?>>[
      {'travelLinks': []},
      {'allowedLocationIds': []},
    ]) {
      final scenario = _scenario(experience: config);
      final state = _state(scenario);
      final original = canonicalJson(state.toJson());
      final policy = ExperiencePolicy.fromScenario(scenario);
      expect(
        () => policy.validateAction(state, PlayerAction.move('hall')),
        throwsFormatException,
      );
      expect(
        () => policy.validateAction(state, PlayerAction.say('Hello')),
        returnsNormally,
      );
      expect(canonicalJson(state.toJson()), original);
    }
  });

  test('entry and allowed destinations are explicit authoring rather than genesis mutations', () {
    final scenario = _scenario(
      experience: {
        'entryLocationId': 'garden',
        'allowedLocationIds': ['garden'],
        'travelLinks': [
          {'from': 'hall', 'to': 'garden'},
        ],
      },
    );
    final policy = ExperiencePolicy.fromScenario(scenario);
    final initial = _state(scenario);
    expect(policy.entryLocationId, 'garden');
    expect(initial.actorLocations['player'], isNull);
    expect(
      () => policy.validateAction(
        _state(scenario, location: 'hall'),
        PlayerAction.move('garden'),
      ),
      returnsNormally,
    );
    expect(
      () => policy.validateAction(
        _state(scenario, location: 'garden'),
        PlayerAction.move('vault'),
      ),
      throwsFormatException,
    );
  });

  test('Character focus constrains explicit targets without fabricating physical presence', () {
    final scenario = _scenario(experience: {'focusActorId': 'npc:0'});
    final policy = ExperiencePolicy.fromScenario(scenario);
    final state = _state(scenario, mode: ExperienceMode.character);
    expect(policy.focusedActorId(state, PlayerAction.say('Hello')), 'npc:0');
    expect(policy.focusedActorId(state, PlayerAction.opening()), 'npc:0');
    expect(
      () => policy.validateAction(state, PlayerAction.sayTo('npc:0', 'Hello')),
      returnsNormally,
    );
    expect(
      () => policy.validateAction(state, PlayerAction.sayTo('npc:1', 'Hello')),
      throwsFormatException,
    );
    expect(state.actorLocations.values.every((place) => place == null), isTrue);
    // Policy establishes target scope; the character engine/reducer still
    // decides whether this physically unconfirmed target can hear anything.
    expect(state.knowledge, isEmpty);
    final story = _state(scenario);
    expect(
      policy.focusedActorId(story, PlayerAction.sayTo('npc:1', 'Hello')),
      isNull,
    );
    expect(
      () => policy.validateAction(story, PlayerAction.sayTo('npc:1', 'Hello')),
      returnsNormally,
    );
  });

  test('unconfigured Character focus uses a sole NPC or an explicit multi-cast target', () {
    final single = _scenario(actors: 1);
    final singlePolicy = ExperiencePolicy.fromScenario(single);
    expect(
      singlePolicy.focusedActorId(
        _state(single, mode: ExperienceMode.character),
        PlayerAction.say('Hello'),
      ),
      'npc:0',
    );
    final multi = _scenario();
    final multiPolicy = ExperiencePolicy.fromScenario(multi);
    final state = _state(multi, mode: ExperienceMode.character);
    expect(
      multiPolicy.focusedActorId(state, PlayerAction.say('Hello')),
      isNull,
    );
    expect(
      multiPolicy.focusedActorId(state, PlayerAction.sayTo('npc:1', 'Hello')),
      'npc:1',
    );
    expect(
      () => multiPolicy.validateAction(
        state,
        PlayerAction.sayTo('npc:1', 'Hello'),
      ),
      returnsNormally,
    );
    expect(
      () => multiPolicy.validateAction(
        state,
        PlayerAction.sayTo('missing', 'Hello'),
      ),
      throwsFormatException,
    );
  });

  test('configuration collections are immutable and tied to the immutable scenario revision', () {
    final scenario = _scenario(
      experience: {
        'allowedModes': ['story'],
        'allowedActions': ['move'],
        'allowedLocationIds': ['hall'],
        'travelLinks': [
          {'from': null, 'to': 'hall'},
        ],
      },
    );
    final policy = ExperiencePolicy.fromScenario(scenario);
    expect(
      () => policy.allowedModes.add(ExperienceMode.character),
      throwsUnsupportedError,
    );
    expect(() => policy.allowedActions.clear(), throwsUnsupportedError);
    expect(
      () => policy.allowedLocationIds!.add('garden'),
      throwsUnsupportedError,
    );
    expect(() => policy.travelLinks!.clear(), throwsUnsupportedError);
    final state = _state(scenario);
    expect(
      () => policy.validateAction(
        WorldState.fromJson({...state.toJson(), 'scenarioId': 'other'}),
        PlayerAction.move('hall'),
      ),
      throwsFormatException,
    );
    expect(
      () => policy.validateAction(
        WorldState.fromJson({...state.toJson(), 'scenarioRevision': 2}),
        PlayerAction.move('hall'),
      ),
      throwsFormatException,
    );
  });

  test(
    'RPG action kind can be allowed without interpreting an unrelated rulebook',
    () {
      final scenario = _scenario(
        experience: {
          'allowedActions': ['rpg'],
        },
        extra: {
          'rpg': {'unknownToThisPolicy': true},
        },
      );
      final policy = ExperiencePolicy.fromScenario(scenario);
      expect(policy.allowedActions.map((action) => action.name), ['rpg']);
    },
  );

  test(
    'malformed and contradictory experience definitions fail explicitly',
    () {
      final invalid = <Map<String, Object?>>[
        {'allowedModes': []},
        {
          'allowedModes': ['story', 'story'],
        },
        {
          'allowedModes': ['unknown'],
        },
        {'allowedModes': 'story'},
        {'allowedModes': null},
        {
          'allowedActions': ['opening'],
        },
        {
          'allowedActions': ['say', 'say'],
        },
        {
          'allowedActions': ['invent'],
        },
        {'allowedActions': null},
        {'entryLocationId': 'missing'},
        {'focusActorId': 'player'},
        {'focusActorId': 'missing'},
        {'focusActorId': null},
        {
          'allowedLocationIds': ['hall', 'hall'],
        },
        {
          'allowedLocationIds': ['missing'],
        },
        {
          'entryLocationId': 'hall',
          'allowedLocationIds': ['garden'],
        },
        {
          'travelLinks': [
            {'to': 'hall'},
          ],
        },
        {
          'travelLinks': [
            {'from': 'hall', 'to': null},
          ],
        },
        {
          'travelLinks': [
            {'from': 'missing', 'to': 'hall'},
          ],
        },
        {
          'travelLinks': [
            {'from': 'hall', 'to': 'garden', 'invented': true},
          ],
        },
        {
          'travelLinks': [
            {'from': null, 'to': 'hall'},
            {'from': null, 'to': 'hall'},
          ],
        },
        {
          'allowedLocationIds': ['hall'],
          'travelLinks': [
            {'from': 'hall', 'to': 'garden'},
          ],
        },
        {'unrecognized': true},
      ];
      for (final config in invalid) {
        expect(
          () => ExperiencePolicy.fromScenario(_scenario(experience: config)),
          throwsFormatException,
        );
      }
      expect(
        () => ExperiencePolicy.fromScenario(
          _scenario(extra: {'experience': null}),
        ),
        throwsFormatException,
      );
    },
  );

  test('all sixteen legacy scenarios retain permissive policies and unchanged source bytes', () {
    final catalog = LegacyScenarioCatalog().load();
    expect(catalog, hasLength(16));
    for (final scenario in catalog) {
      final original = canonicalJson(scenario.toJson());
      final policy = ExperiencePolicy.fromScenario(scenario);
      for (final mode in ExperienceMode.values) {
        expect(() => policy.validateMode(mode), returnsNormally);
      }
      final state = _state(scenario);
      expect(
        () => policy.validateAction(state, PlayerAction.say('Hello')),
        returnsNormally,
      );
      expect(
        () => policy.validateAction(state, PlayerAction.wait(5)),
        returnsNormally,
      );
      if (scenario.locations.isNotEmpty) {
        expect(
          () => policy.validateAction(
            state,
            PlayerAction.move(scenario.locations.first.id),
          ),
          returnsNormally,
        );
      }
      expect(policy.entryLocationId, isNull);
      expect(policy.travelLinks, isNull);
      expect(canonicalJson(scenario.toJson()), original);
    }
  });
}
