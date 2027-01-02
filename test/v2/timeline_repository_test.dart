import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyyou/v2/application/timeline_repository.dart';
import 'package:storyyou/v2/application/transcript_recall.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/world_event.dart';
import 'package:storyyou/v2/domain/world_records.dart';
import 'package:storyyou/v2/infrastructure/legacy_scenario_catalog.dart';
import 'package:storyyou/v2/infrastructure/sqlite_timeline_repository.dart';

void main() {
  sqfliteFfiInit();
  final factory = databaseFactoryFfi;
  final scenario = LegacyScenarioCatalog().load()
      .firstWhere((s) => s.rating == AudienceRating.general);
  final actor = scenario.actors.first.id;
  late Directory temp;
  late String path;
  late SqliteTimelineRepository repo;

  Future<TimelineHead> createRoot([String id = 'root']) => repo.create(
    timelineId: id, scenario: scenario, mode: ExperienceMode.livingWorld,
    playerName: 'Test', randomSeed: 11,
  );

  TurnCommit turn(String id, String request, int revision,
      List<WorldEvent> events, {String narration = 'The scene changes.'}) =>
      TurnCommit(
        timelineId: id, requestId: request, expectedRevision: revision,
        action: 'Wait', narration: narration, events: events,
      );

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('storyloom-v2-test-');
    path = p.join(temp.path, SqliteTimelineRepository.databaseName);
    repo = await SqliteTimelineRepository.open(factory: factory, path: path);
  });

  tearDown(() async {
    await repo.close();
    await temp.delete(recursive: true);
  });

  test('persists accepted narrative and state, with idempotent exact retries', () async {
    await createRoot();
    final first = turn('root', 'r1', 0, [WorldEvent.advanceTime(3)]);
    final committed = await repo.commit(first);
    expect(committed.revision, 1);
    expect(committed.alreadyCommitted, isFalse);
    await repo.commit(turn('root', 'r2', 1, [WorldEvent.advanceTime(9)]));
    final retried = await repo.commit(first);
    expect(retried.alreadyCommitted, isTrue);
    expect(retried.revision, 1);
    expect(retried.state.minute, 3);
    expect((await repo.head('root')).state.minute, 12);
    expect(await repo.history('root'), hasLength(2));
    await expectLater(repo.commit(turn('root', 'r1', 0, [],
      narration: 'Different result')), throwsA(isA<RequestConflict>()));
    await expectLater(repo.commit(turn('root', 'stale', 0, [])),
      throwsA(isA<RevisionConflict>()));
    expect((await repo.head('root')).revision, 2);
    expect(canonicalJson((await repo.scenarioFor('root')).toJson()),
      canonicalJson(scenario.toJson()));
  });

  test('invalid event batch has no partial commit', () async {
    await createRoot();
    await expectLater(repo.commit(turn('root', 'bad', 0, [
      WorldEvent.advanceTime(10),
      WorldEvent.moveActor('missing', scenario.locations.first.id),
    ])), throwsFormatException);
    expect((await repo.head('root')).revision, 0);
    expect((await repo.head('root')).state.minute, 0);
    expect(await repo.history('root'), isEmpty);
    expect((await repo.commit(turn('root', 'bad', 0, []))).revision, 1);
  });

  test('SQLite failure after ledger insert rolls back the entire transaction', () async {
    await createRoot();
    // Open the same SQLite file through the test factory to inject a failure.
    // This is real SQLite behavior, not a mock repository.
    final db = await factory.openDatabase(path);
    await db.execute('''
CREATE TRIGGER fail_projection BEFORE UPDATE OF head_revision ON timelines
BEGIN SELECT RAISE(ABORT, 'test projection failure'); END
''');
    final request = turn('root', 'retry', 0, [WorldEvent.advanceTime(5)]);
    await expectLater(repo.commit(request), throwsA(isA<DatabaseException>()));
    expect(await repo.history('root'), isEmpty);
    expect((await repo.head('root')).revision, 0);
    await db.execute('DROP TRIGGER fail_projection');
    expect((await repo.commit(request)).state.minute, 5);
    expect(await repo.history('root'), hasLength(1));
  });

  test('concurrent writers from one head cannot both commit', () async {
    await createRoot();
    Future<bool> attempt(TurnCommit value) async {
      try {
        await repo.commit(value);
        return true;
      } on RevisionConflict {
        return false;
      }
    }
    final outcomes = await Future.wait([
      attempt(turn('root', 'a', 0, [WorldEvent.advanceTime(1)])),
      attempt(turn('root', 'b', 0, [WorldEvent.advanceTime(2)])),
    ]);
    expect(outcomes.where((success) => success), hasLength(1));
    expect(await repo.history('root'), hasLength(1));
    expect((await repo.head('root')).revision, 1);
  });

  test('chat previews reflect inherited accepted history, not a discarded future', () async {
    await createRoot();
    await repo.commit(turn('root', 'preview-first', 0, [],
      narration: 'The archive opens at dawn.'));
    await repo.commit(turn('root', 'preview-future', 1, [],
      narration: 'The discarded future.'));
    await repo.fork(parentId: 'root', revision: 1, newTimelineId: 'preview-branch');
    var chats = await repo.listChats();
    expect(chats.single.id, 'preview-branch');
    expect(chats.single.lastReplyPreview, 'The archive opens at dawn.');
    await repo.commit(turn('preview-branch', 'preview-next', 1, [],
      narration: 'A new scene. ${List.filled(200, '🌸').join()}'));
    chats = await repo.listChats();
    expect(chats.single.lastReplyPreview, startsWith('A new scene.'));
    expect(chats.single.lastReplyPreview!.runes.length, 161);
    await repo.close();
    repo = await SqliteTimelineRepository.open(factory: factory, path: path);
    expect((await repo.listChats()).single.lastReplyPreview,
      chats.single.lastReplyPreview);
    expect((await repo.history('root')).last.narration, 'The discarded future.');
  });

  test('chat notes persist, follow rewrites, and restore without crossing conversations', () async {
    await createRoot();
    await repo.saveStoryNote('root', '  Keep the pacing gentle.  ');
    expect(await repo.readStoryNote('root'), 'Keep the pacing gentle.');
    expect(await repo.history('root'), isEmpty);
    await repo.commit(turn('root', 'note-test', 0, []));
    await repo.fork(parentId: 'root', revision: 1, newTimelineId: 'note-branch');
    expect(await repo.readStoryNote('note-branch'), 'Keep the pacing gentle.');
    await createRoot('independent-note');
    expect(await repo.readStoryNote('independent-note'), isNull);
    await repo.saveStoryNote('note-branch', 'Keep the dialogue natural.');
    final exported = await repo.backups.exportAdventure('note-branch');
    expect(exported.storyNote, 'Keep the dialogue natural.');
    final restored = await repo.backups.restore(exported, newAdventureId: 'note-copy');
    expect(await repo.readStoryNote(restored.selectedTimelineId), 'Keep the dialogue natural.');
    await repo.close();
    repo = await SqliteTimelineRepository.open(factory: factory, path: path);
    expect(await repo.readStoryNote('root'), 'Keep the dialogue natural.');
    await repo.saveStoryNote('note-branch', '');
    expect(await repo.readStoryNote('root'), isNull);
    expect(await repo.readStoryNote(restored.selectedTimelineId), 'Keep the dialogue natural.');
    expect((await repo.head('root')).revision, 1);
  });

  test('transcript recall retrieves middle text and never crosses chat or fork history', () async {
    await createRoot();
    final padding = List.filled(1000, 'x').join();
    await repo.commit(turn('root', 'old-detail', 0, [],
      narration: 'Start $padding Sapphire compass is behind the bookshelf. $padding End.'));
    await repo.commit(turn('root', 'discarded', 1, [],
      narration: 'Sapphire compass WRONG_FUTURE.'));
    await repo.fork(parentId: 'root', revision: 1, newTimelineId: 'branch');
    await repo.commit(turn('branch', 'branch-detail', 1, [],
      narration: 'The sapphire compass is still missing.'));
    await createRoot('other');
    await repo.commit(turn('other', 'other-detail', 0, [],
      narration: 'Sapphire compass OTHER_CHAT.'));
    final terms = transcriptRecallTerms('Where is the sapphire compass?');
    final matches = await repo.recallTranscript('branch', throughRevision: 2, terms: terms);
    expect(matches.map((hit) => hit.requestId).toSet(), {'old-detail', 'branch-detail'});
    final old = matches.singleWhere((hit) => hit.requestId == 'old-detail');
    expect(old.narrationExcerpt, contains('behind the bookshelf'));
    expect(old.narrationExcerpt.length, lessThan(510));
    expect((await repo.recallTranscript('branch', throughRevision: 1, terms: terms))
      .map((hit) => hit.requestId), ['old-detail']);
    await repo.close();
    repo = await SqliteTimelineRepository.open(factory: factory, path: path);
    expect((await repo.recallTranscript('branch', throughRevision: 2, terms: terms))
      .map((hit) => hit.requestId), matches.map((hit) => hit.requestId));
  });

  test('nested historical forks isolate memory, secrets, clock and future events', () async {
    await createRoot();
    await repo.commit(turn('root', 'base', 0, [
      WorldEvent.advanceTime(10),
      WorldEvent.recordMemory(MemoryRecord(
        id: 'shared-history', kind: MemoryKind.promise, ownerId: actor,
        text: 'A promise', importance: 80, evidenceId: 'base',
      )),
    ]));
    await repo.commit(turn('root', 'parent-future', 1, [
      WorldEvent.advanceTime(7), WorldEvent.setFact('path', 'North'),
      WorldEvent.recordKnowledge(KnowledgeRecord(
        id: 'parent-secret', holderId: actor, claim: 'North secret',
        source: 'parent-future', confidence: 95,
      )),
    ]));
    final fork = await repo.fork(parentId: 'root', revision: 1, newTimelineId: 'west');
    expect(fork.adventureId, 'root');
    expect(fork.parentId, 'root');
    expect(fork.state.minute, 10);
    expect(fork.state.knowledge, isEmpty);
    expect(fork.state.memories, hasLength(1));
    await repo.commit(turn('west', 'branch', 1, [
      WorldEvent.advanceTime(4),
      WorldEvent.setFact('path', 'West'),
      WorldEvent.schedule(ScheduledWorldEvent(
        id: 'west-meeting', dueMinute: 30, kind: 'meeting', payload: {},
      )),
      WorldEvent.setRandomState(21),
    ]));
    final nested = await repo.fork(parentId: 'west', revision: 0, newTimelineId: 'fresh');
    expect(nested.state.minute, 0);
    expect(nested.state.memories, isEmpty);
    expect(await repo.history('fresh'), isEmpty);
    final westHistory = await repo.history('west');
    expect(westHistory.map((t) => t.requestId), ['base', 'branch']);
    expect((await repo.history('root')).map((t) => t.requestId), ['base', 'parent-future']);
    final root = (await repo.head('root')).state;
    final west = (await repo.head('west')).state;
    expect(root.facts['path'], 'North');
    expect(root.knowledge, hasLength(1));
    expect(root.scheduled, isEmpty);
    expect(root.randomState, 11);
    expect(west.facts['path'], 'West');
    expect(west.knowledge, isEmpty);
    expect(west.scheduled, hasLength(1));
    expect(west.randomState, 21);
    expect((await repo.loadAt('west', 0)).minute, 0);
    expect(canonicalJson((await repo.loadAt('west', 2)).toJson()), canonicalJson(west.toJson()));
    expect(await repo.list(), hasLength(3));
    await expectLater(repo.fork(parentId: 'west', revision: 100, newTimelineId: 'invalid'),
      throwsRangeError);
  });

  test('separate adventures use the same immutable scenario, not the same state', () async {
    await createRoot();
    await createRoot('other');
    await repo.commit(turn('root', 'one', 0, [WorldEvent.setFact('x', 'value')]));
    expect((await repo.head('other')).state.facts, isEmpty);
    expect((await repo.head('other')).adventureId, 'other');
    final edited = ScenarioDefinition(
      id: scenario.id, revision: scenario.revision, title: 'Edited',
      rating: scenario.rating, rpgEnabled: scenario.rpgEnabled,
      actors: scenario.actors, locations: scenario.locations, source: scenario.source,
    );
    await expectLater(repo.create(
      timelineId: 'collision', scenario: edited, mode: ExperienceMode.story,
      playerName: 'Test', randomSeed: 1,
    ), throwsStateError);
    expect(await repo.list(), hasLength(2));
  });

  test('reopening persists and replays a longer story without AI calls', () async {
    await createRoot();
    for (var i = 0; i < 120; i++) {
      await repo.commit(turn('root', 'request-$i', i, [
        WorldEvent.advanceTime(1), WorldEvent.setFact('progress', '$i'),
      ]));
    }
    final before = (await repo.head('root')).state;
    await repo.close();
    repo = await SqliteTimelineRepository.open(factory: factory, path: path);
    expect((await repo.head('root')).revision, 120);
    expect((await repo.loadAt('root', 60)).minute, 60);
    expect(canonicalJson((await repo.loadAt('root', 120)).toJson()),
      canonicalJson(before.toJson()));
    expect(await repo.history('root'), hasLength(120));
  });

  test('chat index persists one active path per independent conversation', () async {
    await createRoot();
    await repo.commit(turn('root', 'base', 0, [], narration: 'First reply.'));
    await createRoot('independent');
    await repo.fork(parentId: 'root', revision: 1, newTimelineId: 'alternate');
    await repo.commit(turn('alternate', 'next', 1, [], narration: 'Continued reply.'));
    expect((await repo.listChats()).map((head) => head.id), ['alternate', 'independent']);
    expect(await repo.list(), hasLength(3));
    await repo.close();
    repo = await SqliteTimelineRepository.open(factory: factory, path: path);
    final chats = await repo.listChats();
    expect(chats.map((head) => head.id), ['alternate', 'independent']);
    expect((await repo.history(chats.first.id)).map((turn) => turn.narration),
      ['First reply.', 'Continued reply.']);
    expect(await repo.history('independent'), isEmpty);
  });

  test('legacy database path is refused and legacy file remains untouched', () async {
    final legacy = File(p.join(temp.path, 'storyloom.db'));
    await legacy.writeAsString('legacy sentinel');
    await expectLater(SqliteTimelineRepository.open(factory: factory, path: legacy.path),
      throwsArgumentError);
    expect(await legacy.readAsString(), 'legacy sentinel');
  });
}
