import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyloom/v2/application/adventure_backup_store.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/scenario_catalog.dart';
import 'package:storyloom/v2/application/timeline_repository.dart';
import 'package:storyloom/v2/application/turn_journal.dart';
import 'package:storyloom/v2/application/turn_orchestrator.dart';
import 'package:storyloom/v2/domain/adventure_backup.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_assets.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/scenario_package.dart';
import 'package:storyloom/v2/domain/world_event.dart';
import 'package:storyloom/v2/domain/world_records.dart';
import 'package:storyloom/v2/domain/world_state.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_catalog.dart';
import 'package:storyloom/v2/infrastructure/sqlite_timeline_repository.dart';

const _codec = AdventureBackupCodec();

ScenarioDefinition _scenario({String id = 'backup:archive', int revision = 1,
    String title = 'The archive', bool artwork = false, bool mechanics = false}) => ScenarioDefinition(
  id: id, revision: revision, title: title, rating: AudienceRating.general,
  rpgEnabled: mechanics,
  actors: [ScenarioEntity(id: 'guide', name: 'Ari', source: {
    'character': {
      'ageYears': 27,
      'initialLocationId': 'hall',
      'public': {'description': 'The archive guide.'},
      'knowledge': ['The bell marks a delivery.'],
      'secrets': ['PRIVATE_AUTHORED_SECRET'],
    },
  })],
  locations: [
    ScenarioEntity(id: 'hall', name: 'Hall', source: {}),
    ScenarioEntity(id: 'garden', name: 'Garden', source: {}),
  ],
  source: {
    'description': 'A quiet archive.', 'premise': 'Find the missing volume.',
    'opening_scene': 'The guide waits in the hall.', 'rules': 'Respect the player.',
    if (artwork) 'cover_art': 'scenario-asset:cover',
    if (mechanics) ...{
      'experience': {'entryLocationId': 'hall', 'focusActorId': 'guide'},
      'worldSimulation': {'timedEvents': [
        {'id': 'bell', 'dueMinute': 5, 'facts': {'bell': 'rang'},
          'publicNotice': 'The delivery bell rings.', 'witnessLocationId': 'hall'},
        {'id': 'future', 'dueMinute': 100, 'facts': {'future': 'PRIVATE_FUTURE_FACT'}},
      ]},
      'narrativeArcs': [{
        'id': 'delivery', 'kind': 'mystery', 'publicTitle': 'The late delivery',
        'activateWhen': [{'kind': 'factEquals', 'key': 'bell', 'value': 'rang'}],
        'steps': [{'id': 'volume', 'completeWhen': [{'kind': 'factEquals', 'key': 'volume', 'value': 'returned'}]}],
      }],
      'rpg': {
        'resources': [{'id': 'energy', 'label': 'Energy', 'initial': 5, 'max': 5}],
        'skills': [{'id': 'care', 'label': 'Care', 'modifier': 1}],
        'items': [{'id': 'tonic', 'label': 'Tonic', 'initial': 1, 'maxQuantity': 2, 'effects': {'energy': 2}}],
        'checks': [{
          'id': 'search', 'label': 'Search the catalogue', 'skill': 'care', 'dc': 10,
          'minutes': 5, 'costs': {'energy': 1},
          'success': {'facts': {'search': 'found'}, 'xp': 2},
          'failure': {'facts': {'search': 'missed'}, 'xp': 1},
        }],
        'xpThresholds': [2, 5],
      },
    },
  },
);

ScenarioAsset _art({bool alternate = false}) => ScenarioAsset(id: 'cover', mimeType: 'image/png',
  bytes: base64Decode(alternate
    ? 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII='
    : 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO7peWQAAAAASUVORK5CYII='));

AdventureBackup _empty({ScenarioDefinition? scenario}) {
  final definition = scenario ?? _scenario();
  final state = WorldState.initial(definition, mode: ExperienceMode.story,
    playerName: 'Player', randomSeed: 17, adultOptIn: definition.rating == AudienceRating.mature);
  return AdventureBackup(scenario: ScenarioPackage(scenario: definition),
    adventureId: 'root', selectedTimelineId: 'root', timelines: [
      AdventureBackupTimeline(id: 'root', parentId: null, forkRevision: 0,
        headRevision: 0, base: state, head: state, turns: const []),
    ]);
}

Map<String, dynamic> _raw(AdventureBackup backup) => jsonDecode(_codec.encode(backup)) as Map<String, dynamic>;

Map<String, dynamic> _branch(Map<String, dynamic> raw, [String id = 'root']) =>
  (raw['timelines'] as List).cast<Map<String, dynamic>>().singleWhere((value) => value['id'] == id);

Matcher _conflict(AdventureBackupConflictKind kind) => isA<AdventureBackupConflict>()
  .having((error) => error.kind, 'kind', kind);

final class _Gateway implements AiGateway {
  int calls = 0;
  @override
  Stream<AiStreamEvent> generate(AiRequest request, AiCancellation cancellation) async* {
    calls++;
    yield const AiCompleted(text: 'The guide waits for your next decision.',
      usage: AiUsage(totalTokens: 10), attempts: 1, estimatedInputTokens: 30);
  }
  @override
  Future<List<AiModel>> discover(AiProfile profile, AiCancellation cancellation) async => [];
}

void main() {
  test('all sixteen frozen stories survive exact portable genesis round trips', () {
    for (final scenario in LegacyScenarioCatalog().load()) {
      final original = _empty(scenario: scenario);
      final text = _codec.encode(original);
      final decoded = _codec.decodeBytes(utf8.encode(text));
      expect(_codec.encode(decoded), text);
      expect(canonicalJson(decoded.scenario.scenario.toJson()), canonicalJson(scenario.toJson()));
      expect(decoded.timelines.single.head.adultOptIn, scenario.rating == AudienceRating.mature);
    }
  });

  test('strict codec rejects duplicate keys, EOF, unknown fields, UTF-8 and unsupported versions', () {
    final backup = _empty();
    final text = _codec.encode(backup);
    final cases = [
      text.substring(0, text.length - 1), '$text null',
      text.replaceFirst('"version":1', '"version":1,"\\u0076ersion":1'),
      jsonEncode({..._raw(backup), 'version': 2}),
      jsonEncode({..._raw(backup), 'providerSettings': {'credential': 'DO_NOT_ECHO'}}),
      const ScenarioPackageCodec().encode(backup.scenario),
      '"\ud800"',
    ];
    for (final value in cases) {
      expect(() => _codec.decode(value), throwsFormatException);
    }
    expect(() => _codec.decodeBytes([0xff, 0xfe]), throwsFormatException);
    expect(() => _codec.decodeBytes([-1]), throwsFormatException);
    expect(() => _codec.decodeBytes(Uint8List(AdventureBackupCodec.maxBytes + 1)), throwsFormatException);
    try {
      _codec.decode(cases[4]);
      fail('Expected safe import diagnostic');
    } on FormatException catch (error) {
      expect(error.toString(), isNot(contains('DO_NOT_ECHO')));
      expect(error.source, isNull);
    }
  });

  test('genesis, branch graph and structural limits are independently checked', () {
    final backup = _empty();
    final changedGenesis = _raw(backup);
    for (final key in ['base', 'head']) {
      (_branch(changedGenesis)[key] as Map)['facts'] = {'forged': 'already happened'};
    }
    final wrongHead = _raw(backup);
    (_branch(wrongHead)['head'] as Map)['minute'] = 1;
    final unknownWorld = _raw(backup);
    (_branch(unknownWorld)['base'] as Map)['provider'] = 'forbidden';
    final orphan = _raw(backup);
    (orphan['timelines'] as List).add({..._branch(orphan), 'id': 'lost', 'parentId': 'missing'});
    final cycle = _raw(backup);
    (cycle['timelines'] as List).insertAll(0, [
      {..._branch(cycle), 'id': 'a', 'parentId': 'b'},
      {..._branch(cycle), 'id': 'b', 'parentId': 'a'},
    ]);
    final duplicate = _raw(backup);
    (duplicate['timelines'] as List).add({..._branch(duplicate)});
    final oversized = _raw(backup);
    oversized['timelines'] = List.filled(AdventureBackupLimits.maxTimelines + 1, _branch(oversized));
    final tooManyRecords = _raw(backup);
    (_branch(tooManyRecords)['head'] as Map)['facts'] = {
      for (var i = 0; i <= AdventureBackupLimits.maxWorldRecords; i++) 'fact-$i': 'value',
    };
    Object? nested = 'leaf';
    for (var i = 0; i <= AdventureBackupLimits.maxDepth; i++) {
      nested = [nested];
    }
    final deep = {..._raw(backup), 'unknown': nested};
    for (final raw in [changedGenesis, wrongHead, unknownWorld, orphan, cycle,
        duplicate, oversized, tooManyRecords, deep]) {
      expect(() => _codec.decode(jsonEncode(raw)), throwsFormatException);
    }
  });

  test('knowledge cycles and excessive depth fail before snapshot construction', () {
    final raw = _raw(_empty());
    final knowledge = <String, Object?>{
      for (var i = 0; i <= AdventureBackupLimits.maxKnowledgeDepth; i++)
        'belief-$i': {
          'id': 'belief-$i', 'holderId': 'player', 'claim': 'A claim',
          'source': 'old-evidence', 'confidence': 0,
          if (i != AdventureBackupLimits.maxKnowledgeDepth) ...{
            'origin': 'reported', 'sourceKnowledgeId': 'belief-${i + 1}', 'speakerId': 'guide',
          },
        },
    };
    (_branch(raw)['head'] as Map)['knowledge'] = knowledge;
    expect(() => _codec.decode(jsonEncode(raw)), throwsFormatException);
    knowledge['belief-${AdventureBackupLimits.maxKnowledgeDepth}'] = {
      'id': 'last', 'sourceKnowledgeId': 'belief-0',
    };
    expect(() => _codec.decode(jsonEncode(raw)), throwsFormatException);
  });

  test('the 32 MiB document budget also governs historically overwritten large values', () {
    final initial = _empty();
    final base = initial.timelines.single.base;
    // This is a legal old accepted fact, later replaced in the same batch.
    // It occupies the ledger once, so the full file fits the adventure cap.
    final historical = 'x' * (ScenarioPackageCodec.maxBytes + 1);
    final events = [WorldEvent.setFact('old-note', historical), WorldEvent.setFact('old-note', 'corrected')];
    final backup = AdventureBackup(scenario: initial.scenario, adventureId: 'root', selectedTimelineId: 'root',
      timelines: [AdventureBackupTimeline(id: 'root', parentId: null, forkRevision: 0, headRevision: 1,
        base: base, head: reduceWorld(base, events), turns: [AdventureBackupTurn(timelineId: 'root',
          requestId: 'old-note', expectedRevision: 0, action: 'Correct a fact', narration: 'A saved correction.', events: events)])]);
    final encoded = _codec.encode(backup);
    expect(utf8.encode(encoded).length, lessThan(AdventureBackupCodec.maxBytes));
    final decoded = _codec.decode(encoded);
    expect(decoded.timelines.single.turns.single.events.first.data['text'], historical);
    expect(decoded.timelines.single.head.facts['old-note'], 'corrected');
    expect(_codec.encode(decoded), encoded);
  });

  group('SQLite portable adventure backup', () {
    sqfliteFfiInit();
    final factory = databaseFactoryFfi;
    late Directory temp;
    late String sourcePath, destinationPath;
    late SqliteTimelineRepository source, destination;
    late _Gateway gateway;
    final profile = AiProfile(id: 'PRIVATE_PROFILE_SENTINEL', provider: AiProvider.openRouter,
      model: 'PRIVATE_MODEL_SENTINEL', supportsJson: true);

    Future<TimelineHead> create(SqliteTimelineRepository repo, ScenarioDefinition scenario,
        {String id = 'root'}) => repo.create(timelineId: id, scenario: scenario,
          mode: ExperienceMode.livingWorld, playerName: 'Ada', randomSeed: 19);

    Future<void> publish(SqliteTimelineRepository repo, ScenarioDefinition scenario,
        {bool alternateArt = false, int expected = 0}) => repo.scenarios.publishScenario(
          definition: scenario, expectedLatestRevision: expected,
          origin: ScenarioOrigin.imported,
          assets: ScenarioArtwork.referencedAssetIds(scenario).isEmpty ? [] : [_art(alternate: alternateArt)]);

    Future<CommitReceipt> rawTurn(SqliteTimelineRepository repo, String id, String request,
        List<WorldEvent> events) async {
      final head = await repo.head(id);
      return repo.commit(TurnCommit(timelineId: id, requestId: request,
        expectedRevision: head.revision, action: 'A historical action',
        narration: 'A saved scene.', events: events));
    }

    Future<TurnOutcome> act(SqliteTimelineRepository repo, String id, String request, PlayerAction action) async {
      final head = await repo.head(id);
      return TurnOrchestrator(timelines: repo, journal: repo, gateway: gateway).submit(
        TurnIntent(requestId: request, sourceId: id, expectedHead: head.revision,
          action: action, profile: profile));
    }

    Future<String> snapshot(String path) async {
      final db = await factory.openDatabase(path);
      final value = <String, Object?>{};
      for (final table in ['scenario_revisions', 'scenario_catalog', 'scenario_assets',
          'scenario_revision_assets', 'timelines', 'turns', 'turn_requests']) {
        value[table] = await db.query(table, orderBy: 'rowid');
      }
      return canonicalJson(value);
    }

    setUp(() async {
      temp = await Directory.systemTemp.createTemp('storyloom-backup-');
      sourcePath = p.join(temp.path, 'source.db');
      destinationPath = p.join(temp.path, 'destination.db');
      source = await SqliteTimelineRepository.open(factory: factory, path: sourcePath);
      destination = await SqliteTimelineRepository.open(factory: factory, path: destinationPath);
      gateway = _Gateway();
    });

    tearDown(() async {
      await source.close();
      await destination.close();
      await temp.delete(recursive: true);
    });

    test('exact nested forks, RPG, queue, private evidence, corrected memories and assets survive restore', () async {
      final scenario = _scenario(artwork: true, mechanics: true);
      await publish(source, scenario);
      await create(source, scenario);
      await act(source, 'root', 'opening', PlayerAction.opening());
      await act(source, 'root', 'check', PlayerAction.check('search'));
      await act(source, 'root', 'promise', PlayerAction.say('I promise to return the volume.'));
      await source.fork(parentId: 'root', revision: 1, newTimelineId: 'west');
      await act(source, 'west', 'west-wait', PlayerAction.wait(10));
      await source.fork(parentId: 'west', revision: 0, newTimelineId: 'fresh');
      await rawTurn(source, 'root', 'note', [WorldEvent.recordMemory(MemoryRecord(
        id: 'original-note', kind: MemoryKind.semantic, ownerId: 'player', text: 'The west room.',
        importance: 90, evidenceId: 'manual-note', revision: 4, origin: MemoryOrigin.curated,
        pinned: true, subjectKey: 'room', claimValue: 'west'))]);
      await rawTurn(source, 'root', 'correct-note', [
        WorldEvent.recordMemory(MemoryRecord(id: 'corrected-note', kind: MemoryKind.semantic,
          ownerId: 'player', text: 'The east room.', importance: 90, evidenceId: 'manual-correction',
          revision: 5, origin: MemoryOrigin.curated, pinned: true, subjectKey: 'room',
          claimValue: 'east', supersedesId: 'original-note')),
      ]);
      // Consolidation is produced through the normal accepted-turn pipeline,
      // not injected through the narrower player-curation command boundary.
      for (var revision = 6; revision <= 12; revision++) {
        await act(source, 'root', 'recall-$revision', PlayerAction.wait(1));
      }
      final summary = (await source.head('root')).state.memories['summary:recall-12']!;
      expect(summary.origin, MemoryOrigin.extractiveSummary);
      expect(summary.sourceMemoryIds, isNotEmpty);
      await source.stage(TurnIntent(requestId: 'pending-private', sourceId: 'root', expectedHead: 12,
        action: PlayerAction.say('UNCOMMITTED_ACTION_SENTINEL'), profile: profile));
      final before = await snapshot(sourcePath);
      final aiCalls = gateway.calls;
      final backup = await source.backups.exportAdventure('west');
      final encoded = _codec.encode(backup);
      expect(backup.timelines, hasLength(3));
      expect(backup.turnCount, 13);
      expect(encoded, contains('PRIVATE_AUTHORED_SECRET'));
      expect(encoded, contains('PRIVATE_FUTURE_FACT'));
      expect(encoded, isNot(contains('PRIVATE_MODEL_SENTINEL')));
      expect(encoded, isNot(contains('PRIVATE_PROFILE_SENTINEL')));
      expect(encoded, isNot(contains('UNCOMMITTED_ACTION_SENTINEL')));
      expect(encoded, isNot(contains('pending-private')));
      final receipt = await destination.backups.restore(_codec.decodeBytes(utf8.encode(encoded)), newAdventureId: 'restored');
      expect(receipt.timelineCount, 3);
      expect(receipt.turnCount, 13);
      expect(receipt.selectedTimelineId, receipt.timelineIds['west']);
      expect(gateway.calls, aiCalls);
      expect(await destination.pending(), isEmpty);
      expect(await destination.recentRequests(receipt.adventureId), isEmpty);
      expect(await destination.lookup('opening'), isNull);
      expect(await snapshot(sourcePath), before);
      for (final branch in backup.timelines) {
        final restoredId = receipt.timelineIds[branch.id]!;
        final head = await destination.head(restoredId);
        expect(head.parentId, receipt.timelineIds[branch.parentId]);
        expect(head.adventureId, 'restored');
        for (var revision = 0; revision <= branch.headRevision; revision++) {
          expect(canonicalJson((await destination.loadAt(restoredId, revision)).toJson()),
            canonicalJson((await source.loadAt(branch.id, revision)).toJson()));
        }
      }
      expect((await destination.head('restored')).state.memories['original-note']!.status, MemoryStatus.superseded);
      expect((await destination.head('restored')).state.memories['corrected-note']!.pinned, isTrue);
      expect(canonicalJson((await destination.head('restored')).state.memories[summary.id]!.toJson()),
        canonicalJson(summary.toJson()));
      expect((await destination.head('restored')).state.rpg!.lastOutcome!.evidenceId, 'turn:check');
      expect((await destination.head(receipt.timelineIds['west']!)).state.scheduled, isNotEmpty);
      expect((await destination.scenarios.assetsForScenario(scenario.id, 1)).single.bytes, _art().bytes);

      // Only namespace-bearing envelopes differ. Undoing that explicit map
      // makes a second export byte-identical to the original canonical file.
      final exported = _raw(await destination.backups.exportAdventure(receipt.selectedTimelineId));
      final reverse = {for (final entry in receipt.timelineIds.entries) entry.value: entry.key};
      exported['adventureId'] = reverse[exported['adventureId']];
      exported['selectedTimelineId'] = reverse[exported['selectedTimelineId']];
      for (final raw in (exported['timelines'] as List).cast<Map<String, dynamic>>()) {
        raw['id'] = reverse[raw['id']];
        raw['parentId'] = reverse[raw['parentId']];
        for (final turn in (raw['turns'] as List).cast<Map<String, dynamic>>()) {
          turn['timelineId'] = reverse[turn['timelineId']];
        }
      }
      (exported['timelines'] as List).sort((a, b) => (a['id'] as String).compareTo(b['id'] as String));
      expect(canonicalJson(exported), encoded);
      await destination.close();
      destination = await SqliteTimelineRepository.open(factory: factory, path: destinationPath);
      await act(destination, receipt.timelineIds['fresh']!, 'restored-only', PlayerAction.opening());
      expect((await destination.head(receipt.timelineIds['fresh']!)).revision, 1);
      expect((await source.head('fresh')).revision, 0);
      expect(gateway.calls, aiCalls + 1);
    });

    test('stored historical timing is replayed without invoking today’s planner', () async {
      final definition = _scenario();
      final base = WorldState.initial(definition, mode: ExperienceMode.story, playerName: 'Player', randomSeed: 7);
      final event = WorldEvent.advanceTime(2);
      final backup = AdventureBackup(scenario: ScenarioPackage(scenario: definition),
        adventureId: 'old', selectedTimelineId: 'old', timelines: [
          AdventureBackupTimeline(id: 'old', parentId: null, forkRevision: 0, headRevision: 1,
            base: base, head: reduceWorld(base, [event]), turns: [
              AdventureBackupTurn(timelineId: 'old', requestId: 'old-request', expectedRevision: 0,
                action: 'Look around', playerAction: PlayerAction.act('Look around'),
                narration: 'A scene accepted by an earlier planner.', events: [event]),
            ]),
        ]);
      await destination.backups.restore(backup, newAdventureId: 'historical');
      expect((await destination.loadAt('historical', 1)).minute, 2);
      expect((await destination.history('historical')).single.requestId, 'old-request');
      expect(gateway.calls, 0);
    });

    test('gaps, reordered turns, wrong evidence and projection mismatches are rejected atomically', () async {
      final scenario = _scenario(mechanics: true);
      await create(source, scenario);
      await act(source, 'root', 'open', PlayerAction.opening());
      await act(source, 'root', 'search', PlayerAction.check('search'));
      final backup = await source.backups.exportAdventure('root');
      final before = await snapshot(destinationPath);
      final gap = _raw(backup);
      (_branch(gap)['turns'] as List).removeLast();
      final reorder = _raw(backup);
      _branch(reorder)['turns'] = (_branch(reorder)['turns'] as List).reversed.toList();
      final duplicate = _raw(backup);
      (_branch(duplicate)['turns'] as List)[1]['requestId'] = 'open';
      final wrongSnapshot = _raw(backup);
      (_branch(wrongSnapshot)['head'] as Map)['randomState'] = 12345;
      final extraTurnData = _raw(backup);
      (_branch(extraTurnData)['turns'] as List)[0]['profile'] = {'model': 'PRIVATE_MODEL'};
      final wrongEvidence = _raw(backup);
      final outcomeTurn = (_branch(wrongEvidence)['turns'] as List)[1] as Map;
      final rpgEvent = (outcomeTurn['events'] as List).cast<Map>().firstWhere((event) => event['kind'] == 'setRpg');
      ((rpgEvent['data'] as Map)['lastOutcome'] as Map)['evidenceId'] = 'turn:someone-else';
      (((_branch(wrongEvidence)['head'] as Map)['rpg'] as Map)['lastOutcome'] as Map)['evidenceId'] = 'turn:someone-else';
      final unknownResource = _raw(backup);
      final unknownArc = _raw(backup);
      final unknownTask = _raw(backup);
      Map payload(Map<String, dynamic> value, String kind) =>
        (((_branch(value)['turns'] as List)[1]['events'] as List).cast<Map>()
          .firstWhere((event) => event['kind'] == kind)['data'] as Map);
      for (final rpg in [payload(unknownResource, 'setRpg'), (_branch(unknownResource)['head'] as Map)['rpg'] as Map]) {
        rpg['resources'] = {'unauthored': 4};
        (rpg['lastOutcome'] as Map)['resourceDeltas'] = {'unauthored': -1};
      }
      for (final narrative in [payload(unknownArc, 'setNarrative'), (_branch(unknownArc)['head'] as Map)['narrative'] as Map]) {
        narrative['arcs'] = {'unauthored': (narrative['arcs'] as Map)['delivery']};
      }
      for (final simulation in [payload(unknownTask, 'setSimulation'), (_branch(unknownTask)['head'] as Map)['simulation'] as Map]) {
        simulation['taskMinutes'] = {'unauthored': 5};
      }
      for (final value in [gap, reorder, duplicate, wrongSnapshot, extraTurnData,
          wrongEvidence, unknownResource, unknownArc, unknownTask]) {
        await expectLater(Future(() => _codec.decode(jsonEncode(value)))
          .then((decoded) => destination.backups.restore(decoded, newAdventureId: 'invalid')), throwsFormatException);
        expect(await snapshot(destinationPath), before);
      }
      expect(gateway.calls, 2);
    });

    test('namespace and pending branch reservations reject without changing originals', () async {
      final scenario = _scenario();
      await create(source, scenario);
      await source.fork(parentId: 'root', revision: 0, newTimelineId: 'branch');
      final backup = await source.backups.exportAdventure('root');
      await create(destination, scenario, id: 'copy-branch-001');
      var before = await snapshot(destinationPath);
      await expectLater(destination.backups.restore(backup, newAdventureId: 'copy'),
        throwsA(_conflict(AdventureBackupConflictKind.namespace)));
      expect(await snapshot(destinationPath), before);
      await rawTurn(destination, 'copy-branch-001', 'existing-turn', [WorldEvent.advanceTime(1)]);
      await destination.stage(TurnIntent(requestId: 'reserved', sourceId: 'copy-branch-001', expectedHead: 1,
        branchId: 'reserved-root', branchRevision: 0, action: PlayerAction.say('Hello'), profile: profile));
      before = await snapshot(destinationPath);
      await expectLater(destination.backups.restore(backup, newAdventureId: 'reserved-root'),
        throwsA(_conflict(AdventureBackupConflictKind.namespace)));
      expect(await snapshot(destinationPath), before);
      expect((await destination.pending()).single.intent.targetId, 'reserved-root');
    });

    test('scenario collision rejects while another adventure remains byte-identical', () async {
      await create(source, _scenario());
      final backup = await source.backups.exportAdventure('root');
      await create(destination, _scenario(title: 'A different immutable story'), id: 'existing');
      final before = await snapshot(destinationPath);
      await expectLater(destination.backups.restore(backup, newAdventureId: 'copy'),
        throwsA(_conflict(AdventureBackupConflictKind.scenario)));
      expect(await snapshot(destinationPath), before);
    });

    test('cross-revision artwork collision rolls back missing scenario and timeline insertion', () async {
      final original = _scenario(artwork: true);
      await publish(source, original);
      await create(source, original);
      final backup = await source.backups.exportAdventure('root');
      await publish(destination, _scenario(revision: 2, artwork: true), alternateArt: true);
      final before = await snapshot(destinationPath);
      await expectLater(destination.backups.restore(backup, newAdventureId: 'copy'),
        throwsA(_conflict(AdventureBackupConflictKind.asset)));
      expect(await snapshot(destinationPath), before);
      expect(await destination.scenarios.listScenarioRevisions(original.id), [2]);
    });

    test('a missing older immutable revision restores without rolling the catalog backward', () async {
      final original = _scenario(artwork: true);
      await publish(source, original);
      await create(source, original);
      final backup = await source.backups.exportAdventure('root');
      await publish(destination, _scenario(revision: 2, artwork: true));
      await destination.backups.restore(backup, newAdventureId: 'copy');
      expect(await destination.scenarios.listScenarioRevisions(original.id), [1, 2]);
      expect((await destination.scenarios.getScenario(original.id)).revision, 2);
      expect((await destination.scenarioFor('copy')).revision, 1);
      expect((await destination.scenarios.assetsForScenario(original.id, 1)).single.bytes, _art().bytes);
    });

    test('SQLite insertion failure rolls back catalog, assets, branches and turns together', () async {
      final scenario = _scenario(artwork: true);
      await publish(source, scenario);
      await create(source, scenario);
      await rawTurn(source, 'root', 'accepted', [WorldEvent.advanceTime(1)]);
      await source.fork(parentId: 'root', revision: 1, newTimelineId: 'branch');
      final backup = await source.backups.exportAdventure('branch');
      final db = await factory.openDatabase(destinationPath);
      await db.execute('''
CREATE TRIGGER fail_backup_restore BEFORE INSERT ON turns
BEGIN SELECT RAISE(ABORT, 'test restore failure'); END
''');
      final before = await snapshot(destinationPath);
      await expectLater(destination.backups.restore(backup, newAdventureId: 'copy'), throwsA(isA<DatabaseException>()));
      expect(await snapshot(destinationPath), before);
      await db.execute('DROP TRIGGER fail_backup_restore');
      final receipt = await destination.backups.restore(backup, newAdventureId: 'copy');
      expect(receipt.timelineCount, 2);
      expect((await destination.loadAt('copy', 1)).minute, 1);
      final saved = await snapshot(destinationPath);
      await expectLater(destination.backups.restore(backup, newAdventureId: 'copy'),
        throwsA(_conflict(AdventureBackupConflictKind.namespace)));
      expect(await snapshot(destinationPath), saved);
    });

    test('same-database restore leaves old rows exact and produces an independent namespace', () async {
      await create(source, _scenario());
      await rawTurn(source, 'root', 'first', [WorldEvent.setFact('path', 'north')]);
      final backup = await source.backups.exportAdventure('root');
      final original = _codec.encode(backup);
      await source.backups.restore(backup, newAdventureId: 'copy');
      await rawTurn(source, 'copy', 'copy-future', [WorldEvent.setFact('path', 'west')]);
      expect(_codec.encode(await source.backups.exportAdventure('root')), original);
      expect((await source.head('root')).state.facts['path'], 'north');
      expect((await source.head('copy')).state.facts['path'], 'west');
    });

    test('concurrent committed writes and exports always yield a consistent accepted snapshot', () async {
      await create(source, _scenario());
      final snapshots = <Future<AdventureBackup>>[];
      Future<void> write() async {
        for (var i = 0; i < 24; i++) {
          await rawTurn(source, 'root', 'turn-$i', [WorldEvent.advanceTime(1), WorldEvent.setFact('count', '${i + 1}')]);
          if (i % 4 == 0) {
            snapshots.add(source.backups.exportAdventure('root'));
          }
        }
      }
      final writing = write();
      snapshots.add(source.backups.exportAdventure('root'));
      await writing;
      snapshots.add(source.backups.exportAdventure('root'));
      final backups = await Future.wait(snapshots);
      for (final backup in backups) {
        final branch = backup.timelines.single;
        expect(branch.turns.length, branch.headRevision);
        expect(branch.head.minute, branch.headRevision);
        if (branch.headRevision > 0) {
          expect(branch.head.facts['count'], '${branch.headRevision}');
        }
        expect(_codec.encode(_codec.decode(_codec.encode(backup))), _codec.encode(backup));
      }
      expect(backups.last.timelines.single.headRevision, 24);
      expect(gateway.calls, 0);
    });
  });
}
