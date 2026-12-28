import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/application/scenario_authoring_service.dart';
import 'package:storyloom/v2/application/scenario_catalog.dart';
import 'package:storyloom/v2/domain/character_profile.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/scenario_assets.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/scenario_draft.dart';
import 'package:storyloom/v2/domain/scenario_package.dart';
import 'package:storyloom/v2/domain/scenario_validation.dart';
import 'package:storyloom/v2/domain/world_state.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_catalog.dart';

ScenarioDefinition _scenario({
  String id = 'custom:archive',
  int revision = 3,
  AudienceRating rating = AudienceRating.general,
  bool artwork = false,
}) => ScenarioDefinition(
  id: id,
  revision: revision,
  title: 'An unfinished archive',
  rating: rating,
  rpgEnabled: false,
  actors: [
    ScenarioEntity(
      id: 'npc:guide',
      name: 'Ari',
      source: {
        'name': 'Original authored label',
        'character': {
          'ageYears': 17,
          'initialLocationId': 'location:hall',
          'public': {'description': 'An archive apprentice.'},
          'secrets': ['A private authored detail.'],
        },
      },
    ),
    ScenarioEntity(id: 'npc:visitor', name: 'Bo', source: {}),
  ],
  locations: [
    ScenarioEntity(id: 'location:hall', name: 'Hall', source: {}),
    ScenarioEntity(id: 'location:garden', name: 'Garden', source: {}),
  ],
  source: {
    'description': 'Explore an archive at your own pace.',
    'rules': 'Respect the player’s decisions.\nPreserve this exact text.',
    'experience': {
      'entryLocationId': 'location:hall',
      'focusActorId': 'npc:guide',
      'travelLinks': [
        {'from': 'location:hall', 'to': 'location:garden'},
      ],
    },
    if (artwork) 'cover_art': 'scenario-asset:cover',
  },
);

ScenarioAsset _asset({String id = 'cover'}) => ScenarioAsset(
  id: id,
  mimeType: 'image/png',
  bytes: base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8A'
    'AwMCAO7peWQAAAAASUVORK5CYII=',
  ),
);

/// Recording ports test service routing and tokens. The SQLite suite owns
/// transaction, persistence and competing-writer behavior.
final class _Catalog implements ScenarioCatalog {
  final definitions = <String, Map<int, ScenarioDefinition>>{};
  final attachments = <String, List<ScenarioAsset>>{};
  final reads = <(String, int?)>[];
  final assetReads = <(String, int)>[];
  final publications =
      <
        ({
          ScenarioDefinition definition,
          int expected,
          ScenarioOrigin origin,
          List<ScenarioAsset> assets,
        })
      >[];
  Exception? publishFailure;

  void seed(
    ScenarioDefinition scenario, {
    List<ScenarioAsset> assets = const [],
  }) {
    (definitions[scenario.id] ??= {})[scenario.revision] = scenario;
    attachments['${scenario.id}:${scenario.revision}'] = List.unmodifiable(
      assets,
    );
  }

  @override
  Future<ScenarioDefinition> getScenario(String id, {int? revision}) async {
    reads.add((id, revision));
    final versions = definitions[id];
    if (versions == null || versions.isEmpty) {
      throw StateError('Scenario not found');
    }
    final selected = revision ?? (versions.keys.toList()..sort()).last;
    return versions[selected] ?? (throw StateError('Revision not found'));
  }

  @override
  Future<List<ScenarioAsset>> assetsForScenario(String id, int revision) async {
    assetReads.add((id, revision));
    return attachments['$id:$revision'] ?? const [];
  }

  @override
  Future<List<int>> listScenarioRevisions(String id) async =>
      (definitions[id]?.keys.toList() ?? <int>[])..sort();

  @override
  Future<List<ScenarioSummary>> listScenarios() async => [
    for (final versions in definitions.values)
      ScenarioSummary.fromDefinition(
        versions[(versions.keys.toList()..sort()).last]!,
        ScenarioOrigin.authored,
      ),
  ];

  @override
  Future<ScenarioPublication> publishScenario({
    required ScenarioDefinition definition,
    required int expectedLatestRevision,
    ScenarioOrigin origin = ScenarioOrigin.authored,
    List<ScenarioAsset> assets = const [],
  }) async {
    publications.add((
      definition: definition,
      expected: expectedLatestRevision,
      origin: origin,
      assets: List.unmodifiable(assets),
    ));
    final failure = publishFailure;
    if (failure != null) throw failure;
    return ScenarioPublication(definition: definition, alreadyStored: false);
  }
}

final class _DraftStore implements ScenarioDraftStore {
  final documents = <String, ScenarioDraft>{};
  final attachments = <String, List<ScenarioAsset>>{};
  final saves =
      <({ScenarioDraft draft, int expected, List<ScenarioAsset>? assets})>[];
  final publications = <(String, int)>[];
  Exception? publishFailure;

  @override
  Future<ScenarioDraft> saveDraft(
    ScenarioDraft draft, {
    required int expectedVersion,
    List<ScenarioAsset>? assets,
  }) async {
    saves.add((draft: draft, expected: expectedVersion, assets: assets));
    final current = documents[draft.draftId];
    if ((current?.version ?? 0) != expectedVersion) {
      throw DraftVersionConflict(expectedVersion, current?.version ?? 0);
    }
    if (current?.isPublished ?? false) throw StateError('Published draft');
    final saved = draft.withVersion(expectedVersion + 1);
    documents[draft.draftId] = saved;
    if (assets != null) attachments[draft.draftId] = List.unmodifiable(assets);
    return saved;
  }

  @override
  Future<ScenarioDraft> getDraft(String id) async =>
      documents[id] ?? (throw StateError('Draft not found'));

  @override
  Future<List<ScenarioDraft>> listDrafts({
    bool includePublished = false,
  }) async => documents.values
      .where((draft) => includePublished || !draft.isPublished)
      .toList();

  @override
  Future<List<ScenarioAsset>> assetsForDraft(String id) async =>
      attachments[id] ?? const [];

  @override
  Future<void> deleteDraft(String id, {required int expectedVersion}) async {
    final current = await getDraft(id);
    if (current.version != expectedVersion) {
      throw DraftVersionConflict(expectedVersion, current.version);
    }
    documents.remove(id);
    attachments.remove(id);
  }

  @override
  Future<ScenarioPublication> publishDraft(
    String id, {
    required int expectedVersion,
  }) async {
    publications.add((id, expectedVersion));
    final failure = publishFailure;
    if (failure != null) throw failure;
    final draft = await getDraft(id);
    if (draft.version != expectedVersion) {
      throw DraftVersionConflict(expectedVersion, draft.version);
    }
    final definition = const ScenarioValidator().requireValid(draft.document);
    return ScenarioPublication(definition: definition, alreadyStored: false);
  }
}

void main() {
  const validator = ScenarioValidator();

  test(
    'new drafts keep a complete wire shape while an empty title is editable',
    () {
      final draft = ScenarioDraft.create(
        draftId: 'draft:new',
        scenarioId: 'custom:new',
      );
      expect(draft.version, 0);
      expect(draft.baseRevision, 0);
      expect(draft.document['revision'], 1);
      expect(draft.document['title'], '');
      expect(draft.isPublished, isFalse);
      expect(validator.inspect(draft.document).isValid, isFalse);
      final ready = draft.update(title: 'A new story');
      expect(validator.inspect(ready.document).isValid, isTrue);
      expect(draft.document['title'], '');
      expect(ready.document['id'], 'custom:new');
    },
  );

  test(
    'renaming and reordering entities retain IDs, rules and authored source',
    () {
      final scenario = _scenario();
      final original = canonicalJson(scenario.toJson());
      final draft =
          ScenarioDraft.editing(draftId: 'draft:edit', scenario: scenario)
              .renameActor('npc:guide', 'Renamed guide')
              .renameLocation('location:hall', 'Archive hall')
              .reorderActors(['npc:visitor', 'npc:guide'])
              .reorderLocations(['location:garden', 'location:hall']);
      final result = validator.requireValid(draft.document);
      expect(result.revision, 4);
      expect(result.actors.map((actor) => actor.id), [
        'npc:visitor',
        'npc:guide',
      ]);
      expect(result.actors.last.name, 'Renamed guide');
      expect(result.locations.map((place) => place.id), [
        'location:garden',
        'location:hall',
      ]);
      expect(result.locations.last.name, 'Archive hall');
      expect(canonicalJson(result.source), canonicalJson(scenario.source));
      expect(
        canonicalJson(result.actors.last.source),
        canonicalJson(scenario.actors.first.source),
      );
      expect(result.actors.last.source['name'], 'Original authored label');
      expect(canonicalJson(scenario.toJson()), original);
    },
  );

  test('put replaces by stable ID, appends new IDs and rejects collisions or invalid reorders', () {
    final initial = ScenarioDraft.editing(
      draftId: 'draft:put',
      scenario: _scenario(),
    );
    final changed = initial
        .putActor(
          ScenarioEntity(
            id: 'npc:visitor',
            name: 'Visitor renamed',
            source: {'note': 'Exact'},
          ),
        )
        .putActor(ScenarioEntity(id: 'npc:new', name: 'New actor', source: {}))
        .putLocation(
          ScenarioEntity(id: 'location:new', name: 'New room', source: {}),
        );
    final actors = requireList(
      changed.document['actors'],
      'actors',
    ).map(jsonObject).toList();
    expect(actors.map((actor) => actor['id']), [
      'npc:guide',
      'npc:visitor',
      'npc:new',
    ]);
    expect(actors[1]['name'], 'Visitor renamed');
    expect(
      requireList(changed.document['locations'], 'locations'),
      hasLength(3),
    );
    for (final ids in [
      ['npc:guide'],
      ['npc:guide', 'npc:guide'],
      ['npc:guide', 'npc:missing'],
      ['npc:guide', 'npc:visitor', 'npc:extra'],
    ]) {
      expect(() => initial.reorderActors(ids), throwsFormatException);
    }
    expect(
      () => initial.putActor(
        ScenarioEntity(id: 'location:hall', name: 'Collision', source: {}),
      ),
      throwsFormatException,
    );
    expect(
      () => initial.putLocation(
        ScenarioEntity(id: 'player', name: 'Collision', source: {}),
      ),
      throwsFormatException,
    );
    expect(
      () => initial.renameActor('missing', 'Unknown'),
      throwsFormatException,
    );
    expect(() => initial.removeLocation('missing'), throwsFormatException);
  });

  test('removals retain unresolved references until the author explicitly repairs them', () {
    final initial = ScenarioDraft.editing(
      draftId: 'draft:remove',
      scenario: _scenario(),
    );
    final incomplete = initial
        .removeActor('npc:guide')
        .removeLocation('location:hall');
    expect(validator.inspect(incomplete.document).isValid, isFalse);
    expect(
      canonicalJson(incomplete.document['source']),
      canonicalJson(initial.document['source']),
    );
    final repaired = incomplete.removeSourceField('experience');
    expect(validator.inspect(repaired.document).isValid, isTrue);
    final blankName = initial.renameActor('npc:guide', '');
    expect(validator.inspect(blankName.document).isValid, isFalse);
  });

  test('all frozen built-ins can be copied without changing entity IDs, references or prose', () {
    for (final original in LegacyScenarioCatalog().load()) {
      final before = canonicalJson(original.toJson());
      final copy = ScenarioDraft.copying(
        draftId: 'draft:${original.id}',
        newScenarioId: 'custom:${original.id}',
        scenario: original,
      );
      expect(copy.baseRevision, 0);
      expect(copy.document['revision'], 1);
      expect(
        canonicalJson(copy.document),
        canonicalJson({
          ...original.toJson(),
          'id': 'custom:${original.id}',
          'revision': 1,
        }),
      );
      expect(
        validator.inspect(copy.document).isValid,
        isTrue,
        reason: original.id,
      );
      expect(canonicalJson(original.toJson()), before);
      expect(
        () => ScenarioDraft.editing(draftId: 'blocked', scenario: original),
        throwsFormatException,
      );
    }
    expect(
      () =>
          ScenarioDraft.create(draftId: 'blocked', scenarioId: 'legacy:custom'),
      throwsFormatException,
    );
    final scenario = _scenario();
    expect(
      () => ScenarioDraft.copying(
        draftId: 'same',
        newScenarioId: scenario.id,
        scenario: scenario,
      ),
      throwsFormatException,
    );
  });

  test('copying and general edits never infer ages or bypass mature audience opt-in', () {
    final original = _scenario(rating: AudienceRating.mature);
    final draft = ScenarioDraft.copying(
      draftId: 'draft:maturity',
      newScenarioId: 'custom:maturity',
      scenario: original,
    ).update(title: 'A different title', rpgEnabled: true);
    final definition = validator.requireValid(draft.document);
    expect(definition.rating, AudienceRating.mature);
    expect(definition.rpgEnabled, isTrue);
    final profiles = scenarioCharacters(definition);
    expect(profiles.first.ageBand, CharacterAgeBand.minor);
    expect(profiles.first.ageYears, 17);
    expect(profiles.last.ageBand, CharacterAgeBand.unknown);
    expect(
      canonicalJson(definition.actors.first.source),
      canonicalJson(original.actors.first.source),
    );
    expect(
      () => WorldState.initial(
        definition,
        mode: ExperienceMode.story,
        playerName: 'Player',
        randomSeed: 1,
      ),
      throwsFormatException,
    );
    expect(
      WorldState.initial(
        definition,
        mode: ExperienceMode.story,
        playerName: 'Player',
        randomSeed: 1,
        adultOptIn: true,
      ).rating,
      AudienceRating.mature,
    );
  });

  test(
    'draft documents are deeply immutable and reject cyclic or non-JSON edits',
    () {
      final nested = <String, Object?>{
        'tags': <Object?>['original'],
      };
      final draft = ScenarioDraft.create(
        draftId: 'draft:immutable',
        scenarioId: 'custom:immutable',
      ).withSourceField('notes', nested);
      (nested['tags'] as List<Object?>).add('changed after edit');
      final source = jsonObject(draft.document['source']);
      final notes = jsonObject(source['notes']);
      expect(notes['tags'], ['original']);
      expect(
        () => draft.document['title'] = 'Overwrite',
        throwsUnsupportedError,
      );
      expect(
        () => (notes['tags'] as List<Object?>).add('Overwrite'),
        throwsUnsupportedError,
      );
      final cyclic = <Object?>[];
      cyclic.add(cyclic);
      expect(
        () => draft.withSourceField('cycle', cyclic),
        throwsFormatException,
      );
      expect(
        () => draft.withSourceField('object', Object()),
        throwsFormatException,
      );
      expect(
        () => draft.withSourceField('number', double.infinity),
        throwsFormatException,
      );
      Object? atDepthLimit = 'bounded';
      for (var i = 0; i < ScenarioValidator.maxJsonDepth - 2; i++) {
        atDepthLimit = [atDepthLimit];
      }
      final deepest = draft.withSourceField('notes', atDepthLimit);
      expect(
        canonicalJson(ScenarioDraft.fromJson(deepest.toJson()).toJson()),
        canonicalJson(deepest.toJson()),
      );
      expect(
        () => draft.withSourceField('notes', [atDepthLimit]),
        throwsFormatException,
      );
    },
  );

  test(
    'draft envelopes round trip exactly and reject identity or shape changes',
    () {
      final draft = ScenarioDraft.editing(
        draftId: 'draft:wire',
        scenario: _scenario(),
      ).withVersion(7);
      expect(
        canonicalJson(ScenarioDraft.fromJson(draft.toJson()).toJson()),
        canonicalJson(draft.toJson()),
      );
      expect(draft.toJson().containsKey('publishedRevision'), isFalse);
      final invalid = <Map<String, Object?>>[
        {...draft.toJson(), 'schema': 2},
        {...draft.toJson(), 'schema': 1.0},
        {...draft.toJson(), 'extra': true},
        {...draft.toJson(), 'publishedRevision': null},
        {...draft.toJson(), 'baseRevision': -1},
        {...draft.toJson(), 'version': -1},
        {...draft.toJson(), 'version': 0x80000000},
        {...draft.toJson(), 'draftId': ' draft:wire'},
        {...draft.toJson(), 'scenarioId': 'custom:other'},
        {
          ...draft.toJson(),
          'document': {...draft.document, 'revision': 9},
        },
        {
          ...draft.toJson(),
          'document': {...draft.document, 'schema': 1.0},
        },
        {
          ...draft.toJson(),
          'document': {...draft.document, 'title': null},
        },
        {
          ...draft.toJson(),
          'document': {...draft.document, 'unknown': true},
        },
      ];
      for (final wire in invalid) {
        expect(() => ScenarioDraft.fromJson(wire), throwsFormatException);
      }
      expect(
        () => ScenarioDraft(
          draftId: 'limit',
          scenarioId: draft.scenarioId,
          baseRevision: 0x7fffffff,
          version: 0,
          document: draft.document,
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'published drafts keep their edit version and reject all editing helpers',
    () {
      final original = ScenarioDraft.editing(
        draftId: 'draft:published',
        scenario: _scenario(),
      ).withVersion(5);
      final published = original.markPublished(4);
      expect(published.version, 5);
      expect(published.publishedRevision, 4);
      expect(identical(published.markPublished(4), published), isTrue);
      expect(
        canonicalJson(ScenarioDraft.fromJson(published.toJson()).toJson()),
        canonicalJson(published.toJson()),
      );
      final entity = ScenarioEntity(id: 'new', name: 'New', source: {});
      for (final edit in <void Function()>[
        () => published.update(title: 'Changed'),
        () => published.withSourceField('rules', 'Changed'),
        () => published.removeSourceField('rules'),
        () => published.putActor(entity),
        () => published.putLocation(entity),
        () => published.renameActor('npc:guide', 'Changed'),
        () => published.renameLocation('location:hall', 'Changed'),
        () => published.removeActor('npc:guide'),
        () => published.removeLocation('location:hall'),
        () => published.reorderActors(['npc:visitor', 'npc:guide']),
        () => published.reorderLocations(['location:garden', 'location:hall']),
        () => published.withVersion(6),
        () => published.markPublished(5),
      ]) {
        expect(edit, throwsStateError);
      }
      expect(() => original.markPublished(3), throwsFormatException);
      expect(
        () => original.withVersion(0).markPublished(4),
        throwsFormatException,
      );
    },
  );

  group('creator services', () {
    late _Catalog catalog;
    late _DraftStore drafts;
    late ScenarioCreator creator;

    setUp(() {
      catalog = _Catalog();
      drafts = _DraftStore();
      creator = ScenarioCreator(catalog: catalog, drafts: drafts);
    });

    test('create, reopen and save preserve incomplete work and forward edit versions', () async {
      final draft = await creator.create(
        draftId: 'draft:new',
        scenarioId: 'custom:new',
      );
      expect(draft.version, 1);
      expect(drafts.saves.single.draft.version, 0);
      expect(drafts.saves.single.expected, 0);
      expect((await creator.validate(draft.draftId)).isValid, isFalse);
      final ready = await creator.save(
        draft.update(title: 'Ready'),
        expectedVersion: 1,
      );
      expect(ready.version, 2);
      expect((await creator.reopen(draft.draftId)).document['title'], 'Ready');
      expect((await creator.validate(draft.draftId)).isValid, isTrue);
      await expectLater(
        creator.save(draft.update(title: 'Stale'), expectedVersion: 1),
        throwsA(
          isA<DraftVersionConflict>().having(
            (error) => error.actual,
            'actual',
            2,
          ),
        ),
      );
      expect((await creator.reopen(draft.draftId)).document['title'], 'Ready');
      expect(catalog.publications, isEmpty);
    });

    test('edit loads the selected revision and its assets, with null saves preserving attachments', () async {
      final selected = _scenario(artwork: true);
      final newer = _scenario(revision: 4);
      final asset = _asset();
      catalog.seed(selected, assets: [asset]);
      catalog.seed(newer);
      final draft = await creator.edit(
        draftId: 'draft:edit',
        scenarioId: selected.id,
        revision: 3,
      );
      expect(catalog.reads, [(selected.id, 3)]);
      expect(catalog.assetReads, [(selected.id, 3)]);
      expect(draft.baseRevision, 3);
      expect(draft.document['revision'], 4);
      expect(drafts.attachments[draft.draftId]!.single.bytes, asset.bytes);
      final saved = await creator.save(
        draft.update(title: 'Edited'),
        expectedVersion: 1,
      );
      expect(drafts.saves.last.assets, isNull);
      expect((await creator.validate(draft.draftId)).isValid, isTrue);
      await creator.save(saved, expectedVersion: 2, assets: []);
      expect(drafts.saves.last.assets, isEmpty);
      expect((await creator.validate(draft.draftId)).isValid, isFalse);
    });

    test('copying a built-in retains source and references while edit rejects it before any save', () async {
      final original = LegacyScenarioCatalog().load().first;
      catalog.seed(original);
      final copied = await creator.copy(
        draftId: 'draft:copy',
        scenarioId: original.id,
        newScenarioId: 'custom:copied',
        revision: 1,
      );
      expect(copied.version, 1);
      expect(copied.baseRevision, 0);
      expect(copied.document['id'], 'custom:copied');
      expect(
        canonicalJson(copied.document['source']),
        canonicalJson(original.source),
      );
      expect(
        canonicalJson(copied.document['actors']),
        canonicalJson(original.toJson()['actors']),
      );
      final saveCount = drafts.saves.length;
      await expectLater(
        creator.edit(draftId: 'draft:blocked', scenarioId: original.id),
        throwsFormatException,
      );
      expect(drafts.saves, hasLength(saveCount));
    });

    test('draft validation requires the exact referenced assets without exposing author data in errors', () {
      final draft = ScenarioDraft.editing(
        draftId: 'draft:art',
        scenario: _scenario(artwork: true),
      );
      final asset = _asset();
      expect(creator.validateDraft(draft, assets: [asset]).isValid, isTrue);
      for (final attachments in <List<ScenarioAsset>>[
        [],
        [asset, asset],
        [asset, _asset(id: 'unused')],
        [_asset(id: 'unrelated')],
      ]) {
        final report = creator.validateDraft(draft, assets: attachments);
        expect(report.isValid, isFalse);
        expect(report.issues.last.code, 'attachments');
        expect(report.issues.last.path, r'$.assets');
        expect(
          report.issues.last.message,
          isNot(contains('A private authored detail.')),
        );
      }
    });

    test('publish delegates the exact saved edit token and propagates a stale publication conflict', () async {
      final ready = await creator.create(
        draftId: 'draft:publish',
        scenarioId: 'custom:publish',
        title: 'Ready',
      );
      final result = await creator.publish(
        ready.draftId,
        expectedVersion: ready.version,
      );
      expect(result.definition.id, ready.scenarioId);
      expect(drafts.publications.single, (ready.draftId, ready.version));
      expect(catalog.publications, isEmpty);
      drafts.publishFailure = const ScenarioRevisionConflict(3, 4);
      await expectLater(
        creator.publish(ready.draftId, expectedVersion: 9),
        throwsA(isA<ScenarioRevisionConflict>()),
      );
      expect(drafts.publications.last, (ready.draftId, 9));
      expect(drafts.saves, hasLength(1));
    });
  });

  group('scenario transfer', () {
    late _Catalog catalog;
    late ScenarioTransferService transfer;

    setUp(() {
      catalog = _Catalog();
      transfer = ScenarioTransferService(catalog: catalog);
    });

    test('preview decodes the package without catalog reads or mutations', () {
      final package = ScenarioPackage(
        scenario: _scenario(artwork: true),
        assets: [_asset()],
      );
      final encoded = const ScenarioPackageCodec().encode(package);
      for (final preview in [
        transfer.preview(encoded),
        transfer.previewBytes(utf8.encode(encoded)),
      ]) {
        expect(
          canonicalJson(preview.scenario.toJson()),
          canonicalJson(package.scenario.toJson()),
        );
        expect(preview.assets.single.bytes, package.assets.single.bytes);
      }
      expect(catalog.reads, isEmpty);
      expect(catalog.assetReads, isEmpty);
      expect(catalog.publications, isEmpty);
      expect(() => transfer.preview('{"invalid":true}'), throwsFormatException);
      expect(catalog.publications, isEmpty);
    });

    test('export includes the explicitly selected historical revision and its attachment bytes', () async {
      final older = _scenario(revision: 2, artwork: true);
      final newer = _scenario(revision: 3);
      final asset = _asset();
      catalog.seed(older, assets: [asset]);
      catalog.seed(newer);
      final exported = transfer.preview(
        await transfer.export(older.id, revision: 2),
      );
      expect(catalog.reads.single, (older.id, 2));
      expect(catalog.assetReads.single, (older.id, 2));
      expect(
        canonicalJson(exported.scenario.toJson()),
        canonicalJson(older.toJson()),
      );
      expect(exported.assets.single.bytes, asset.bytes);
      expect(catalog.publications, isEmpty);
      await expectLater(
        transfer.export(older.id, revision: 0),
        throwsFormatException,
      );
      expect(catalog.reads, hasLength(1));
    });

    test('import forwards unchanged identity, imported provenance and the caller revision token', () async {
      final package = ScenarioPackage(
        scenario: _scenario(artwork: true),
        assets: [_asset()],
      );
      final result = await transfer.importPackage(
        package,
        expectedLatestRevision: 2,
      );
      final call = catalog.publications.single;
      expect(call.expected, 2);
      expect(call.origin, ScenarioOrigin.imported);
      expect(
        canonicalJson(call.definition.toJson()),
        canonicalJson(package.scenario.toJson()),
      );
      expect(call.assets.single.bytes, package.assets.single.bytes);
      expect(result.definition, same(package.scenario));
      catalog.publishFailure = const ScenarioRevisionConflict(2, 3);
      await expectLater(
        transfer.importPackage(package, expectedLatestRevision: 2),
        throwsA(isA<ScenarioRevisionConflict>()),
      );
      expect(catalog.publications, hasLength(2));
      expect(catalog.publications.last.expected, 2);
    });

    test('explicit import-copy changes only scenario identity and revision, never age or rating', () async {
      final original = _scenario(
        revision: 8,
        rating: AudienceRating.mature,
        artwork: true,
      );
      final package = ScenarioPackage(scenario: original, assets: [_asset()]);
      final before = const ScenarioPackageCodec().encode(package);
      final result = await transfer.importPackage(
        package,
        expectedLatestRevision: 0,
        copyToScenarioId: 'custom:new-identity',
      );
      expect(
        canonicalJson(result.definition.toJson()),
        canonicalJson({
          ...original.toJson(),
          'id': 'custom:new-identity',
          'revision': 1,
        }),
      );
      expect(catalog.publications.single.expected, 0);
      expect(
        catalog.publications.single.assets.single.bytes,
        package.assets.single.bytes,
      );
      expect(result.definition.rating, AudienceRating.mature);
      expect(scenarioCharacters(result.definition).first.ageYears, 17);
      expect(const ScenarioPackageCodec().encode(package), before);
      for (final id in [original.id, 'legacy:overwrite']) {
        expect(
          () => transfer.importPackage(
            package,
            expectedLatestRevision: 0,
            copyToScenarioId: id,
          ),
          throwsFormatException,
        );
      }
      expect(
        () => transfer.importPackage(
          package,
          expectedLatestRevision: 4,
          copyToScenarioId: 'custom:existing',
        ),
        throwsFormatException,
      );
      expect(catalog.publications, hasLength(1));
    });
  });
}
