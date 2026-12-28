import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/data/seed_scenarios.dart';
import 'package:storyloom/v2/domain/character_profile.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/scenario_validation.dart';
import 'package:storyloom/v2/domain/social_policy.dart';
import 'package:storyloom/v2/domain/world_state.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_catalog.dart';

const _validator = ScenarioValidator();

// Decode once so intentional malformed-input mutations are accepted by the
// fixture maps themselves instead of failing a narrow Dart generic cast.
Map<String, Object?> _document() => _copy({
  'schema': 1,
  'id': 'user:validation-fixture',
  'revision': 1,
  'title': 'Validation fixture',
  'rating': 'general',
  'rpgEnabled': false,
  'actors': [
    {
      'id': 'npc:ari',
      'name': 'Ari',
      'source': {
        'character': {
          'ageYears': 25,
          'initialLocationId': 'hall',
          'public': {'description': 'Ari wears a blue coat.'},
          'values': ['loyalty'],
          'knowledge': ['The archive has a side entrance.'],
          'secrets': ['The fictional password is amber.'],
          'goals': [
            {
              'id': 'repair',
              'objective': 'Repair the lamp.',
              'activity': 'work',
            },
          ],
        },
      },
    },
    {
      'id': 'npc:bo',
      'name': 'Bo',
      'source': {
        'character': {'ageYears': 27},
      },
    },
  ],
  'locations': [
    {'id': 'hall', 'name': 'Hall', 'source': <String, Object?>{}},
    {'id': 'vault', 'name': 'Vault', 'source': <String, Object?>{}},
  ],
  'source': <String, Object?>{},
});

Map<String, Object?> _source(Map<String, Object?> document) =>
    document['source'] as Map<String, Object?>;

Map<String, Object?> _actor(Map<String, Object?> document, [int index = 0]) =>
    (document['actors'] as List)[index] as Map<String, Object?>;

Map<String, Object?> _character(
  Map<String, Object?> document, [
  int index = 0,
]) =>
    (_actor(document, index)['source'] as Map<String, Object?>)['character']
        as Map<String, Object?>;

Map<String, Object?> _copy(Map<String, Object?> document) =>
    jsonDecode(jsonEncode(document)) as Map<String, Object?>;

Map<String, Object?> _complete() {
  final document = _document();
  document['rpgEnabled'] = true;
  _source(document).addAll({
    'cover_art': 'assets/covers/scenario1.jpg',
    'background_art': 'scenario-asset:wallpaper',
    'rules': 'Keep fictional passwords and app credentials separate.',
    'lore': [
      {
        'name': 'Password',
        'type': 'secret',
        'description': 'The door password is amber.',
      },
    ],
    'playerSocial': {
      'ageYears': 25,
      'values': ['loyalty'],
      'romanceWith': ['npc:ari'],
    },
    'romanceEnabled': true,
    'experience': {
      'allowedModes': ['story', 'livingWorld'],
      'allowedActions': ['say', 'act', 'move', 'wait', 'rpg'],
      'entryLocationId': 'hall',
      'focusActorId': 'npc:ari',
      'travelLinks': [
        {'from': 'hall', 'to': 'vault'},
        {'from': 'vault', 'to': 'hall'},
      ],
    },
    'worldSimulation': {
      'timedEvents': [
        {
          'id': 'bell',
          'dueMinute': 15,
          'facts': {'bell': 'rung'},
          'publicNotice': 'The bell rings.',
          'witnessLocationId': 'hall',
        },
      ],
      'routines': [
        {
          'actorId': 'npc:ari',
          'segments': [
            {'minuteOfDay': 0, 'locationId': 'hall', 'activity': 'work'},
          ],
        },
      ],
      'tasks': [
        {
          'id': 'repair-lamp',
          'actorId': 'npc:ari',
          'goalId': 'repair',
          'locationId': 'hall',
          'durationMinutes': 15,
          'progress': 25,
          'completionFacts': {'lamp': 'repaired'},
        },
      ],
    },
    'narrativeArcs': [
      {
        'id': 'lamp',
        'steps': [
          {
            'id': 'repair',
            'completeWhen': [
              {'kind': 'goalCompleted', 'key': 'npc:ari', 'value': 'repair'},
            ],
            'revealWhen': [
              {'kind': 'playerAt', 'key': 'hall'},
            ],
          },
        ],
      },
    ],
    'rpg': {
      'resources': [
        {'id': 'stamina', 'label': 'Stamina', 'initial': 4, 'max': 8},
      ],
      'skills': [
        {'id': 'craft', 'label': 'Craft', 'modifier': 2},
      ],
      'items': [
        {
          'id': 'tonic',
          'label': 'Tonic',
          'initial': 1,
          'maxQuantity': 3,
          'effects': {'stamina': 2},
        },
      ],
      'checks': [
        {
          'id': 'archive',
          'label': 'Open the archive',
          'skill': 'craft',
          'dc': 10,
          'minutes': 5,
          'locationId': 'vault',
          'costs': {'stamina': 1},
          'requiresFacts': {'password': 'amber'},
          'success': {
            'facts': {'password': 'changed', 'apiKey': 'fictional clue'},
            'text': 'The hidden archive opens.',
            'xp': 50,
          },
          'failure': {
            'resources': {'stamina': -1},
            'text': 'The door stays shut.',
          },
        },
      ],
      'xpThresholds': [50, 150],
    },
  });
  _character(document)['social'] = {'openness': 30, 'romanceEnabled': true};
  _character(document)['romanceWith'] = ['player', 'npc:bo'];
  (_actor(document)['source'] as Map<String, Object?>)['image'] =
      'scenario-asset:ari';
  return _copy(document);
}

void _invalid(Object? document, {String? code, String? path}) {
  final report = _validator.inspect(document);
  expect(report.isValid, isFalse);
  expect(report.definition, isNull);
  expect(report.issues, isNotEmpty);
  if (code != null) {
    expect(report.issues.map((issue) => issue.code), contains(code));
  }
  if (path != null) {
    expect(report.issues.map((issue) => issue.path), contains(path));
  }
  expect(
    () => _validator.requireValid(document),
    throwsA(isA<ScenarioValidationException>()),
  );
}

void main() {
  test(
    'all sixteen bundled definitions pass without changing source, IDs or ages',
    () {
      final scenarios = LegacyScenarioCatalog().load();
      expect(scenarios, hasLength(16));
      for (var i = 0; i < scenarios.length; i++) {
        final scenario = scenarios[i];
        final original = canonicalJson(scenario.toJson());
        final report = _validator.inspect(scenario);
        expect(
          report.isValid,
          isTrue,
          reason: jsonEncode(report.issues.map((i) => i.toJson()).toList()),
        );
        expect(canonicalJson(report.definition!.toJson()), original);
        expect(
          canonicalJson(report.definition!.source),
          canonicalJson(SeedScenarios.all[i]),
        );
        expect(canonicalJson(scenario.toJson()), original);
        expect(() => _validator.validate(scenario), returnsNormally);
      }
      final academy = scenarios.firstWhere(
        (s) => s.id == 'legacy:arcanum-academy',
      );
      final valeria = scenarioCharacters(academy)
          .firstWhere((p) => p.name == 'Valeria Belmont');
      expect(valeria.ageYears, 13);
      expect(valeria.ageBand, CharacterAgeBand.minor);
      expect(academy.rating, AudienceRating.mature);
    },
  );

  test(
    'all structured authoring passes together and remains deeply immutable',
    () {
      final raw = _complete();
      final original = canonicalJson(raw);
      final report = _validator.inspect(raw);
      expect(
        report.isValid,
        isTrue,
        reason: jsonEncode(report.issues.map((i) => i.toJson()).toList()),
      );
      final scenario = report.definition!;
      expect(canonicalJson(scenario.toJson()), original);
      _character(raw)['secrets'] = ['Changed after validation'];
      _source(raw)['rules'] = 'Changed after validation';
      expect(canonicalJson(scenario.toJson()), original);
      expect(() => scenario.source.clear(), throwsUnsupportedError);
      expect(() => scenario.actors.clear(), throwsUnsupportedError);
      expect(() => report.issues.clear(), throwsUnsupportedError);
      expect(scenarioCharacters(scenario).first.secrets, [
        'The fictional password is amber.',
      ]);
    },
  );

  test('canonical edits need not rewrite retained legacy metadata or presentation names', () {
    final original = LegacyScenarioCatalog().load().first;
    final edited = ScenarioDefinition(
      id: 'user:edited-copy',
      revision: 2,
      title: 'My renamed scenario',
      rating: AudienceRating.general,
      rpgEnabled: false,
      actors: [
        for (final actor in original.actors)
          ScenarioEntity(
            id: actor.id,
            name: '${actor.name} renamed',
            source: actor.source,
          ),
      ],
      locations: original.locations,
      source: original.source,
    );
    final validated = _validator.requireValid(edited);
    expect(validated.title, 'My renamed scenario');
    expect(validated.rating, AudienceRating.general);
    expect(validated.rpgEnabled, isFalse);
    expect(canonicalJson(validated.source), canonicalJson(original.source));
    expect(validated.actors.first.id, original.actors.first.id);
    expect(validated.actors.first.source['name'], original.actors.first.name);
  });

  test('draft JSON budget validation permits incomplete documents without making them playable', () {
    final unfinished = {'title': '', 'actors': <Object?>[], 'todo': null};
    expect(() => ScenarioValidator.checkJson(unfinished), returnsNormally);
    _invalid(unfinished, code: 'required');
    _invalid(null, code: 'type');
    _invalid([], code: 'type');
  });

  test('JSON depth and node limits reject excessive work before immutable conversion', () {
    Object? nested = 0;
    for (var i = 0; i < ScenarioValidator.maxJsonDepth; i++) {
      nested = [nested];
    }
    expect(() => ScenarioValidator.checkJson(nested), returnsNormally);
    _invalid([nested], code: 'jsonDepth');
    final cycle = <Object?>[];
    cycle.add(cycle);
    _invalid(cycle, code: 'jsonDepth');
    expect(
      () => ScenarioValidator.checkJson(List.filled(99999, null)),
      returnsNormally,
    );
    _invalid(List.filled(100000, null), code: 'jsonNodes');
    expect(
      () => ScenarioValidator.checkJson({'values': List.filled(99997, null)}),
      returnsNormally,
    );
    _invalid({'values': List.filled(99998, null)}, code: 'jsonNodes');
  });

  test(
    'UTF-8 and canonical escaping both count toward bounded document sizes',
    () {
      expect(() => ScenarioValidator.checkJson('x' * 65536), returnsNormally);
      _invalid('x' * 65537, code: 'jsonString');
      _invalid('€' * 21846, code: 'jsonString');
      _invalid(List.filled(32, 'x' * 65536), code: 'jsonBytes');
      // Each newline has one UTF-8 byte but two JSON escape bytes.
      _invalid(List.filled(16, '\n' * 65536), code: 'jsonBytes');
    },
  );

  test('non-JSON values, map keys and nonfinite numbers become safe validation issues', () {
    for (final value in [DateTime(2020), double.nan, double.infinity]) {
      _invalid({'value': value}, code: 'jsonType');
    }
    _invalid({3: 'not a JSON key'}, code: 'jsonKey');
    expect(
      () => ScenarioValidator.checkJson({'finite': 1.25}),
      returnsNormally,
    );
  });

  test('unpaired UTF-16 surrogates cannot be published and later fail portable export', () {
    for (final malformed in [
      String.fromCharCode(0xd800),
      String.fromCharCode(0xdc00),
      String.fromCharCodes([0xd800, 0x61]),
      String.fromCharCodes([0xdc00, 0xd800]),
    ]) {
      _invalid({..._document(), 'title': malformed}, code: 'jsonUnicode');
      _invalid({malformed: 'value'}, code: 'jsonUnicode');
    }
    final validPair = String.fromCharCodes([0xd83c, 0xdf0d]);
    final document = _document()..['title'] = 'World $validPair';
    expect(_validator.requireValid(document).title, 'World $validPair');
    expect(
      () => ScenarioValidator.checkJson({validPair: validPair}),
      returnsNormally,
    );
  });

  test(
    'wrapper and entity fields are exact and cannot carry adventure state',
    () {
      for (final field in [
        'story',
        'messages',
        'memories',
        'knowledge',
        'timelines',
        'minute',
        'randomState',
      ]) {
        final raw = _document()..[field] = 'private play state';
        _invalid(raw, code: 'unknownField', path: '\$.$field');
      }
      final raw = _document();
      _actor(raw)['activity'] = 'work';
      _invalid(raw, code: 'unknownField', path: r'$.actors[0].activity');
      _invalid({..._document(), 'schema': 2}, code: 'schema');
      _invalid({..._document(), 'schema': 1.0}, code: 'schema');
      _invalid({..._document(), 'rpgEnabled': 1}, code: 'type');
    },
  );

  test(
    'IDs and publication sizes are bounded without trimming or renaming input',
    () {
      for (final bad in [
        '',
        ' user:fixture',
        'user:fixture ',
        'user:\nfixture',
        'user:\u200bfixture',
        'x' * 129,
        1,
      ]) {
        final raw = _document()..['id'] = bad;
        _invalid(raw, path: r'$.id');
        expect(raw['id'], bad);
      }
      _invalid({..._document(), 'revision': 0}, code: 'number');
      _invalid({..._document(), 'revision': 0x80000000}, code: 'number');
      _invalid({..._document(), 'title': 'x' * 241}, code: 'text');
      final raw = _document();
      _actor(raw)['id'] = 42;
      _invalid(raw, path: r'$.actors[0].id');
      _actor(raw)['id'] = 'x' * 513;
      _invalid(raw, path: r'$.actors[0].id');
      _actor(raw)['id'] = 'x' * 512;
      expect(_validator.inspect(raw).isValid, isTrue);
      final deadline = _complete();
      ((_source(deadline)['worldSimulation'] as Map)['timedEvents'] as List)
              .first['id'] =
          ' ambiguous-event ';
      _invalid(deadline, code: 'identity');
      final resource = _complete();
      ((_source(resource)['rpg'] as Map)['resources'] as List).first['id'] =
          'stamina\u200b';
      _invalid(resource, code: 'identity');
    },
  );

  test('global identities reject player, duplicate actors and actor/location collisions', () {
    for (final duplicate in ['player', 'npc:bo', 'hall']) {
      final raw = _document();
      _actor(raw)['id'] = duplicate;
      _invalid(raw, code: 'duplicate');
    }
    final raw = _document();
    raw['actors'] = [
      for (var i = 0; i < 257; i++)
        {'id': 'npc:$i', 'name': 'Actor $i', 'source': <String, Object?>{}},
    ];
    _invalid(raw, code: 'count', path: r'$.actors');
    raw['actors'] = [];
    raw['locations'] = [
      for (var i = 0; i < 257; i++)
        {
          'id': 'location:$i',
          'name': 'Location $i',
          'source': <String, Object?>{},
        },
    ];
    _invalid(raw, code: 'count', path: r'$.locations');
  });

  test(
    'character text, public views, goals and social fields are strictly typed',
    () {
      final invalidProfiles = <Map<String, Object?>>[
        {'description': 5},
        {'ageYears': '25'},
        {'ageYears': 151},
        {
          'knowledge': [
            {'claim': 'not the authored list schema'},
          ],
        },
        {
          'public': {'description': false},
        },
        {
          'public': {'secrets': 'This is not a public field'},
        },
        {
          'social': {'warmth': '50'},
        },
        {
          'social': {'automaticLove': true},
        },
        {
          'goals': [
            {'id': 'goal', 'objective': 'Read', 'progress': 100},
          ],
        },
        {
          'goals': [
            {'id': 'goal', 'objective': 'Read'},
            'mixed goal format',
          ],
        },
        {
          'goals': [
            {'id': 'goal', 'objective': 'Read', 'activity': 'fight'},
          ],
        },
        {'energy': 100},
      ];
      for (final invalid in invalidProfiles) {
        final raw = _document();
        _character(raw).addAll(invalid);
        _invalid(raw);
      }
    },
  );

  test('disabled or age-unknown romance still validates counterpart declarations eagerly', () {
    for (final counterpart in [
      'npc:bo',
      ['missing'],
      ['npc:bo', 'npc:bo'],
      ['npc:ari'],
      [true],
    ]) {
      final raw = _document();
      _source(raw)['romanceEnabled'] = false;
      _character(raw).addAll({
        'ageYears': null,
        'social': {'romanceEnabled': false},
        'romanceWith': counterpart,
      });
      _invalid(raw);
    }
    for (final player in [
      {'ageYears': 'adult'},
      {
        'traits': {'romanceEnabled': 'false'},
      },
      {
        'romanceWith': ['player'],
      },
      {
        'romanceWith': ['missing'],
      },
      {
        'romanceWith': ['npc:ari', 'npc:ari'],
      },
      {'values': 'loyalty'},
      {'automaticAttraction': true},
    ]) {
      final raw = _document();
      _source(raw).addAll({'romanceEnabled': false, 'playerSocial': player});
      _invalid(raw);
    }
  });

  test('mature rating and adult annotations never rewrite minor or ambiguous biographies', () {
    final raw = _document()..['rating'] = 'mature';
    _character(
      raw,
    ).addAll({'ageYears': 25, 'description': 'Age: 13. A young apprentice.'});
    _character(raw, 1).addAll({
      'ageYears': 25,
      'description': 'Age: 26. Contradictory adult labels.',
    });
    _source(raw)['playerSocial'] = {'ageYears': 25};
    final original = canonicalJson(raw);
    final scenario = _validator.requireValid(raw);
    expect(canonicalJson(scenario.toJson()), original);
    final profiles = scenarioCharacters(scenario);
    expect(profiles[0].ageYears, 13);
    expect(profiles[0].ageBand, CharacterAgeBand.minor);
    expect(profiles[1].ageBand, CharacterAgeBand.unknown);
    final policies = SocialPolicyResolver(scenario);
    expect(policies.forPair('player', 'npc:ari').romanceEligible, isFalse);
    expect(policies.forPair('player', 'npc:bo').romanceEligible, isFalse);
    expect(
      () => WorldState.initial(
        scenario,
        mode: ExperienceMode.story,
        playerName: 'Player',
        randomSeed: 1,
      ),
      throwsFormatException,
    );
  });

  test('structured subsystem failures are all checked before a definition is published', () {
    final raw = _complete();
    final source = _source(raw);
    (source['experience'] as Map)['entryLocationId'] = 'missing';
    ((source['worldSimulation'] as Map)['routines'] as List).first['actorId'] =
        'player';
    final arc = (source['narrativeArcs'] as List).first as Map;
    ((arc['steps'] as List).first['completeWhen'] as List).first['value'] =
        'missing-goal';
    ((source['rpg'] as Map)['checks'] as List).first['skill'] = 'missing-skill';
    final report = _validator.inspect(raw);
    expect(report.isValid, isFalse);
    expect(report.definition, isNull);
    expect(
      report.issues.map((issue) => issue.code),
      containsAll(['experience', 'simulation', 'narrative', 'rpg']),
    );
    final missingLocation = _document();
    _character(missingLocation)['initialLocationId'] = 'missing';
    _invalid(missingLocation, code: 'reference');
    final noOptIn = _complete()..['rpgEnabled'] = false;
    _invalid(noOptIn, code: 'rpg');
  });

  test('narrative authoring rejects unknown fields and malformed conditions rather than ignoring them', () {
    final mutations = <void Function(Map<String, Object?>)>[
      (arc) => arc['secretAction'] = 'set player location',
      (arc) => arc['kind'] = 'unrecognized',
      (arc) => arc['priority'] = 101,
      (arc) => (arc['steps'] as List).first['secretAction'] = true,
      (arc) =>
          ((arc['steps'] as List).first['completeWhen'] as List)
                  .first['operation'] =
              'forceChoice',
      (arc) => (arc['steps'] as List).first['completeWhen'] = [
        {'kind': 'minuteAtLeast', 'key': 'clock', 'minute': 0x80000000},
      ],
      (arc) => (arc['steps'] as List).first['completeWhen'] = [],
    ];
    for (final mutate in mutations) {
      final raw = _complete();
      mutate(
        (_source(raw)['narrativeArcs'] as List).first as Map<String, Object?>,
      );
      _invalid(raw);
    }
  });

  test('credential positions are rejected while fictional secrets and fact keys survive', () {
    const sensitive = 'DO_NOT_ECHO_THIS_CREDENTIAL_VALUE';
    for (final field in [
      'apiKey',
      'api_key',
      'settings',
      'providerProfiles',
      'headers',
    ]) {
      final raw = _document();
      _source(raw)[field] = sensitive;
      final report = _validator.inspect(raw);
      expect(report.isValid, isFalse);
      expect(report.issues.map((i) => i.code), contains('transportField'));
      expect(
        jsonEncode(report.issues.map((i) => i.toJson()).toList()),
        isNot(contains(sensitive)),
      );
      try {
        _validator.requireValid(raw);
        fail('Expected a bounded validation exception');
      } on ScenarioValidationException catch (error) {
        expect(error, isA<FormatException>());
        expect(error.source, isNull);
        expect(error.toString(), isNot(contains(sensitive)));
      }
    }
    final raw = _complete();
    expect(
      canonicalJson(_validator.requireValid(raw).toJson()),
      canonicalJson(raw),
    );
  });

  test('artwork validation is syntax-only but covers canonical and retained legacy positions', () {
    final valid = _complete();
    // Attachment bytes are checked by ScenarioPackage, not this pure validator.
    expect(_validator.inspect(valid).isValid, isTrue);
    for (final path in [
      '/private/documents/cover.png',
      'file:///tmp/cover.png',
      'https://example.invalid/cover.png?token=private',
      '../cover.png',
    ]) {
      final raw = _document();
      _source(raw)['cover_art'] = path;
      _invalid(raw, code: 'artwork');
    }
    final variants = <void Function(Map<String, Object?>)>[
      (raw) => (_actor(raw)['source'] as Map)['image'] = '/private/actor.png',
      (raw) => ((raw['locations'] as List).first['source'] as Map)['image'] =
          '/private/location.png',
      (raw) => _source(raw)['npcs'] = [
        {'name': 'Old NPC', 'image': '/private/old-actor.png'},
      ],
      (raw) => _source(raw)['locations'] = [
        {'name': 'Old place', 'image': '/private/old-place.png'},
      ],
    ];
    for (final mutate in variants) {
      final raw = _document();
      mutate(raw);
      _invalid(raw, code: 'artwork');
    }
  });

  test('reports stay bounded and immutable when many independent fields are invalid', () {
    final raw = _document();
    raw['actors'] = [
      for (var i = 0; i < 100; i++)
        {
          'id': '',
          'name': '',
          'source': {
            'character': {'unknown': true},
          },
        },
    ];
    final report = _validator.inspect(raw);
    expect(report.issues, hasLength(ScenarioValidator.maxIssues));
    expect(
      () => report.issues.add(
        ScenarioIssue(path: r'$', code: 'extra', message: 'extra'),
      ),
      throwsUnsupportedError,
    );
    final issue = ScenarioIssue(
      path: 'p' * 1000,
      code: 'c' * 1000,
      message: 'm' * 1000,
    );
    expect(issue.path.length, 256);
    expect(issue.code.length, 64);
    expect(issue.message.length, 240);
    final issues = <ScenarioIssue>[issue];
    final manual = ScenarioValidationReport(
      issues: issues,
      definition: _validator.requireValid(_document()),
    );
    final error = ScenarioValidationException(issues);
    issues.clear();
    expect(manual.issues, hasLength(1));
    expect(manual.isValid, isFalse);
    expect(error.issues, hasLength(1));
    expect(() => error.issues.clear(), throwsUnsupportedError);
  });

  test('a valid inspection is deterministic and changing input after it has no effect', () {
    final original = _complete();
    final duplicate = _copy(original);
    final first = _validator.inspect(original);
    final second = _validator.inspect(duplicate);
    expect(first.isValid, isTrue);
    expect(second.isValid, isTrue);
    expect(
      canonicalJson(first.definition!.toJson()),
      canonicalJson(second.definition!.toJson()),
    );
    _source(duplicate).clear();
    expect(
      canonicalJson(first.definition!.toJson()),
      canonicalJson(second.definition!.toJson()),
    );
  });
}
