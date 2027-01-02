import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../application/local_turn_planner.dart';
import '../application/adventure_backup_store.dart';
import '../application/timeline_repository.dart';
import '../application/turn_journal.dart';
import '../application/transcript_recall.dart';
import '../domain/character_profile.dart';
import '../domain/character_state.dart';
import '../domain/experience_policy.dart';
import '../domain/json_value.dart';
import '../domain/narrative_travel.dart';
import '../domain/rpg_models.dart';
import '../domain/social_models.dart';
import '../domain/social_policy.dart';
import '../domain/scenario_definition.dart';
import '../domain/simulation_models.dart';
import '../domain/story_guidance.dart';
import '../domain/world_event.dart';
import '../domain/world_records.dart';
import '../domain/world_state.dart';
import 'sqlite_scenario_catalog.dart';
import 'sqlite_adventure_backup_store.dart';

/// V2-only storage. Never opens, upgrades or deletes the legacy storyloom.db.
/// All writes use one transaction and a compare-and-set head revision.
final class SqliteTimelineRepository implements TimelineRepository, TurnJournal, ChatTimelineIndex, TranscriptRecallIndex, ChatNotesStore {
  SqliteTimelineRepository._(Database db)
      : _db = db, scenarios = SqliteScenarioCatalog(db);

  static const databaseName = 'storyloom_v2.db';
  static const databaseVersion = 4;
  static const _metadataColumns = [
    'id', 'adventure_id', 'parent_id', 'scenario_id', 'scenario_revision',
    'fork_revision', 'head_revision',
  ];
  static const _headColumns = [..._metadataColumns, 'head_json'];
  final Database _db;
  final SqliteScenarioCatalog scenarios;
  AdventureBackupStore get backups => SqliteAdventureBackupStore(_db);

  static Future<SqliteTimelineRepository> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final selectedFactory = factory ?? databaseFactory;
    final target = path ?? p.join(await selectedFactory.getDatabasesPath(), databaseName);
    // Also protect against accidental explicit use of the legacy filename.
    if (p.basename(target).toLowerCase() == 'storyloom.db') {
      throw ArgumentError('Cannot open the legacy database with the v2 repository');
    }
    final db = await selectedFactory.openDatabase(
      target,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await db.execute('''
CREATE TABLE scenario_revisions (
  scenario_id TEXT NOT NULL,
  revision INTEGER NOT NULL CHECK (revision >= 1),
  definition_json TEXT NOT NULL,
  PRIMARY KEY (scenario_id, revision)
)
''');
          await db.execute('''
CREATE TABLE timelines (
  id TEXT PRIMARY KEY NOT NULL,
  adventure_id TEXT NOT NULL,
  parent_id TEXT REFERENCES timelines(id) ON DELETE RESTRICT,
  scenario_id TEXT NOT NULL,
  scenario_revision INTEGER NOT NULL,
  fork_revision INTEGER NOT NULL CHECK (fork_revision >= 0),
  head_revision INTEGER NOT NULL CHECK (head_revision >= fork_revision),
  base_json TEXT NOT NULL,
  head_json TEXT NOT NULL,
  activity_order INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (scenario_id, scenario_revision)
    REFERENCES scenario_revisions(scenario_id, revision) ON DELETE RESTRICT,
  CHECK (parent_id IS NOT NULL OR (fork_revision = 0 AND adventure_id = id)),
  CHECK (parent_id IS NULL OR parent_id <> id)
)
''');
          await db.execute('''
CREATE TABLE turns (
  timeline_id TEXT NOT NULL REFERENCES timelines(id) ON DELETE RESTRICT,
  revision INTEGER NOT NULL CHECK (revision >= 1),
  request_id TEXT NOT NULL,
  turn_json TEXT NOT NULL,
  PRIMARY KEY (timeline_id, revision),
  UNIQUE (timeline_id, request_id)
)
''');
          await db.execute('CREATE INDEX timelines_adventure ON timelines(adventure_id)');
          await db.execute('CREATE INDEX timelines_parent ON timelines(parent_id)');
          await db.execute('CREATE INDEX timelines_chat_activity ON timelines(adventure_id, activity_order)');
          await _createJournal(db);
          await SqliteScenarioCatalog.createSchema(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 1 || oldVersion >= newVersion || newVersion != 4) {
            throw StateError('No migration from $oldVersion to $newVersion');
          }
          if (oldVersion < 2) await _createJournal(db);
          if (oldVersion < 3) await SqliteScenarioCatalog.createSchema(db);
          if (oldVersion < 4) {
            final columns = await db.rawQuery('PRAGMA table_info(timelines)');
            if (!columns.any((column) => column['name'] == 'activity_order')) {
              await db.execute('ALTER TABLE timelines ADD COLUMN activity_order INTEGER NOT NULL DEFAULT 0');
            }
            await db.execute('CREATE INDEX IF NOT EXISTS timelines_chat_activity ON timelines(adventure_id, activity_order)');
          }
        },
        onDowngrade: (db, oldVersion, newVersion) async {
          throw StateError('Database downgrade is not supported');
        },
        onOpen: (db) async {
          // Additive query acceleration for existing schema-three databases.
          await db.execute('CREATE INDEX IF NOT EXISTS turn_requests_source_history ON turn_requests(source_id)');
          await db.execute('CREATE INDEX IF NOT EXISTS timelines_adventure_identity ON timelines(adventure_id, id)');
          // Additive local chat metadata, no ledger or checkpoint migration.
          await db.execute('''
CREATE TABLE IF NOT EXISTS chat_notes (
  adventure_id TEXT PRIMARY KEY NOT NULL REFERENCES timelines(id) ON DELETE CASCADE,
  note TEXT NOT NULL
)
''');
        },
      ),
    );
    return SqliteTimelineRepository._(db);
  }

  static Future<void> _createJournal(DatabaseExecutor db) async {
    await db.execute('''
CREATE TABLE turn_requests (
  request_id TEXT PRIMARY KEY NOT NULL,
  source_id TEXT NOT NULL REFERENCES timelines(id) ON DELETE RESTRICT,
  target_id TEXT NOT NULL,
  intent_json TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending','committed','failed','cancelled','interrupted')),
  attempt INTEGER NOT NULL CHECK (attempt >= 1),
  failure_code TEXT,
  committed_revision INTEGER,
  CHECK ((status = 'committed' AND committed_revision IS NOT NULL) OR
         (status <> 'committed' AND committed_revision IS NULL))
)
''');
    await db.execute("CREATE UNIQUE INDEX turn_requests_active_source ON turn_requests(source_id) WHERE status = 'pending'");
    await db.execute("CREATE UNIQUE INDEX turn_requests_active_target ON turn_requests(target_id) WHERE status = 'pending'");
  }

  @override
  Future<void> close() => _db.close();

  @override
  Future<TimelineHead> create({
    required String timelineId,
    required ScenarioDefinition scenario,
    required ExperienceMode mode,
    required String playerName,
    required int randomSeed,
    bool adultOptIn = false,
  }) async {
    requireText(timelineId, 'timeline ID');
    ExperiencePolicy.fromScenario(scenario).validateMode(mode);
    RpgDefinition.fromScenario(scenario);
    final state = WorldState.initial(
      scenario, mode: mode, playerName: playerName, randomSeed: randomSeed,
      adultOptIn: adultOptIn,
    );
    final definition = canonicalJson(scenario.toJson());
    return _db.transaction((tx) async {
      final existing = await tx.query(
        'scenario_revisions',
        where: 'scenario_id = ? AND revision = ?',
        whereArgs: [scenario.id, scenario.revision],
      );
      if (existing.isEmpty) {
        await tx.insert('scenario_revisions', {
          'scenario_id': scenario.id, 'revision': scenario.revision,
          'definition_json': definition,
        });
      } else if (existing.single['definition_json'] != definition) {
        throw StateError('Scenario revision already exists with different content');
      }
      await scenarios.registerTimelineScenario(tx, scenario);
      await _insertTimeline(tx, id: timelineId, adventureId: timelineId,
        parentId: null, revision: 0, state: state);
      return _head(await _row(tx, timelineId));
    });
  }

  // Transaction-local ordering does not depend on wall-clock changes.
  Future<int> _nextActivity(DatabaseExecutor db) async {
    final rows = await db.rawQuery(
      'SELECT COALESCE(MAX(activity_order), 0) + 1 AS next_activity FROM timelines');
    return rows.single['next_activity'] as int;
  }

  Future<void> _insertTimeline(
    DatabaseExecutor db, {
    required String id,
    required String adventureId,
    required String? parentId,
    required int revision,
    required WorldState state,
  }) async {
    final snapshot = canonicalJson(state.toJson());
    await db.insert('timelines', {
      'id': id, 'adventure_id': adventureId, 'parent_id': parentId,
      'scenario_id': state.scenarioId, 'scenario_revision': state.scenarioRevision,
      'fork_revision': revision, 'head_revision': revision,
      'base_json': snapshot, 'head_json': snapshot,
      'activity_order': await _nextActivity(db),
    });
  }

  Future<Map<String, Object?>> _row(DatabaseExecutor db, String id,
      {List<String>? columns}) async {
    final rows = await db.query('timelines', columns: columns,
      where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) throw StateError('Timeline not found: $id');
    return rows.single;
  }

  WorldState _snapshot(Map<String, Object?> row, String column) {
    final state = WorldState.fromJson(decodeObject(row[column] as String));
    if (state.scenarioId != row['scenario_id'] ||
        state.scenarioRevision != row['scenario_revision']) {
      throw StateError('Snapshot scenario mismatch');
    }
    return state;
  }

  TimelineHead _head(Map<String, Object?> row, {String? lastReplyPreview}) => TimelineHead(
    id: row['id'] as String,
    adventureId: row['adventure_id'] as String,
    parentId: row['parent_id'] as String?,
    forkRevision: row['fork_revision'] as int,
    revision: row['head_revision'] as int,
    state: _snapshot(row, 'head_json'),
    lastReplyPreview: lastReplyPreview,
  );

  TimelineReference _reference(Map<String, Object?> row) => TimelineReference(
    id: row['id'] as String,
    adventureId: row['adventure_id'] as String,
    parentId: row['parent_id'] as String?,
    scenarioId: row['scenario_id'] as String,
    scenarioRevision: row['scenario_revision'] as int,
    forkRevision: row['fork_revision'] as int,
    revision: row['head_revision'] as int,
  );

  @override
  Future<TimelineHead> head(String timelineId) async =>
      _head(await _row(_db, timelineId, columns: _headColumns));

  @override
  Future<List<TimelineHead>> list() async => List.unmodifiable(
    (await _db.query('timelines', columns: _headColumns,
      orderBy: 'adventure_id, id')).map(_head),
  );

  /// Keep all branches in storage, but show the most recently active path
  /// per conversation. Pre-v4 and imported paths use insertion order until
  /// their next accepted turn because older data contains no activity order.
  @override
  Future<List<TimelineHead>> listChats() => _db.transaction((tx) async {
    final rows = await tx.rawQuery('''
SELECT ${_headColumns.map((c) => 't.$c').join(', ')}
FROM timelines t
WHERE t.id = (
  SELECT candidate.id FROM timelines candidate
  WHERE candidate.adventure_id = t.adventure_id
  ORDER BY candidate.activity_order DESC, candidate.rowid DESC
  LIMIT 1
)
ORDER BY t.activity_order DESC, t.rowid DESC
''');
    final result = <TimelineHead>[];
    for (final row in rows) {
      final preview = await _latestChatPreview(tx, row);
      result.add(_head(row, lastReplyPreview: preview));
    }
    return List.unmodifiable(result);
  });

  /// A fork with no local turns inherits its last reply from the exact
  /// fork revision, never the parent's discarded future.
  Future<String?> _latestChatPreview(DatabaseExecutor tx,
      Map<String, Object?> start) async {
    final revision = start['head_revision'] as int;
    if (revision == 0) return null;
    var row = start;
    final visited = <String>{};
    while (true) {
      _checkRevision(row, revision);
      if (!visited.add(row['id'] as String)) {
        throw StateError('Timeline ancestry cycle');
      }
      if (revision > (row['fork_revision'] as int)) {
        final rows = await tx.query('turns',
          where: 'timeline_id = ? AND revision = ?',
          whereArgs: [row['id'], revision], limit: 1);
        if (rows.length != 1) throw StateError('Missing chat reply');
        final accepted = _decodeTurn(rows.single);
        if (accepted.playerAction?.arcChoice != null) return null;
        final text = accepted.narration.trim().replaceAll(RegExp(r'\s+'), ' ');
        final runes = text.runes;
        return runes.length <= 160
            ? text : '${String.fromCharCodes(runes.take(160))}…';
      }
      row = await _parent(tx, row, metadataOnly: true);
    }
  }

  @override
  Future<List<TimelineReference>> related(String adventureId) async {
    requireText(adventureId, 'adventure ID');
    return List.unmodifiable((await _db.query('timelines',
      columns: _metadataColumns, where: 'adventure_id = ?',
      whereArgs: [adventureId], orderBy: 'id')).map(_reference));
  }

  @override
  Future<ScenarioDefinition> scenarioFor(String timelineId) =>
      _db.transaction((tx) async {
        final timeline = await _row(tx, timelineId, columns: _metadataColumns);
        final rows = await tx.query('scenario_revisions',
          where: 'scenario_id = ? AND revision = ?',
          whereArgs: [timeline['scenario_id'], timeline['scenario_revision']],
        );
        return ScenarioDefinition.fromJson(
          decodeObject(rows.single['definition_json'] as String),
        );
      });

  @override
  Future<TimelineHead> fork({
    required String parentId,
    required int revision,
    required String newTimelineId,
  }) {
    requireText(newTimelineId, 'new timeline ID');
    return _db.transaction((tx) async {
      final parent = await _row(tx, parentId);
      final state = await _loadAt(tx, parent, revision);
      await _insertTimeline(tx, id: newTimelineId,
        adventureId: parent['adventure_id'] as String,
        parentId: parentId, revision: revision, state: state);
      return _head(await _row(tx, newTimelineId));
    });
  }

  void _checkRevision(Map<String, Object?> row, int revision) {
    if (revision < 0 || revision > (row['head_revision'] as int)) {
      throw RangeError('Revision $revision is not in this timeline');
    }
  }

  Future<List<Map<String, Object?>>> _localTurns(
    DatabaseExecutor db, Map<String, Object?> row, int through,
  ) => db.query('turns',
    where: 'timeline_id = ? AND revision > ? AND revision <= ?',
    whereArgs: [row['id'], row['fork_revision'], through],
    orderBy: 'revision ASC',
  );

  TurnCommit _decodeTurn(Map<String, Object?> row) {
    final turn = TurnCommit.fromJson(decodeObject(row['turn_json'] as String));
    if (turn.timelineId != row['timeline_id'] ||
        turn.requestId != row['request_id'] ||
        turn.expectedRevision + 1 != row['revision']) {
      throw StateError('Invalid persisted turn envelope');
    }
    return turn;
  }

  Future<Map<String, Object?>> _parent(
    DatabaseExecutor db, Map<String, Object?> row, {bool metadataOnly = false}
  ) async {
    final parentId = row['parent_id'] as String?;
    if (parentId == null) throw StateError('Missing timeline ancestor');
    final parent = await _row(db, parentId,
      columns: metadataOnly ? _metadataColumns : null);
    if (parent['adventure_id'] != row['adventure_id'] ||
        parent['scenario_id'] != row['scenario_id'] ||
        parent['scenario_revision'] != row['scenario_revision']) {
      throw StateError('Timeline ancestry mismatch');
    }
    return parent;
  }

  /// Independently replay the inherited prefix and local events from genesis.
  /// Fork snapshots are checked against the ledger, not trusted as authority.
  /// Normal head reads use the projection; historical replay is intentionally
  /// linear until checkpoint acceleration is introduced.
  Future<WorldState> _loadAt(
    DatabaseExecutor db, Map<String, Object?> start, int revision,
  ) async {
    var row = start;
    var through = revision;
    final visited = <String>{};
    final segments = <({Map<String, Object?> row, int through})>[];
    while (true) {
      _checkRevision(row, through);
      if (!visited.add(row['id'] as String)) {
        throw StateError('Timeline ancestry cycle');
      }
      final base = row['fork_revision'] as int;
      if (through >= base) segments.add((row: row, through: through));
      if (row['parent_id'] == null) break;
      if (through > base) through = base;
      row = await _parent(db, row);
    }

    var state = _snapshot(row, 'base_json');
    var next = 0;
    for (final segment in segments.reversed) {
      final branch = segment.row;
      if (next != branch['fork_revision'] ||
          canonicalJson(state.toJson()) != branch['base_json']) {
        throw StateError('Fork checkpoint differs from inherited replay');
      }
      for (final eventRow in await _localTurns(db, branch, segment.through)) {
        final turn = _decodeTurn(eventRow);
        if (turn.expectedRevision != next) throw StateError('Gap in turn ledger');
        state = reduceWorld(state, turn.events);
        next++;
      }
      if (next != segment.through) throw StateError('Missing turn history');
      if (next == branch['head_revision'] &&
          canonicalJson(state.toJson()) != branch['head_json']) {
        throw StateError('Head projection differs from replay');
      }
    }
    if (next != revision) throw StateError('Missing inherited turn history');
    return state;
  }

  @override
  Future<WorldState> loadAt(String timelineId, int revision) =>
      _db.transaction((tx) async => _loadAt(tx, await _row(tx, timelineId), revision));

  @override
  Future<List<TurnCommit>> history(String timelineId, {int? throughRevision, int? limit}) =>
      _db.transaction((tx) async {
        if (limit != null && limit < 1) throw ArgumentError('History limit must be positive');
        var row = await _row(tx, timelineId, columns: _metadataColumns);
        var through = throughRevision ?? (row['head_revision'] as int);
        _checkRevision(row, through);
        var remaining = limit ?? through;
        final segments = <List<TurnCommit>>[];
        final visited = <String>{};
        while (remaining > 0) {
          if (!visited.add(row['id'] as String)) throw StateError('Timeline ancestry cycle');
          final base = row['fork_revision'] as int;
          if (through > base) {
            final available = through - base;
            final count = remaining < available ? remaining : available;
            final rows = await tx.query('turns',
              where: 'timeline_id = ? AND revision > ? AND revision <= ?',
              whereArgs: [row['id'], base, through],
              orderBy: 'revision DESC', limit: count);
            if (rows.length != count) throw StateError('Missing turn history');
            final turns = rows.map(_decodeTurn).toList();
            var next = through - 1;
            for (final turn in turns) {
              if (turn.expectedRevision != next--) throw StateError('Gap in turn ledger');
            }
            segments.add(turns.reversed.toList());
            remaining -= count;
          }
          if (row['parent_id'] == null || remaining == 0) break;
          if (through > base) through = base;
          row = await _parent(tx, row, metadataOnly: true);
          _checkRevision(row, through);
        }
        return List.unmodifiable(segments.reversed.expand((turns) => turns));
      });

  @override
  Future<String?> readStoryNote(String timelineId) => _db.transaction((tx) async {
    final row = await _row(tx, timelineId, columns: _metadataColumns);
    final rows = await tx.query('chat_notes', columns: ['note'],
      where: 'adventure_id = ?', whereArgs: [row['adventure_id']]);
    return rows.isEmpty ? null : normalizeStoryGuidance(rows.single['note'] as String);
  });

  @override
  Future<void> saveStoryNote(String timelineId, String? note) async {
    final value = normalizeStoryGuidance(note);
    await _db.transaction((tx) async {
      final row = await _row(tx, timelineId, columns: _metadataColumns);
      final adventureId = row['adventure_id'];
      if (value == null) {
        await tx.delete('chat_notes', where: 'adventure_id = ?', whereArgs: [adventureId]);
      } else {
        await tx.insert('chat_notes', {'adventure_id': adventureId, 'note': value},
          conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  @override
  Future<List<TranscriptRecallHit>> recallTranscript(String timelineId, {
    required int throughRevision, required List<String> terms,
  }) async {
    final query = transcriptRecallTerms(terms.join(' '));
    if (query.isEmpty || throughRevision == 0) return const [];
    return _db.transaction((tx) async {
      var row = await _row(tx, timelineId, columns: _metadataColumns);
      var through = throughRevision;
      _checkRevision(row, through);
      final visited = <String>{};
      final candidates = <TurnCommit>[];
      final score = query.map((_) =>
        'CASE WHEN instr(lower(turn_json), ?) > 0 THEN 1 ELSE 0 END').join(' + ');
      while (through > 0) {
        if (!visited.add(row['id'] as String)) {
          throw StateError('Timeline ancestry cycle');
        }
        final base = row['fork_revision'] as int;
        if (through > base) {
          final rows = await tx.rawQuery(
            'SELECT *, ($score) AS recall_matches FROM turns '
            'WHERE timeline_id = ? AND revision > ? AND revision <= ? '
            'ORDER BY recall_matches DESC, revision DESC LIMIT 24',
            [...query, row['id'], base, through]);
          candidates.addAll(rows.where((item) =>
            (item['recall_matches'] as int) > 0).map(_decodeTurn));
        }
        if (row['parent_id'] == null) break;
        if (through > base) through = base;
        row = await _parent(tx, row, metadataOnly: true);
        _checkRevision(row, through);
      }
      return rankTranscriptRecall(candidates, query);
    });
  }

  Future<void> _validateCharacterAndMemoryEvents(DatabaseExecutor tx,
      Map<String, Object?> row, WorldState previous, TurnCommit turn, int revision) async {
    final initialized = <String>{};
    Map<String, CharacterProfile>? profiles;
    ScenarioDefinition? definition;
    Future<CharacterProfile> profileFor(String actorId) async {
      if (profiles == null) {
        final rows = await tx.query('scenario_revisions',
          where: 'scenario_id = ? AND revision = ?',
          whereArgs: [row['scenario_id'], row['scenario_revision']]);
        final scenario = ScenarioDefinition.fromJson(
          decodeObject(rows.single['definition_json'] as String));
        definition = scenario;
        profiles = {for (final p in scenarioCharacters(scenario)) p.id: p};
      }
      final profile = profiles![actorId];
      if (profile == null) throw const FormatException('Actor missing from scenario revision');
      return profile;
    }

    for (final event in turn.events) {
      switch (event.kind) {
        case WorldEventKind.recordMemory:
          final memory = MemoryRecord.fromJson(event.data);
          if (memory.origin != MemoryOrigin.legacy && memory.revision != revision) {
            throw const FormatException('Memory evidence revision does not match turn');
          }
          if (memory.origin == MemoryOrigin.rollingSummary &&
              (turn.simulationRulesVersion != adaptiveSimulationRulesVersion ||
               turn.playerAction == null || memory.evidenceId != 'turn:${turn.requestId}' ||
               memory.id != 'rolling:${turn.requestId}' ||
               !memory.sourceMemoryIds.contains('episode:${turn.requestId}'))) {
            throw const FormatException('Rolling summary must cite its accepted turn');
          }
        case WorldEventKind.initializeCharacter:
          final character = CharacterState.fromJson(event.data);
          final profile = await profileFor(character.actorId);
          final scenario = definition!;
          final evidence = 'scenario:${scenario.id}:${scenario.revision}:${profile.id}';
          final expected = CharacterState.initial(profile, revision, previous.minute, evidence);
          if (!initialized.add(character.actorId) ||
              canonicalJson(expected.toJson()) != canonicalJson(character.toJson())) {
            throw const FormatException('Character initialization does not match scenario');
          }
        case WorldEventKind.recordKnowledge:
          final record = KnowledgeRecord.fromJson(event.data);
          if (record.origin != KnowledgeOrigin.authored) break;
          final profile = await profileFor(record.holderId);
          final scenario = definition!;
          final evidence = 'scenario:${scenario.id}:${scenario.revision}:${profile.id}';
          final claims = record.isSecret ? profile.secrets : profile.knowledge;
          final label = record.isSecret ? 'secret' : 'knowledge';
          final permitted = <String, String>{
            for (var i = 0; i < claims.length; i++) '$evidence:$label:$i': claims[i],
          };
          if (!initialized.contains(record.holderId) || record.source != evidence ||
              permitted[record.id] != record.claim || record.confidence != 90) {
            throw const FormatException('Authored belief does not match scenario');
          }
        case WorldEventKind.setRelationship:
          // The old score-only event remains readable for historical replay
          // but cannot mint new romantic state or bypass the managed graph.
          final edge = RelationshipState.fromJson(event.data);
          if (edge.social != null || (edge.dimensions['attraction'] ?? 0) != 0 ||
              previous.relationships[edge.key]?.social != null) {
            throw const FormatException('Managed relationship requires validated interaction');
          }
        case WorldEventKind.socialInteraction:
          final interaction = SocialInteraction.fromJson(event.data);
          await profileFor(interaction.from == 'player' ? interaction.to : interaction.from);
          final policy = SocialPolicyResolver(definition!).forPair(interaction.from, interaction.to);
          if (interaction.revision != revision ||
              interaction.evidenceId != 'turn:${turn.requestId}' ||
              canonicalJson(interaction.policy.toJson()) != canonicalJson(policy.toJson())) {
            throw const FormatException('Relationship event does not match scenario or turn evidence');
          }
          if (interaction.from == 'player') {
            final expected = switch (interaction.signal) {
              SocialSignal.expressInterest => SocialGesture.expressInterest,
              SocialSignal.declineInterest => SocialGesture.declineInterest,
              SocialSignal.reopenInterest => SocialGesture.reopenInterest,
              _ => null,
            };
            if (expected != null && (turn.playerAction?.socialGesture != expected ||
                turn.playerAction?.targetActorId != interaction.to)) {
              throw const FormatException('Player romantic stance requires explicit player choice');
            }
          }
        case WorldEventKind.setCharacterActivity:
        case WorldEventKind.characterSignal:
        case WorldEventKind.updateCharacterGoal:
          if (event.data['revision'] != revision) {
            throw const FormatException('Character event revision does not match turn');
          }
        default:
          break;
      }
    }
  }

  /// Recompute the complete local prefix from the immutable scenario and
  /// typed action. Shape checks alone would allow a caller to omit a due job,
  /// fabricate a consequence, or alter the fairness cursor. Historical replay
  /// still uses stored events; it never executes a newer simulation engine.
  Future<void> _validateLocalTurn(DatabaseExecutor tx,
      Map<String, Object?> row, WorldState previous, TurnCommit turn, int revision) async {
    bool reserved(WorldEvent event) =>
        event.kind == WorldEventKind.setSimulation ||
        event.kind == WorldEventKind.setNarrative ||
        event.kind == WorldEventKind.setRpg ||
        (event.kind == WorldEventKind.setRandomState && previous.rpg != null) ||
        (event.kind == WorldEventKind.schedule && event.data['kind'] == 'world.timed.v1') ||
        (event.kind == WorldEventKind.resolveScheduled &&
          previous.scheduled[event.data['id']]?.kind == 'world.timed.v1') ||
        (const {WorldEventKind.recordKnowledge, WorldEventKind.shareKnowledge}
            .contains(event.kind) && (event.data['id'] as String).startsWith('world:'));
    final action = turn.playerAction;
    final rows = await tx.query('scenario_revisions',
      where: 'scenario_id = ? AND revision = ?',
      whereArgs: [row['scenario_id'], row['scenario_revision']]);
    final scenario = ScenarioDefinition.fromJson(
      decodeObject(rows.single['definition_json'] as String));
    if (action == null) {
      // Keep trusted pre-M3 storage and memory-curation commands compatible,
      // but reserve scheduler/director/RPG envelopes for typed turns.
      if (turn.events.any(reserved)) {
        throw const FormatException('World planning requires a typed player action');
      }
      if (scenario.source['experience'] != null ||
          RpgDefinition.fromScenario(scenario) != null || previous.rpg != null) {
        // New authored rules cannot be bypassed using the legacy raw event
        // API, even before the first RPG checkpoint. Local memory curation
        // remains available and cannot change rolls, costs or prerequisites.
        for (final event in turn.events) {
          if (event.kind == WorldEventKind.changeMemoryStatus) continue;
          if (event.kind == WorldEventKind.recordMemory &&
              MemoryRecord.fromJson(event.data).origin == MemoryOrigin.curated) {
            continue;
          }
          throw const FormatException('Experience rules require a typed player action');
        }
      }
      return;
    }
    LocalTurnPlan plan({bool arrived = false}) => const LocalTurnPlanner().plan(
      scenario: scenario, before: previous, action: action, revision: revision,
      requestId: turn.requestId, simulationRulesVersion: turn.simulationRulesVersion,
      narrativeArrival: arrived);
    bool matches(LocalTurnPlan expected) =>
        turn.events.length >= expected.events.length &&
        canonicalJson(expected.events.map((event) => event.toJson()).toList()) ==
        canonicalJson(turn.events.take(expected.events.length).map((event) => event.toJson()).toList());
    var expected = plan();
    if (!matches(expected)) {
      // Recompute the entire allowed arrival plan, never an arbitrary patch.
      if (NarrativeTravel.candidate(scenario, expected.state, action,
          turn.simulationRulesVersion) == null) {
        throw const FormatException('Turn events do not match the local world plan');
      }
      expected = plan(arrived: true);
      if (!matches(expected)) {
        throw const FormatException('Turn events do not match the local world plan');
      }
    }
    final count = expected.events.length;
    if (action.arcChoice != null && turn.events.length != count) {
      throw const FormatException('Arc preference cannot mutate world state');
    }
    // A completed narration may add scoped evidence, never retroactive world
    // effects or a fabricated scheduler observation after narrative planning.
    for (final event in turn.events.skip(count)) {
      if (previous.mode == ExperienceMode.character &&
          event.kind == WorldEventKind.socialInteraction) {
        // Direct player conversation already belongs to the required prefix.
        // Character mode never accepts a separate NPC social extraction.
        throw const FormatException('Character mode cannot append social encounters');
      }
      if (!const {WorldEventKind.recordKnowledge, WorldEventKind.recordMemory,
        WorldEventKind.socialInteraction}.contains(event.kind) || reserved(event)) {
        throw const FormatException('Unexpected event after narrative planning');
      }
    }
  }

  Future<CommitReceipt> _commit(DatabaseExecutor tx, TurnCommit turn) async {
        final row = await _row(tx, turn.timelineId);
        final encoded = canonicalJson(turn.toJson());
        final duplicate = await tx.query('turns',
          where: 'timeline_id = ? AND request_id = ?',
          whereArgs: [turn.timelineId, turn.requestId],
        );
        if (duplicate.isNotEmpty) {
          final previous = duplicate.single;
          if (previous['turn_json'] != encoded) throw RequestConflict(turn.requestId);
          final revision = previous['revision'] as int;
          return CommitReceipt(revision: revision,
            state: await _loadAt(tx, row, revision), alreadyCommitted: true);
        }

        final current = row['head_revision'] as int;
        if (current != turn.expectedRevision) {
          throw RevisionConflict(turn.expectedRevision, current);
        }
        if (current >= 0x7fffffff) throw StateError('Revision limit reached');
        final revision = current + 1;
        final previous = _snapshot(row, 'head_json');
        await _validateCharacterAndMemoryEvents(tx, row, previous, turn, revision);
        await _validateLocalTurn(tx, row, previous, turn, revision);
        final state = reduceWorld(previous, turn.events);

        await tx.insert('turns', {
          'timeline_id': turn.timelineId, 'revision': revision,
          'request_id': turn.requestId, 'turn_json': encoded,
        });
        final updated = await tx.update('timelines', {
          'head_revision': revision, 'head_json': canonicalJson(state.toJson()),
           'activity_order': await _nextActivity(tx),
        }, where: 'id = ? AND head_revision = ?',
          whereArgs: [turn.timelineId, current]);
        if (updated != 1) throw RevisionConflict(current, current + 1);
        // Any exception above rolls back BOTH ledger and projection.
        return CommitReceipt(revision: revision, state: state, alreadyCommitted: false);
  }

  @override
  Future<CommitReceipt> commit(TurnCommit turn) => _db.transaction((tx) async {
    // Low-level M1 callers cannot bypass a staged request's ownership.
    final active = await tx.query('turn_requests',
      where: "status = 'pending' AND (source_id = ? OR target_id = ?)",
      whereArgs: [turn.timelineId, turn.timelineId]);
    if (active.isNotEmpty) throw const TurnBusy();
    return _commit(tx, turn);
  });

  JournalEntry _journalEntry(Map<String, Object?> row) {
    final intent = TurnIntent.fromJson(decodeObject(row['intent_json'] as String));
    if (intent.requestId != row['request_id'] || intent.sourceId != row['source_id'] ||
        intent.targetId != row['target_id']) {
      throw StateError('Invalid request journal envelope');
    }
    return JournalEntry(intent: intent,
      status: TurnStatus.values.byName(row['status'] as String),
      attempt: row['attempt'] as int,
      failureCode: row['failure_code'] as String?,
      committedRevision: row['committed_revision'] as int?);
  }

  Future<JournalEntry?> _lookup(DatabaseExecutor tx, String requestId) async {
    final rows = await tx.query('turn_requests',
      where: 'request_id = ?', whereArgs: [requestId]);
    return rows.isEmpty ? null : _journalEntry(rows.single);
  }

  @override
  Future<JournalEntry?> lookup(String requestId) => _lookup(_db, requestId);

  @override
  Future<List<JournalEntry>> recentRequests(String sourceId, {int limit = 20}) async {
    requireText(sourceId, 'source timeline ID');
    if (limit < 1 || limit > 100) throw RangeError.range(limit, 1, 100, 'limit');
    return List.unmodifiable((await _db.query('turn_requests',
      where: 'source_id = ?', whereArgs: [sourceId],
      orderBy: 'rowid DESC', limit: limit)).map(_journalEntry));
  }

  @override
  Future<List<JournalEntry>> pending() async => List.unmodifiable(
    (await _db.query('turn_requests', where: "status = 'pending'",
      orderBy: 'request_id')).map(_journalEntry),
  );

  @override
  Future<JournalEntry> stage(TurnIntent intent, {bool retry = false}) =>
      _db.transaction((tx) async {
        final encoded = canonicalJson(intent.toJson());
        final existing = await _lookup(tx, intent.requestId);
        if (existing != null) {
          if (canonicalJson(existing.intent.toJson()) != encoded) {
            throw RequestConflict(intent.requestId);
          }
          if (existing.status == TurnStatus.committed) return existing;
          if (existing.status == TurnStatus.pending) throw const TurnBusy();
          if (!retry) throw TurnNotRetryable(existing.status);
        }
        final source = await _row(tx, intent.sourceId);
        final current = source['head_revision'] as int;
        if (current != intent.expectedHead) {
          throw RevisionConflict(intent.expectedHead, current);
        }
        _checkRevision(source, intent.baseRevision);
        if (intent.branchId != null) {
          final target = await tx.query('timelines',
            where: 'id = ?', whereArgs: [intent.targetId]);
          if (target.isNotEmpty) throw StateError('Branch ID already exists');
        }
        final active = await tx.query('turn_requests',
          where: "status = 'pending' AND (source_id IN (?, ?) OR target_id IN (?, ?))",
          whereArgs: [intent.sourceId, intent.targetId, intent.sourceId, intent.targetId]);
        if (active.isNotEmpty) throw const TurnBusy();
        if (existing == null) {
          await tx.insert('turn_requests', {
            'request_id': intent.requestId, 'source_id': intent.sourceId,
            'target_id': intent.targetId, 'intent_json': encoded,
            'status': TurnStatus.pending.name, 'attempt': 1,
          });
        } else {
          await tx.update('turn_requests', {
            'status': TurnStatus.pending.name, 'attempt': existing.attempt + 1,
            'failure_code': null,
          }, where: 'request_id = ?', whereArgs: [intent.requestId]);
        }
        return (await _lookup(tx, intent.requestId))!;
      });

  @override
  Future<JournalEntry> finishFailure(String requestId, int attempt,
      TurnStatus status, String failureCode) => _db.transaction((tx) async {
    if (status != TurnStatus.failed && status != TurnStatus.cancelled) {
      throw ArgumentError('Invalid failure transition');
    }
    // Persist only application-owned diagnostic codes, not provider text.
    if (!RegExp(r'^[A-Za-z0-9_.-]{1,80}$').hasMatch(failureCode)) {
      throw ArgumentError('Invalid failure code');
    }
    final entry = await _lookup(tx, requestId);
    if (entry == null) throw StateError('Request not staged');
    if (entry.attempt != attempt) throw const TurnBusy();
    if (entry.status != TurnStatus.pending) return entry;
    await tx.update('turn_requests', {
      'status': status.name, 'failure_code': failureCode,
    }, where: 'request_id = ? AND attempt = ? AND status = ?',
       whereArgs: [requestId, attempt, TurnStatus.pending.name]);
    return (await _lookup(tx, requestId))!;
  });

  @override
  Future<int> recoverInterrupted() => _db.transaction((tx) async {
    return tx.update('turn_requests', {
      'status': TurnStatus.interrupted.name, 'failure_code': 'processInterrupted',
    }, where: "status = 'pending'");
  });

  Future<TurnOutcome> _outcome(DatabaseExecutor tx, JournalEntry entry) async {
    if (entry.status != TurnStatus.committed || entry.committedRevision == null) {
      throw StateError('Request is not committed');
    }
    final row = await _row(tx, entry.intent.targetId);
    final turns = await tx.query('turns',
      where: 'timeline_id = ? AND request_id = ? AND revision = ?',
      whereArgs: [entry.intent.targetId, entry.intent.requestId, entry.committedRevision]);
    if (turns.length != 1) throw StateError('Committed request has no turn');
    final turn = _decodeTurn(turns.single);
    return TurnOutcome(turn: turn,
      state: await _loadAt(tx, row, entry.committedRevision!), alreadyCommitted: true);
  }

  @override
  Future<TurnOutcome> committedOutcome(JournalEntry entry) =>
      _db.transaction((tx) async {
        final current = await _lookup(tx, entry.intent.requestId);
        if (current == null ||
            canonicalJson(current.intent.toJson()) != canonicalJson(entry.intent.toJson())) {
          throw RequestConflict(entry.intent.requestId);
        }
        return _outcome(tx, current);
      });

  @override
  Future<TurnOutcome> finalize(JournalEntry entry, TurnCommit turn,
      {required void Function() checkCancellation}) => _db.transaction((tx) async {
    final intent = entry.intent;
    final current = await _lookup(tx, intent.requestId);
    if (current == null ||
        canonicalJson(current.intent.toJson()) != canonicalJson(intent.toJson())) {
      throw RequestConflict(intent.requestId);
    }
    if (turn.timelineId != intent.targetId || turn.requestId != intent.requestId ||
        turn.expectedRevision != intent.baseRevision ||
        turn.action != intent.action.text ||
        turn.simulationRulesVersion != intent.simulationRulesVersion ||
        canonicalJson(turn.playerAction?.toJson()) != canonicalJson(intent.action.toJson())) {
      throw RequestConflict(intent.requestId);
    }
    if (current.status == TurnStatus.committed) {
      final prior = await _outcome(tx, current);
      if (canonicalJson(prior.turn.toJson()) != canonicalJson(turn.toJson())) {
        throw RequestConflict(intent.requestId);
      }
      return prior;
    }
    if (current.status != TurnStatus.pending || current.attempt != entry.attempt) {
      throw const TurnBusy();
    }
    checkCancellation();
    final source = await _row(tx, intent.sourceId);
    final sourceHead = source['head_revision'] as int;
    if (sourceHead != intent.expectedHead) {
      throw RevisionConflict(intent.expectedHead, sourceHead);
    }
    // Regeneration and edits publish their new branch only in this transaction.
    if (intent.branchId != null) {
      final state = await _loadAt(tx, source, intent.baseRevision);
      checkCancellation();
      await _insertTimeline(tx, id: intent.targetId,
        adventureId: source['adventure_id'] as String, parentId: intent.sourceId,
        revision: intent.baseRevision, state: state);
    }
    final receipt = await _commit(tx, turn);
    final updated = await tx.update('turn_requests', {
      'status': TurnStatus.committed.name, 'committed_revision': receipt.revision,
      'failure_code': null,
    }, where: 'request_id = ? AND status = ? AND attempt = ?',
       whereArgs: [intent.requestId, TurnStatus.pending.name, entry.attempt]);
    if (updated != 1) throw const TurnBusy();
    // Last cancellation observation before SQLite commits. Once commit begins,
    // the accepted turn wins; the UI must not report it as cancelled.
    checkCancellation();
    return TurnOutcome(turn: turn, state: receipt.state,
      alreadyCommitted: receipt.alreadyCommitted);
  });
}
