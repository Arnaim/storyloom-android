import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyloom/ui/theme.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/timeline_repository.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/world_event.dart';
import 'package:storyloom/v2/domain/world_records.dart';
import 'package:storyloom/v2/domain/world_state.dart';
import 'package:storyloom/v2/infrastructure/sqlite_timeline_repository.dart';
import 'package:storyloom/v2/presentation/material_compat.dart';
import 'package:storyloom/v2/presentation/reader_controller.dart';
import 'package:storyloom/v2/presentation/reader_views.dart';
import 'package:storyloom/v2/presentation/storyloom_session.dart';

import 'presentation_test_support.dart';

final _scenario = ScenarioDefinition(
  id: 'performance:archive',
  revision: 1,
  title: 'The archive',
  rating: AudienceRating.general,
  rpgEnabled: false,
  actors: const [],
  locations: const [],
  source: const {'description': 'A test archive.'},
);

final _profile = AiProfile(
  id: 'performance-reader',
  provider: AiProvider.openRouter,
  model: 'openrouter/free',
  freeOnly: true,
);

/// Records requests at the real SQLite boundary instead of assuming that a
/// bounded widget also performs bounded I/O.
final class _Reads implements TimelineRepository {
  _Reads(this.delegate);
  final TimelineRepository delegate;
  final historyReads = <({String id, int? through, int? limit})>[];
  final relatedReads = <String>[];
  int headReads = 0;
  int listReads = 0;
  Object? nextHistoryFailure;
  Future<void> Function()? beforeNextHistory;

  @override
  Future<List<TurnCommit>> history(
    String timelineId, {
    int? throughRevision,
    int? limit,
  }) async {
    historyReads.add((id: timelineId, through: throughRevision, limit: limit));
    final gate = beforeNextHistory;
    beforeNextHistory = null;
    await gate?.call();
    final failure = nextHistoryFailure;
    nextHistoryFailure = null;
    if (failure != null) throw failure;
    return delegate.history(
      timelineId,
      throughRevision: throughRevision,
      limit: limit,
    );
  }

  @override
  Future<List<TimelineReference>> related(String adventureId) {
    relatedReads.add(adventureId);
    return delegate.related(adventureId);
  }

  @override
  Future<TimelineHead> head(String timelineId) {
    headReads++;
    return delegate.head(timelineId);
  }

  @override
  Future<List<TimelineHead>> list() {
    listReads++;
    return delegate.list();
  }

  @override
  Future<ScenarioDefinition> scenarioFor(String timelineId) =>
      delegate.scenarioFor(timelineId);
  @override
  Future<WorldState> loadAt(String timelineId, int revision) =>
      delegate.loadAt(timelineId, revision);
  @override
  Future<TimelineHead> fork({
    required String parentId,
    required int revision,
    required String newTimelineId,
  }) => delegate.fork(
    parentId: parentId,
    revision: revision,
    newTimelineId: newTimelineId,
  );
  @override
  Future<CommitReceipt> commit(TurnCommit turn) => delegate.commit(turn);
  @override
  Future<TimelineHead> create({
    required String timelineId,
    required ScenarioDefinition scenario,
    required ExperienceMode mode,
    required String playerName,
    required int randomSeed,
    bool adultOptIn = false,
  }) => delegate.create(
    timelineId: timelineId,
    scenario: scenario,
    mode: mode,
    playerName: playerName,
    randomSeed: randomSeed,
    adultOptIn: adultOptIn,
  );
  @override
  Future<void> close() => delegate.close();
}

Future<PresentationHarness> _harness() => createPresentationHarness(
  scenarios: [_scenario],
  preferences: SessionPreferences(profile: _profile),
);

Future<TimelineHead> _root(PresentationHarness harness, String id) =>
    harness.repo.create(
      timelineId: id,
      scenario: _scenario,
      mode: ExperienceMode.story,
      playerName: 'Reader',
      randomSeed: 19,
    );

Future<void> _append(
  PresentationHarness harness,
  String id,
  int before, {
  bool memory = false,
}) => harness.repo
    .commit(
      TurnCommit(
        timelineId: id,
        requestId: '$id-turn-${before + 1}',
        expectedRevision: before,
        action: 'Wait',
        narration: 'Scene ${before + 1} on $id.',
        events: [
          WorldEvent.advanceTime(1),
          if (memory)
            WorldEvent.recordMemory(
              MemoryRecord(
                id: '$id-memory-${before + 1}',
                kind: MemoryKind.episodic,
                ownerId: 'player',
                text:
                    'Archive detail ${before + 1}. ${List.filled(24, 'shelves').join(' ')}',
                importance: 40,
                evidenceId: '$id-turn-${before + 1}',
                revision: before + 1,
              ),
            ),
        ],
      ),
    )
    .then((_) {});

Future<void> _seed(
  PresentationHarness harness,
  String id,
  int turns, {
  bool memory = false,
}) async {
  await _root(harness, id);
  for (var revision = 0; revision < turns; revision++) {
    await _append(harness, id, revision, memory: memory);
  }
}

ReaderController _reader(
  PresentationHarness harness,
  _Reads reads,
  String id,
) => ReaderController(
  timelines: reads,
  journal: harness.repo,
  engine: harness.session.engine,
  timelineId: id,
  options: () => ReaderRequestOptions(profile: _profile),
  newId: harness.session.newId,
  errorMessage: safeUiError,
);

void main() {
  test('long nested histories load one bounded page and only related metadata', () async {
    final harness = await _harness();
    addTearDown(harness.close);
    await _seed(harness, 'long-root', 480, memory: true);
    var branchId = 'long-root';
    var forkRevision = 420;
    for (var depth = 1; depth <= 6; depth++) {
      final next = 'nested-$depth';
      await harness.repo.fork(
        parentId: branchId,
        revision: forkRevision,
        newTimelineId: next,
      );
      await _append(harness, next, forkRevision, memory: true);
      await _append(harness, next, forkRevision + 1, memory: true);
      branchId = next;
      forkRevision += 2;
    }
    for (var i = 0; i < 12; i++) {
      await _root(harness, 'unrelated-$i');
    }
    final db = await databaseFactoryFfiNoIsolate.openDatabase(
      p.join(harness.directory.path, SqliteTimelineRepository.databaseName),
    );
    // Reader navigation must not decode unrelated snapshots, even when an
    // unrelated adventure needs separate recovery.
    await db.update(
      'timelines',
      {'head_json': 'INVALID_UNRELATED_SNAPSHOT'},
      where: 'id = ?',
      whereArgs: ['unrelated-0'],
    );

    final reads = _Reads(harness.repo);
    final reader = _reader(harness, reads, branchId);
    addTearDown(reader.dispose);
    final initial = Stopwatch()..start();
    expect(await reader.load(), isTrue);
    initial.stop();
    expect(reader.head!.revision, 432);
    expect(reader.history, hasLength(40));
    expect(reader.historyFirstRevision, 393);
    expect(reader.historyLastRevision, 432);
    expect(reader.branches, hasLength(7));
    expect(reads.headReads, 1);
    expect(reads.listReads, 0);
    expect(reads.relatedReads, ['long-root']);
    expect(reads.historyReads.single.limit, 40);
    final accepted = reader.acceptedNarration;
    final canonicalHead = canonicalJson(reader.head!.state.toJson());
    final fullHistory = await harness.repo.history(branchId);
    final paged = [...reader.history];
    final pages = Stopwatch()..start();
    while (reader.hasOlderHistory) {
      expect(await reader.loadOlderHistory(), isTrue);
      expect(reader.history.length, lessThanOrEqualTo(40));
      expect(reader.acceptedNarration, accepted);
      expect(reader.isHistorical, isFalse);
      paged.insertAll(0, reader.history);
    }
    pages.stop();
    expect(
      paged.map((turn) => canonicalJson(turn.toJson())),
      fullHistory.map((turn) => canonicalJson(turn.toJson())),
    );
    expect(
      paged.any((turn) => turn.requestId == 'long-root-turn-480'),
      isFalse,
    );
    expect(reader.historyFirstRevision, 1);
    expect(await reader.loadOlderHistory(), isFalse);
    expect(await reader.loadNewerHistory(), isTrue);
    expect(reader.historyFirstRevision, 33);
    expect(reader.historyLastRevision, 72);
    expect(reader.history.any((turn) => turn.expectedRevision == 199), isFalse);
    expect(await reader.inspectCheckpoint(200), isTrue);
    expect(reader.acceptedNarration, fullHistory[199].narration);
    expect(reader.visibleState!.minute, 200);
    expect(reader.historyFirstRevision, 33);
    expect(reads.historyReads.last.limit, 1);
    expect(await reader.loadLatestHistory(), isTrue);
    expect(reader.acceptedNarration, fullHistory[199].narration);
    expect(await reader.inspectCheckpoint(432), isTrue);
    expect(reader.acceptedNarration, accepted);
    expect(
      canonicalJson((await harness.repo.head(branchId)).state.toJson()),
      canonicalHead,
    );
    expect(
      reads.historyReads.every(
        (read) => read.limit != null && read.limit! <= 40,
      ),
      isTrue,
    );
    expect(reads.listReads, 0);
    expect(harness.gateway.calls, isEmpty);

    final plan = await db.rawQuery(
      '''
EXPLAIN QUERY PLAN SELECT id, adventure_id, parent_id, scenario_id,
scenario_revision, fork_revision, head_revision FROM timelines
WHERE adventure_id = ? ORDER BY id
''',
      ['long-root'],
    );
    final detail = plan.map((row) => row['detail']).join(' ');
    expect(detail, contains('timelines_adventure_identity'));
    expect(detail, isNot(contains('TEMP B-TREE')));
    // Diagnostic timings describe this host only; correctness gates use the
    // fixed page/query bounds above rather than a flaky latency threshold.
    // ignore: avoid_print
    print(
      'M12 local benchmark: 432 inherited turns, 6 nested forks, '
      '12 unrelated adventures; initial reader ${initial.elapsedMicroseconds} us '
      '(40 turns, 1 selected head, 7 metadata references); '
      'all older pages ${pages.elapsedMicroseconds} us.',
    );
  });

  test(
    'paging errors retain the scene and stale heads require explicit reload',
    () async {
      final harness = await _harness();
      addTearDown(harness.close);
      await _seed(harness, 'root', 90);
      final reads = _Reads(harness.repo);
      final reader = _reader(harness, reads, 'root');
      addTearDown(reader.dispose);
      expect(await reader.load(), isTrue);
      final page = reader.history.map((turn) => turn.requestId).toList();
      final accepted = reader.acceptedNarration;
      reads.nextHistoryFailure = StateError('PRIVATE_STORAGE_DETAIL');
      expect(await reader.loadOlderHistory(), isFalse);
      expect(reader.history.map((turn) => turn.requestId), page);
      expect(reader.acceptedNarration, accepted);
      expect(reader.historyProblem, isNot(contains('PRIVATE_STORAGE_DETAIL')));
      expect(reader.isHistoryLoading, isFalse);
      expect(reader.canAct, isTrue);
      expect(await reader.loadOlderHistory(), isTrue);
      expect(reader.historyFirstRevision, 11);
      await _append(harness, 'root', 90);
      expect(await reader.loadNewerHistory(), isFalse);
      expect(reader.historyFirstRevision, 11);
      expect(reader.head!.revision, 90);
      expect(reader.acceptedNarration, accepted);
      expect(reader.hasStaleHead, isTrue);
      expect(reader.canAct, isFalse);
      expect(await reader.submit(PlayerAction.wait(1)), isFalse);
      reader.dismissProblem();
      expect(reader.canAct, isFalse);
      expect(await reader.load(), isTrue);
      expect(reader.head!.revision, 91);
      expect(reader.historyFirstRevision, 52);
      expect(reader.acceptedNarration, 'Scene 91 on root.');
      expect(reader.hasStaleHead, isFalse);
      expect(harness.gateway.calls, isEmpty);
    },
  );

  test(
    'a late older-page read cannot overwrite a newly selected timeline',
    () async {
      final harness = await _harness();
      addTearDown(harness.close);
      await _seed(harness, 'root', 85);
      await _seed(harness, 'other', 2);
      final reads = _Reads(harness.repo);
      final reader = _reader(harness, reads, 'root');
      addTearDown(reader.dispose);
      expect(await reader.load(), isTrue);
      final entered = Completer<void>();
      final release = Completer<void>();
      reads.beforeNextHistory = () async {
        entered.complete();
        await release.future;
      };
      final older = reader.loadOlderHistory();
      await entered.future;
      expect(reader.isHistoryLoading, isTrue);
      expect(await reader.openTimeline('other'), isTrue);
      release.complete();
      expect(await older, isFalse);
      expect(reader.timelineId, 'other');
      expect(reader.history, hasLength(2));
      expect(reader.acceptedNarration, 'Scene 2 on other.');
      expect(reader.isHistoryLoading, isFalse);
      expect(reader.historyProblem, isNull);
      expect(harness.gateway.calls, isEmpty);
    },
  );

  test(
    'a successful turn remains accepted when its newest-page refresh fails',
    () async {
      final harness = await _harness();
      addTearDown(harness.close);
      await _seed(harness, 'root', 85);
      final reads = _Reads(harness.repo);
      final reader = _reader(harness, reads, 'root');
      addTearDown(reader.dispose);
      expect(await reader.load(), isTrue);
      expect(await reader.loadOlderHistory(), isTrue);
      reads.nextHistoryFailure = StateError('POST_COMMIT_READ_FAILURE');
      expect(await reader.submit(PlayerAction.wait(1)), isTrue);
      expect(reader.head!.revision, 86);
      expect(
        reader.acceptedNarration,
        'The guide waits for your next decision.',
      );
      expect(reader.history, hasLength(1));
      expect(reader.phase, ReaderPhase.ready);
      expect(reader.historyProblem, isNotNull);
      expect(reader.canRetry, isFalse);
      expect((await harness.repo.head('root')).revision, 86);
      expect(harness.gateway.calls, hasLength(1));
      expect(await reader.loadLatestHistory(), isTrue);
      expect(reader.history, hasLength(40));
      expect(reader.historyFirstRevision, 47);
      expect(
        reader.acceptedNarration,
        'The guide waits for your next decision.',
      );
      expect(harness.gateway.calls, hasLength(1));
    },
  );

  test(
    'metadata reads stay separate from full replay integrity checks',
    () async {
      final harness = await _harness();
      addTearDown(harness.close);
      await _seed(harness, 'root', 3);
      await harness.repo.fork(
        parentId: 'root',
        revision: 2,
        newTimelineId: 'branch',
      );
      await _append(harness, 'branch', 2);
      final db = await databaseFactoryFfiNoIsolate.openDatabase(
        p.join(harness.directory.path, SqliteTimelineRepository.databaseName),
      );
      await db.update(
        'timelines',
        {'base_json': 'INVALID_REPLAY_BASE'},
        where: 'id = ?',
        whereArgs: ['root'],
      );
      expect((await harness.repo.related('root')).map((entry) => entry.id), [
        'branch',
        'root',
      ]);
      expect((await harness.repo.scenarioFor('branch')).id, _scenario.id);
      expect(
        (await harness.repo.history(
          'branch',
          limit: 2,
        )).map((turn) => turn.requestId),
        ['root-turn-2', 'branch-turn-3'],
      );
      await expectLater(
        harness.repo.loadAt('branch', 3),
        throwsFormatException,
      );
      expect((await harness.repo.head('branch')).revision, 3);
      expect(harness.gateway.calls, isEmpty);
    },
  );

  testWidgets(
    'checkpoint controls page older scenes without replacing accepted narration',
    (tester) async {
      final harness = (await tester.runAsync(_harness))!;
      final reads = _Reads(harness.repo);
      final reader = _reader(harness, reads, 'root');
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        reader.dispose();
        await tester.runAsync(harness.close);
      });
      await tester.runAsync(() async {
        await _seed(harness, 'root', 85);
        expect(await reader.load(), isTrue);
      });
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      int? selected;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: Scaffold(
            body: ReaderInspectionPanel(
              controller: reader,
              initialPanel: ReaderPanel.timeline,
              onCheckpoint: (revision) => selected = revision,
              onOpenBranch: (_) {},
              onFork: (_) {},
              onRegenerate: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tapHistory(Finder target, {double delta = 300}) async {
        final scrollable = find
            .descendant(
              of: find.byKey(const Key('reader-timeline-scroll')),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(target, delta, scrollable: scrollable);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pump();
        for (var i = 0; i < 100 && reader.isHistoryLoading; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.pumpAndSettle();
      }

      await tapHistory(find.byKey(const Key('reader-history-older')));
      expect(reader.historyFirstRevision, 6);
      expect(reader.historyLastRevision, 45);
      expect(reader.acceptedNarration, 'Scene 85 on root.');
      await tapHistory(find.text('Checkpoint 35'));
      expect(selected, 35);
      await tapHistory(
        find.byKey(const Key('reader-history-latest')),
        delta: -300,
      );
      expect(reader.historyFirstRevision, 46);
      expect(reader.historyLastRevision, 85);
      expect(reader.acceptedNarration, 'Scene 85 on root.');
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
