import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/application/character_engine.dart';
import 'package:storyloom/v2/domain/character_profile.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/rpg_engine.dart';
import 'package:storyloom/v2/domain/rpg_models.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/world_event.dart';
import 'package:storyloom/v2/domain/world_records.dart';
import 'package:storyloom/v2/domain/world_state.dart';

const _engine = RpgEngine();

Map<String, Object?> _rules({
  int stamina = 6,
  Map<String, Object?> check = const {},
  Map<String, Object?> item = const {},
  Map<String, Object?> success = const {},
  Map<String, Object?> failure = const {},
  List<int> thresholds = const [50, 150],
}) => {
  'resources': [
    {'id': 'health', 'label': 'Health', 'initial': 6, 'max': 10},
    {'id': 'stamina', 'label': 'Stamina', 'initial': stamina, 'max': 8},
  ],
  'skills': [
    {'id': 'focus', 'label': 'Focus', 'modifier': 2},
  ],
  'items': [
    {
      'id': 'tonic',
      'label': 'Restoring tonic',
      'initial': 2,
      'maxQuantity': 3,
      'minutes': 1,
      'effects': {'health': 7, 'stamina': 3},
      ...item,
    },
    {
      'id': 'future-item',
      'label': 'UNSEEN_LOOT_LABEL',
      'initial': 0,
      'maxQuantity': 2,
      'effects': {'health': 2},
    },
  ],
  'checks': [
    {
      'id': 'gate',
      'label': 'Open the gate',
      'skill': 'focus',
      'dc': 10,
      'minutes': 5,
      'costs': {'stamina': 2},
      'locationId': 'hall',
      'requiresFacts': {'permit': 'yes'},
      'success': {
        'resources': {'health': 50, 'stamina': 1},
        'items': {'tonic': 5},
        'facts': {'gate_open': 'yes'},
        'xp': 100,
        'text': 'SUCCESS_ONLY_TEXT',
        ...success,
      },
      'failure': {
        'resources': {'health': -20},
        'facts': {'alarm': 'yes'},
        'xp': 10,
        'text': 'The lock resists your attempt.',
        ...failure,
      },
      ...check,
    },
    {
      'id': 'hidden-check',
      'label': 'HIDDEN_FUTURE_CHECK',
      'skill': 'focus',
      'dc': 12,
      'minutes': 1,
      'requiresFacts': {'private-code': 'HIDDEN_PREREQUISITE'},
      'success': {
        'items': {'future-item': 1},
        'text': 'HIDDEN_REWARD_TEXT',
      },
    },
  ],
  'xpThresholds': thresholds,
};

ScenarioDefinition _scenario({
  bool enabled = true,
  Map<String, Object?>? rules,
  List<ScenarioEntity> actors = const [],
}) => ScenarioDefinition(
  id: 'rpg-fixture',
  revision: 1,
  title: 'RPG fixture',
  rating: AudienceRating.general,
  rpgEnabled: enabled,
  actors: actors,
  locations: [
    for (final id in ['hall', 'road'])
      ScenarioEntity(id: id, name: id, source: {}),
  ],
  source: {'rpg': ?rules},
);

WorldState _initial(
  ScenarioDefinition scenario, {
  int seed = 1,
  String location = 'hall',
  Map<String, String> facts = const {'permit': 'yes'},
}) {
  var state = WorldState.initial(
    scenario,
    mode: ExperienceMode.story,
    playerName: 'Player',
    randomSeed: seed,
  );
  state = reduceWorld(state, [
    WorldEvent.moveActor('player', location),
    for (final entry in facts.entries)
      WorldEvent.setFact(entry.key, entry.value),
  ]);
  return reduceWorld(state, _engine.bootstrap(scenario, state, 1));
}

({WorldState state, List<WorldEvent> events}) _command(
  ScenarioDefinition scenario,
  WorldState before,
  RpgCommand command,
  int revision, {
  String? requestId,
}) {
  final clock = WorldEvent.advanceTime(
    _engine.actionMinutes(scenario, before, command),
  );
  final planned = reduceWorld(before, [clock]);
  final events = [
    clock,
    ..._engine.planCommand(
      scenario,
      planned,
      command: command,
      revision: revision,
      requestId: requestId ?? 'rpg-$revision',
    ),
  ];
  return (state: reduceWorld(before, events), events: events);
}

Map<String, dynamic> _mutable(Object value) =>
    jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

void main() {
  Map<String, Object?> recipeRules({Map<String, Object?> overrides = const {}}) {
    final rules = _rules();
    return {
      ...rules,
      'items': [
        ...rules['items'] as List,
        {'id': 'herb', 'label': 'Herb', 'initial': 2, 'maxQuantity': 5, 'material': true},
      ],
      'recipes': [
        {'id': 'brew', 'label': 'Brew tonic', 'minutes': 3, 'locationId': 'hall',
          'requiresFacts': {'permit': 'yes'}, 'ingredients': {'herb': 1},
          'costs': {'stamina': 1}, 'outputs': {'tonic': 1}, ...overrides},
      ],
    };
  }

  Map<String, Object?> gearRules({Map<String, Object?> equipment = const {},
      Map<String, Object?> check = const {}}) {
    final rules = _rules(check: check);
    return {
      ...rules,
      'skills': [
        {'id': 'focus', 'label': 'Focus', 'modifier': 2, 'levelBonusEvery': 1},
      ],
      'items': [
        ...rules['items'] as List,
        {'id': 'lens', 'label': 'Inspection lens', 'initial': 1, 'maxQuantity': 1,
          'equipment': {'slot': 'tool', 'skillBonuses': {'focus': 2}, ...equipment}},
        {'id': 'rod', 'label': 'Precision rod', 'initial': 1, 'maxQuantity': 1,
          'equipment': {'slot': 'tool', 'minLevel': 2, 'skillBonuses': {'focus': 4}}},
      ],
      'recipes': [
        {'id': 'trade', 'label': 'Exchange lens', 'minutes': 1,
          'ingredients': {'lens': 1}, 'outputs': {'tonic': 1}},
      ],
    };
  }

  ScenarioDefinition partyScenario({Map<String, Object?> companion = const {}}) =>
    _scenario(actors: [
      ScenarioEntity(id: 'guide', name: 'Ari', source: {
        'character': {'initialLocationId': 'hall'},
      }),
    ], rules: {
      ..._rules(check: {'combat': true, 'allowSupport': true, 'dc': 12}),
      'companions': [
        {'actorId': 'guide', 'requiresFacts': {'permit': 'yes'},
          'skillBonuses': {'focus': 3}, ...companion},
      ],
    });

  test('party agreements require willingness and local availability; one chosen assistant improves a combat check', () {
    final scenario = partyScenario();
    final base = _initial(scenario);
    final before = reduceWorld(base, const CharacterEngine().bootstrap(scenario, base, 1));
    final snapshot = canonicalJson(before.toJson());
    final recruit = RpgCommand.recruit('guide');
    expect(() => _engine.actionMinutes(scenario,
      reduceWorld(before, [WorldEvent.setFact('permit', 'no')]), recruit),
      throwsFormatException);
    final joined = _command(scenario, before, recruit, 2).state;
    expect(joined.rpg!.party, ['guide']);
    expect(joined.randomState, before.randomState);
    expect(joined.rpg!.resources, before.rpg!.resources);
    final assisted = RpgCommand.check('gate', assistantId: 'guide');
    expect(() => _engine.actionMinutes(scenario, before, assisted), throwsFormatException);
    final preview = _engine.previewAction(scenario, joined, assisted);
    expect(preview.details, contains('Combat encounter'));
    expect(preview.details, contains('Support: Ari'));
    expect(preview.details, contains('14/20 successful roll faces'));
    final busy = reduceWorld(joined, [
      WorldEvent.setCharacterActivity('guide', CharacterActivity.work, 3, 'test:work'),
    ]);
    expect(() => _engine.actionMinutes(scenario, busy, assisted), throwsFormatException);
    final remote = reduceWorld(joined, [WorldEvent.moveActor('player', 'road')]);
    expect(remote.actorLocations['guide'], 'hall');
    expect(() => _engine.actionMinutes(scenario, remote, assisted), throwsFormatException);
    final afraid = reduceWorld(joined, [
      WorldEvent.setRelationship(RelationshipState(from: 'guide', to: 'player',
        dimensions: {'trust': 50, 'fear': 50})),
    ]);
    expect(() => _engine.actionMinutes(scenario, afraid, assisted), throwsFormatException);
    final outcome = _command(scenario, joined, assisted, 3).state;
    expect(outcome.rpg!.lastOutcome!.assistantId, 'guide');
    expect(outcome.rpg!.lastOutcome!.modifier, 5);
    expect(outcome.rpg!.lastOutcome!.success, isTrue);
    expect(outcome.rpg!.party, ['guide']);
    expect(canonicalJson(_engine.narratorView(scenario, outcome)), contains('"combatEncounter":true'));
    final dismissed = _command(scenario, outcome, RpgCommand.dismiss('guide'), 4).state;
    expect(dismissed.rpg!.party, isEmpty);
    expect(dismissed.actorLocations['guide'], 'hall');
    expect(canonicalJson(before.toJson()), snapshot);
    expect(canonicalJson(WorldState.fromJson(outcome.toJson()).toJson()), canonicalJson(outcome.toJson()));
  });

  test('companion authoring and command envelopes reject ungrounded support', () {
    for (final invalid in [
      {'actorId': 'player'}, {'actorId': 'missing'}, {'requiresFacts': {}},
      {'skillBonuses': {'missing': 1}}, {'skillBonuses': {'focus': 4}},
      {'minTrust': 101},
    ]) {
      expect(() => RpgDefinition.fromScenario(partyScenario(companion: invalid)),
        throwsFormatException);
    }
    final assisted = RpgCommand.check('gate', assistantId: 'guide');
    expect(RpgCommand.fromJson(assisted.toJson()).assistantId, 'guide');
    expect(() => RpgCommand.fromJson({...assisted.toJson(), 'bonus': 20}), throwsFormatException);
    expect(() => RpgCommand.fromJson({'kind': 'recruit', 'id': 'guide', 'assistantId': 'guide'}),
      throwsFormatException);
    expect(() => RpgCommand.check('gate', assistantId: 'player'), throwsFormatException);
  });

  test('owned gear improves checks and earned levels unlock stronger equipment', () {
    final scenario = _scenario(rules: gearRules());
    final before = _initial(scenario);
    final snapshot = canonicalJson(before.toJson());
    expect(before.rpg!.toJson().containsKey('equipped'), isFalse);
    expect(() => _engine.actionMinutes(scenario, before, RpgCommand.equip('rod')),
      throwsFormatException);
    final equipped = _command(scenario, before, RpgCommand.equip('lens'), 1).state;
    expect(equipped.rpg!.equipped, {'tool': 'lens'});
    expect(equipped.rpg!.inventory, before.rpg!.inventory);
    expect(equipped.randomState, before.randomState);
    expect(equipped.rpg!.xp, 0);
    expect(_engine.previewAction(scenario, equipped, RpgCommand.check('gate')).details,
      contains('15/20 successful roll faces'));
    expect(() => _engine.actionMinutes(scenario, equipped, RpgCommand.equip('lens')),
      throwsFormatException);
    expect(() => _engine.actionMinutes(scenario, equipped, RpgCommand.craft('trade')),
      throwsFormatException);
    final checked = _command(scenario, equipped, RpgCommand.check('gate'), 2).state;
    expect(checked.rpg!.lastOutcome!.modifier, 4);
    expect(checked.rpg!.level, 2);
    expect(checked.rpg!.xp, 100);
    final view = _engine.narratorView(scenario, checked);
    expect(view['nextLevelXp'], 150);
    expect(canonicalJson(view['skillModifiers']), contains('"modifier":5'));
    final swapped = _command(scenario, checked, RpgCommand.equip('rod'), 3).state;
    expect(swapped.rpg!.equipped, {'tool': 'rod'});
    expect(swapped.rpg!.inventory, checked.rpg!.inventory);
    expect(swapped.rpg!.xp, checked.rpg!.xp);
    final unequipped = _command(scenario, swapped, RpgCommand.unequip('rod'), 4).state;
    expect(unequipped.rpg!.equipped, isEmpty);
    expect(unequipped.rpg!.toJson().containsKey('equipped'), isFalse);
    expect(unequipped.randomState, checked.randomState);
    expect(canonicalJson(_engine.narratorView(scenario, unequipped)['skillModifiers']),
      contains('"modifier":3'));
    expect(canonicalJson(WorldState.fromJson(swapped.toJson()).toJson()),
      canonicalJson(swapped.toJson()));
    expect(canonicalJson(before.toJson()), snapshot);
  });

  test('gear references and level prerequisites are validated without hidden previews', () {
    for (final invalid in [
      {'skillBonuses': {'missing': 1}},
      {'skillBonuses': {'focus': 6}},
      {'skillBonuses': {}},
      {'minLevel': 4},
      {'slot': ''},
    ]) {
      expect(() => RpgDefinition.fromScenario(_scenario(rules: gearRules(equipment: invalid))),
        throwsFormatException);
    }
    final locked = _scenario(rules: gearRules(check: {'minLevel': 2}));
    expect(() => _engine.previewAction(locked, _initial(locked), RpgCommand.check('gate')),
      throwsFormatException);
    final scenario = _scenario(rules: gearRules());
    final state = _initial(scenario);
    expect(() => _engine.actionMinutes(scenario, state, RpgCommand.useItem('lens')), throwsFormatException);
    expect(() => _engine.actionMinutes(scenario, state, RpgCommand.unequip('lens')), throwsFormatException);
    expect(() => _engine.actionMinutes(scenario, state, RpgCommand.equip('tonic')), throwsFormatException);
    final equipped = _command(scenario, state, RpgCommand.equip('lens'), 1).state;
    final malformed = _mutable(equipped.toJson());
    (malformed['rpg'] as Map)['equipped'] = {'wrong-slot': 'lens'};
    expect(() => _engine.narratorView(scenario, WorldState.fromJson(malformed)), throwsFormatException);
    for (final command in [RpgCommand.equip('lens'), RpgCommand.unequip('lens')]) {
      expect(RpgCommand.fromJson(command.toJson()).text, command.text);
      expect(() => RpgCommand.fromJson({...command.toJson(), 'bonus': 20}), throwsFormatException);
    }
  });

  test('authored recipes consume exact inputs, respect capacity and never roll', () {
    final scenario = _scenario(rules: recipeRules());
    final before = _initial(scenario);
    final original = canonicalJson(before.toJson());
    final preview = _engine.previewAction(scenario, before, RpgCommand.craft('brew'));
    expect(preview.minutes, 3);
    expect(preview.details, contains('Uses 1 × Herb'));
    expect(preview.details, contains('Produces 1 × Restoring tonic'));
    expect(() => _engine.actionMinutes(scenario, before, RpgCommand.useItem('herb')),
      throwsFormatException);
    final result = _command(scenario, before, RpgCommand.craft('brew'), 1);
    final next = result.state;
    expect(next.minute, 3);
    expect(next.randomState, before.randomState);
    expect(next.rpg!.inventory['herb'], 1);
    expect(next.rpg!.inventory['tonic'], 3);
    expect(next.rpg!.resources['stamina'], 5);
    expect(next.rpg!.xp, 0);
    expect(next.rpg!.attempts, isEmpty);
    expect(next.rpg!.lastOutcome!.itemDeltas, {'herb': -1, 'tonic': 1});
    expect(next.rpg!.lastOutcome!.resourceDeltas, {'stamina': -1});
    expect(result.events.where((event) => event.kind == WorldEventKind.setRandomState), isEmpty);
    expect(() => _engine.actionMinutes(scenario, next, RpgCommand.craft('brew')),
      throwsFormatException);
    expect(canonicalJson(before.toJson()), original);
    expect(canonicalJson(WorldState.fromJson(next.toJson()).toJson()), canonicalJson(next.toJson()));
    expect(canonicalJson(_engine.narratorView(scenario, next)), contains('Brew tonic'));
    expect(canonicalJson(_engine.narratorView(scenario, before)), isNot(contains('Brew tonic')));
  });

  test('recipe rules reject free, circular, unknown and oversized exchanges', () {
    for (final invalid in [
      {'ingredients': {}, 'costs': {}},
      {'outputs': {'herb': 1}},
      {'outputs': {'missing': 1}},
      {'outputs': {'tonic': 4}},
      {'ingredients': {'herb': 6}},
      {'costs': {'stamina': 9}},
      {'locationId': 'missing'},
      {'minLevel': 4},
      {'minutes': 0},
    ]) {
      expect(() => RpgDefinition.fromScenario(_scenario(rules: recipeRules(overrides: invalid))),
        throwsFormatException);
    }
    final locked = _scenario(rules: recipeRules(overrides: {'minLevel': 2}));
    expect(() => _engine.actionMinutes(locked, _initial(locked), RpgCommand.craft('brew')),
      throwsFormatException);
    final scenario = _scenario(rules: recipeRules());
    expect(() => _engine.actionMinutes(scenario, _initial(scenario, location: 'road'),
      RpgCommand.craft('brew')), throwsFormatException);
    expect(() => _engine.actionMinutes(scenario, _initial(scenario, facts: {}),
      RpgCommand.craft('brew')), throwsFormatException);
    expect(() => _engine.actionMinutes(scenario, _initial(scenario), RpgCommand.craft('missing')),
      throwsFormatException);
    final command = RpgCommand.craft('brew');
    expect(RpgCommand.fromJson(command.toJson()).text, command.text);
    expect(() => RpgCommand.fromJson({...command.toJson(), 'quantity': 10}), throwsFormatException);
  });

  test('legal check and consumable previews reveal costs but no outcomes or RNG', () {
    final scenario = _scenario(rules: _rules());
    final state = _initial(scenario);
    final snapshot = canonicalJson(state.toJson());
    final check = _engine.previewAction(scenario, state, RpgCommand.check('gate'));
    expect(check.minutes, 5);
    expect(check.details, contains('13/20 successful roll faces'));
    expect(check.details, contains('Costs 2 Stamina'));
    expect(check.details, isNot(contains('SUCCESS_ONLY_TEXT')));
    final item = _engine.previewAction(scenario, state, RpgCommand.useItem('tonic'));
    expect(item.details, contains('Restores 4 Health'));
    expect(item.details, contains('Restores 2 Stamina'));
    expect(canonicalJson(state.toJson()), snapshot);
    expect(() => _engine.previewAction(scenario, state, RpgCommand.check('hidden-check')),
      throwsFormatException);
  });

  test('flags alone create no mechanics and explicit rules require opt-in', () {
    for (final enabled in [false, true]) {
      final scenario = _scenario(enabled: enabled);
      final state = WorldState.initial(
        scenario,
        mode: ExperienceMode.story,
        playerName: 'Player',
        randomSeed: 7,
      );
      final snapshot = canonicalJson(state.toJson());
      expect(RpgDefinition.fromScenario(scenario), isNull);
      expect(_engine.bootstrap(scenario, state, 1), isEmpty);
      expect(_engine.narratorView(scenario, state), isEmpty);
      expect(state.toJson().containsKey('rpg'), isFalse);
      expect(
        canonicalJson(WorldState.fromJson(state.toJson()).toJson()),
        snapshot,
      );
      expect(
        () => _engine.actionMinutes(scenario, state, RpgCommand.check('gate')),
        throwsFormatException,
      );
    }
    expect(
      () => RpgDefinition.fromScenario(
        _scenario(enabled: false, rules: _rules()),
      ),
      throwsFormatException,
    );
    expect(
      () => RpgDefinition.fromScenario(_scenario(rules: {})),
      throwsFormatException,
    );
  });

  test('authoring rejects invalid references, bounds, duplicate IDs and zero or negative costs', () {
    final invalid = <Map<String, Object?>>[
      _rules(stamina: 9),
      _rules(check: {'skill': 'missing'}),
      _rules(check: {'locationId': 'missing'}),
      _rules(
        check: {
          'costs': {'unknown': 1},
        },
      ),
      _rules(
        check: {
          'costs': {'stamina': 9},
        },
      ),
      _rules(
        check: {
          'costs': {'stamina': 0},
        },
      ),
      _rules(
        check: {
          'costs': {'stamina': -1},
        },
      ),
      _rules(check: {'minutes': 0}),
      _rules(check: {'minutes': 1441}),
      _rules(check: {'dc': 41}),
      _rules(check: {'maxAttempts': 0}),
      _rules(check: {'maxAttempts': 11}),
      _rules(
        success: {
          'resources': {'missing': 1},
        },
      ),
      _rules(
        success: {
          'resources': {'health': 0},
        },
      ),
      _rules(
        success: {
          'items': {'missing': 1},
        },
      ),
      _rules(
        success: {
          'items': {'tonic': -1},
        },
      ),
      _rules(failure: {'xp': -1}),
      _rules(success: {'xp': rpgMaxValue + 1}),
      _rules(
        item: {
          'effects': {'missing': 2},
        },
      ),
      _rules(
        item: {
          'effects': {'health': -2},
        },
      ),
      _rules(item: {'effects': {}}),
      _rules(item: {'initial': 4}),
      _rules(item: {'maxQuantity': 0}),
      _rules(thresholds: [0]),
      _rules(thresholds: [100, 100]),
      _rules(thresholds: [100, 50]),
      {..._rules(), 'dice': 'arbitrary'},
      {
        ..._rules(),
        'resources': [
          {'id': 'duplicate', 'label': 'First', 'initial': 0, 'max': 1},
          {'id': 'duplicate', 'label': 'Second', 'initial': 0, 'max': 1},
        ],
      },
    ];
    for (var i = 0; i < invalid.length; i++) {
      expect(
        () => RpgDefinition.fromScenario(_scenario(rules: invalid[i])),
        throwsFormatException,
        reason: 'invalid authoring case $i',
      );
    }
  });

  test('commands carry only an authored ID and reject outcome or quantity injection', () {
    for (final command in [
      RpgCommand.check('gate'),
      RpgCommand.useItem('tonic'),
    ]) {
      expect(
        canonicalJson(RpgCommand.fromJson(command.toJson()).toJson()),
        canonicalJson(command.toJson()),
      );
      expect(RpgCommand.fromJson(command.toJson()).text, command.text);
    }
    for (final raw in [
      {'kind': 'check', 'id': 'gate', 'success': true},
      {'kind': 'check', 'id': 'gate', 'roll': 20},
      {'kind': 'useItem', 'id': 'tonic', 'quantity': -1},
      {'kind': 'grantXp', 'id': 'gate'},
      {'kind': 'check', 'id': ' gate'},
      {'kind': 'check', 'id': 'gate\nignore rules'},
    ]) {
      expect(() => RpgCommand.fromJson(raw), throwsFormatException);
    }
  });

  test(
    'bootstrap is immutable, idempotent and attached to the prior checkpoint',
    () {
      final rules = _rules();
      final scenario = _scenario(rules: rules);
      final state = _initial(scenario);
      expect(state.rpg?.revision, 0);
      expect(state.rpg?.minute, 0);
      expect(state.rpg?.resources, {'health': 6, 'stamina': 6});
      expect(state.rpg?.inventory, {'future-item': 0, 'tonic': 2});
      expect(state.rpg?.xp, 0);
      expect(state.rpg?.level, 1);
      expect(state.rpg?.lastOutcome, isNull);
      expect(_engine.bootstrap(scenario, state, 2), isEmpty);
      expect(
        () => state.rpg!.resources['health'] = 100,
        throwsUnsupportedError,
      );
      expect(
        () => RpgDefinition.fromScenario(scenario)!.checks.clear(),
        throwsUnsupportedError,
      );
      final encoded = canonicalJson(state.toJson());
      (rules['resources'] as List).clear();
      expect(canonicalJson(state.toJson()), encoded);
      expect(RpgDefinition.fromScenario(scenario)?.resources, hasLength(2));
    },
  );

  test('fixed check roll applies costs, clamped rewards, facts and XP exactly once', () {
    final scenario = _scenario(rules: _rules());
    final before = _initial(scenario);
    final original = canonicalJson(before.toJson());
    final result = _command(scenario, before, RpgCommand.check('gate'), 1);
    final outcome = result.state.rpg!.lastOutcome!;
    expect(result.state.minute, 5);
    expect(result.state.randomState, 16807);
    expect(outcome.roll, 8);
    expect(outcome.modifier, 2);
    expect(outcome.total, 10);
    expect(outcome.dc, 10);
    expect(outcome.success, isTrue);
    expect(outcome.evidenceId, 'turn:rpg-1');
    expect(outcome.resourceDeltas, {'health': 4, 'stamina': -1});
    expect(outcome.itemDeltas, {'tonic': 1});
    expect(result.state.rpg!.resources, {'health': 10, 'stamina': 5});
    expect(result.state.rpg!.inventory['tonic'], 3);
    expect(result.state.rpg!.xp, 100);
    expect(result.state.rpg!.level, 2);
    expect(result.state.rpg!.attempts, {'gate': 1});
    expect(result.state.facts['gate_open'], 'yes');
    expect(result.state.facts.containsKey('alarm'), isFalse);
    expect(
      result.events.where(
        (event) => event.kind == WorldEventKind.setRandomState,
      ),
      hasLength(1),
    );
    expect(
      () => _engine.actionMinutes(
        scenario,
        result.state,
        RpgCommand.check('gate'),
      ),
      throwsFormatException,
    );
    expect(canonicalJson(before.toJson()), original);
    // This verifies net cost/reward/clamp metadata against authored rules.
    expect(_engine.narratorView(scenario, result.state)['level'], 2);
    final refunded = _scenario(
      rules: _rules(
        success: {
          'resources': {'stamina': 2},
        },
      ),
    );
    final unchanged = _command(
      refunded,
      _initial(refunded),
      RpgCommand.check('gate'),
      1,
    ).state;
    expect(unchanged.rpg!.resources, {'health': 6, 'stamina': 6});
    expect(unchanged.rpg!.lastOutcome!.resourceDeltas, isEmpty);
    expect(_engine.narratorView(refunded, unchanged)['level'], 2);
  });

  test('failure also spends resources and an attempt without applying success rewards', () {
    final scenario = _scenario(rules: _rules());
    final before = _initial(scenario, seed: rpgMaxMinute - 1);
    final result = _command(scenario, before, RpgCommand.check('gate'), 1);
    final outcome = result.state.rpg!.lastOutcome!;
    expect(outcome.roll, 1);
    expect(outcome.total, 3);
    expect(outcome.success, isFalse);
    expect(outcome.resourceDeltas, {'health': -6, 'stamina': -2});
    expect(result.state.rpg!.resources, {'health': 0, 'stamina': 4});
    expect(result.state.rpg!.inventory, before.rpg!.inventory);
    expect(result.state.rpg!.xp, 10);
    expect(result.state.rpg!.level, 1);
    expect(result.state.facts['alarm'], 'yes');
    expect(result.state.facts.containsKey('gate_open'), isFalse);
    expect(
      () => _engine.actionMinutes(
        scenario,
        result.state,
        RpgCommand.check('gate'),
      ),
      throwsFormatException,
    );
    expect(_engine.narratorView(scenario, result.state)['xp'], 10);
  });

  test('consumables restore bounded resources, consume one unit and never draw a roll', () {
    final scenario = _scenario(rules: _rules());
    final before = _initial(scenario, seed: 7);
    final result = _command(scenario, before, RpgCommand.useItem('tonic'), 1);
    expect(result.state.minute, 1);
    expect(result.state.randomState, before.randomState);
    expect(result.state.rpg!.resources, {'health': 10, 'stamina': 8});
    expect(result.state.rpg!.inventory['tonic'], 1);
    expect(result.state.rpg!.lastOutcome!.itemDeltas, {'tonic': -1});
    expect(result.state.rpg!.lastOutcome!.resourceDeltas, {
      'health': 4,
      'stamina': 2,
    });
    expect(result.state.rpg!.lastOutcome!.roll, isNull);
    expect(result.state.rpg!.xp, 0);
    expect(result.state.rpg!.attempts, isEmpty);
    expect(
      result.events.where(
        (event) => event.kind == WorldEventKind.setRandomState,
      ),
      isEmpty,
    );
    expect(
      () => _engine.actionMinutes(
        scenario,
        result.state,
        RpgCommand.useItem('tonic'),
      ),
      throwsFormatException,
    ); // Do not waste another item at full resources.
    expect(_engine.narratorView(scenario, result.state)['level'], 1);
    final empty = _initial(_scenario(rules: _rules(item: {'initial': 0})));
    expect(
      () => _engine.actionMinutes(
        _scenario(rules: _rules(item: {'initial': 0})),
        empty,
        RpgCommand.useItem('tonic'),
      ),
      throwsFormatException,
    );
  });

  test('unmet location, facts, resource costs and unknown commands cannot change a snapshot', () {
    final scenario = _scenario(rules: _rules());
    final cases = [
      (
        scenario,
        _initial(scenario, location: 'road'),
        RpgCommand.check('gate'),
      ),
      (scenario, _initial(scenario, facts: {}), RpgCommand.check('gate')),
      (scenario, _initial(scenario), RpgCommand.check('unknown')),
      (scenario, _initial(scenario), RpgCommand.useItem('unknown')),
    ];
    final poor = _scenario(rules: _rules(stamina: 1));
    cases.add((poor, _initial(poor), RpgCommand.check('gate')));
    for (final (definition, state, command) in cases) {
      final snapshot = canonicalJson(state.toJson());
      expect(
        () => _engine.actionMinutes(definition, state, command),
        throwsFormatException,
      );
      expect(canonicalJson(state.toJson()), snapshot);
    }
  });

  test(
    'bounded repeat attempts and XP thresholds have no implicit stat bonuses',
    () {
      final scenario = _scenario(
        rules: _rules(
          check: {'maxAttempts': 3},
          success: {'xp': 50},
          failure: {'xp': 50},
          thresholds: [50, 120],
        ),
      );
      var state = _initial(scenario);
      for (var revision = 1; revision <= 3; revision++) {
        state = _command(
          scenario,
          state,
          RpgCommand.check('gate'),
          revision,
        ).state;
        expect(state.rpg!.attempts['gate'], revision);
        expect(state.rpg!.xp, revision * 50);
        expect(state.rpg!.level, revision < 3 ? 2 : 3);
        expect(state.rpg!.lastOutcome!.modifier, 2);
      }
      expect(
        () => _engine.actionMinutes(scenario, state, RpgCommand.check('gate')),
        throwsFormatException,
      );
    },
  );

  test(
    'boundary seeds give portable nonzero deterministic state and a stored d20',
    () {
      final scenario = _scenario(rules: _rules());
      for (final (seed, next, roll) in [
        (1, 16807, 8),
        (7, 117649, 10),
        (rpgMaxMinute - 1, 2147466840, 1),
        (rpgMaxMinute, 16807, 8),
      ]) {
        final before = _initial(scenario, seed: seed);
        final first = _command(scenario, before, RpgCommand.check('gate'), 1);
        final second = _command(scenario, before, RpgCommand.check('gate'), 1);
        expect(first.state.randomState, next);
        expect(first.state.rpg!.lastOutcome!.roll, roll);
        expect(
          canonicalJson(first.events.map((event) => event.toJson()).toList()),
          canonicalJson(second.events.map((event) => event.toJson()).toList()),
        );
        expect(before.randomState, seed);
      }
    },
  );

  test(
    'an action may end at the portable time limit but cannot advance beyond it',
    () {
      final scenario = _scenario(rules: _rules());
      final before = reduceWorld(_initial(scenario), [
        WorldEvent.advanceTime(rpgMaxMinute - 5),
      ]);
      expect(
        _engine.actionMinutes(scenario, before, RpgCommand.check('gate')),
        5,
      );
      final result = _command(scenario, before, RpgCommand.check('gate'), 1);
      expect(result.state.minute, rpgMaxMinute);
      expect(result.state.rpg!.lastOutcome!.minute, rpgMaxMinute);
      expect(
        () => _engine.actionMinutes(
          scenario,
          result.state,
          RpgCommand.useItem('tonic'),
        ),
        throwsFormatException,
      );
    },
  );

  test('models and events round trip exactly and reject forged chronology or metadata', () {
    final scenario = _scenario(rules: _rules());
    final before = _initial(scenario);
    final result = _command(scenario, before, RpgCommand.check('gate'), 1);
    final persisted = result.events
        .map((event) => WorldEvent.fromJson(event.toJson()))
        .toList();
    final replay = reduceWorld(WorldState.fromJson(before.toJson()), persisted);
    expect(
      canonicalJson(replay.toJson()),
      canonicalJson(result.state.toJson()),
    );
    expect(
      canonicalJson(RpgState.fromJson(result.state.rpg!.toJson()).toJson()),
      canonicalJson(result.state.rpg!.toJson()),
    );
    expect(
      () => result.state.rpg!.attempts['gate'] = 0,
      throwsUnsupportedError,
    );
    expect(
      () => result.state.rpg!.lastOutcome!.resourceDeltas.clear(),
      throwsUnsupportedError,
    );
    for (final mutation in [
      {'schema': 2},
      {'revision': 0},
      {'minute': 0},
      {'extra': true},
      {
        'attempts': {'gate': 0},
      },
      {'level': 0},
    ]) {
      expect(
        () => RpgState.fromJson({...result.state.rpg!.toJson(), ...mutation}),
        throwsFormatException,
      );
    }
    for (final mutation in [
      {'roll': 21},
      {'total': 99},
      {'success': false},
      {'evidenceId': 'model:guess'},
      {
        'itemDeltas': {'tonic': 0},
      },
      {'extra': 'injected'},
    ]) {
      expect(
        () => RpgOutcome.fromJson({
          ...result.state.rpg!.lastOutcome!.toJson(),
          ...mutation,
        }),
        throwsFormatException,
      );
    }
    expect(
      () => _engine.planCommand(
        scenario,
        before,
        command: RpgCommand.check('gate'),
        revision: 1,
        requestId: 'no-time',
      ),
      throwsFormatException,
    );
    expect(
      () => reduceWorld(result.state, [WorldEvent.setRpg(result.state.rpg!)]),
      throwsFormatException,
    );
  });

  test('definition validation catches malformed persisted resource and inventory projections', () {
    final scenario = _scenario(rules: _rules());
    final before = _initial(scenario);
    for (final change in [
      {
        'resources': {'health': 6},
      },
      {
        'resources': {'health': 6, 'stamina': 9},
      },
      {
        'resources': {'health': 6, 'stamina': 6, 'unknown': 1},
      },
      {
        'inventory': {'tonic': 4, 'future-item': 0},
      },
      {
        'inventory': {'tonic': 2},
      },
    ]) {
      final world = _mutable(before.toJson());
      (world['rpg'] as Map<String, dynamic>).addAll(change);
      final malformed = WorldState.fromJson(world);
      expect(
        () => _engine.bootstrap(scenario, malformed, 1),
        throwsFormatException,
      );
      expect(
        () => _engine.narratorView(scenario, malformed),
        throwsFormatException,
      );
    }
  });

  test('narrator view contains current inventory and selected outcome without future rules', () {
    final scenario = _scenario(rules: _rules());
    final before = _initial(scenario, seed: rpgMaxMinute - 1);
    final initial = canonicalJson(_engine.narratorView(scenario, before));
    for (final hidden in [
      'UNSEEN_LOOT_LABEL',
      'HIDDEN_FUTURE_CHECK',
      'HIDDEN_PREREQUISITE',
      'HIDDEN_REWARD_TEXT',
      'SUCCESS_ONLY_TEXT',
      'requiresFacts',
      'maxAttempts',
    ]) {
      expect(initial, isNot(contains(hidden)));
    }
    final after = _command(scenario, before, RpgCommand.check('gate'), 1).state;
    final view = _engine.narratorView(scenario, after);
    expect(canonicalJson(view), contains('The lock resists your attempt.'));
    expect(canonicalJson(view), isNot(contains('SUCCESS_ONLY_TEXT')));
    expect(canonicalJson(view), isNot(contains('UNSEEN_LOOT_LABEL')));
    expect(
      _engine
          .narratorView(scenario, after, includeOutcome: false)
          .containsKey('outcome'),
      isFalse,
    );
    expect(() => view['xp'] = 1000, throwsUnsupportedError);
    final resourceOnly = _scenario(
      rules: {
        'resources': [
          {'id': 'supplies', 'label': 'Supplies', 'initial': 3, 'max': 5},
        ],
      },
    );
    final resources = _engine.narratorView(
      resourceOnly,
      _initial(resourceOnly),
    );
    expect(resources.containsKey('xp'), isFalse);
    expect(resources.containsKey('level'), isFalse);
    final xpOnly = _scenario(rules: _rules(thresholds: []));
    final experienced = _command(
      xpOnly,
      _initial(xpOnly),
      RpgCommand.check('gate'),
      1,
    ).state;
    expect(experienced.rpg!.xp, 100);
    expect(experienced.rpg!.level, 1);
    expect(_engine.narratorView(xpOnly, experienced)['xp'], 100);
    expect(
      _engine.narratorView(xpOnly, experienced).containsKey('level'),
      isFalse,
    );
  });
}
