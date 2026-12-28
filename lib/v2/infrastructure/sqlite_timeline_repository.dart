import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../application/timeline_repository.dart';
import '../domain/json_value.dart';
import '../domain/scenario_definition.dart';
import '../domain/world_event.dart';
import '../domain/world_state.dart';

/// V2-only storage. Never opens, upgrades or deletes the legacy storyloom.db.
/// All writes use one transaction and a compare-and-set head revision.
final class SqliteTimelineRepository implements TimelineRepository {
  SqliteTimelineRepository._(this._db);

  static const databaseName = 'storyloom_v2.db';
  static const databaseVersion = 1;
  final Database _db;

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
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          throw StateError('No migration from $oldVersion to $newVersion');
        },
        onDowngrade: (db, oldVersion, newVersion) async {
          throw StateError('Database downgrade is not supported');
        },
      ),
    );
    return SqliteTimelineRepository._(db);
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
      await _insertTimeline(tx, id: timelineId, adventureId: timelineId,
        parentId: null, revision: 0, state: state);
      return _head(await _row(tx, timelineId));
    });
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
    });
  }

  Future<Map<String, Object?>> _row(DatabaseExecutor db, String id) async {
    final rows = await db.query('timelines', where: 'id = ?', whereArgs: [id]);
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

  TimelineHead _head(Map<String, Object?> row) => TimelineHead(
    id: row['id'] as String,
    adventureId: row['adventure_id'] as String,
    parentId: row['parent_id'] as String?,
    forkRevision: row['fork_revision'] as int,
    revision: row['head_revision'] as int,
    state: _snapshot(row, 'head_json'),
  );

  @override
  Future<TimelineHead> head(String timelineId) async =>
      _head(await _row(_db, timelineId));

  @override
  Future<List<TimelineHead>> list() async => List.unmodifiable(
    (await _db.query('timelines', orderBy: 'adventure_id, id')).map(_head),
  );

  @override
  Future<ScenarioDefinition> scenarioFor(String timelineId) =>
      _db.transaction((tx) async {
        final timeline = await _row(tx, timelineId);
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
    DatabaseExecutor db, Map<String, Object?> row,
  ) async {
    final parentId = row['parent_id'] as String?;
    if (parentId == null) throw StateError('Missing timeline ancestor');
    final parent = await _row(db, parentId);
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
  Future<List<TurnCommit>> history(String timelineId, {int? throughRevision}) =>
      _db.transaction((tx) async {
        var row = await _row(tx, timelineId);
        var through = throughRevision ?? (row['head_revision'] as int);
        _checkRevision(row, through);
        final segments = <List<TurnCommit>>[];
        final visited = <String>{};
        while (true) {
          if (!visited.add(row['id'] as String)) throw StateError('Timeline ancestry cycle');
          final base = row['fork_revision'] as int;
          if (through > base) {
            final turns = (await _localTurns(tx, row, through)).map(_decodeTurn).toList();
            var next = base;
            for (final turn in turns) {
              if (turn.expectedRevision != next++) throw StateError('Gap in turn ledger');
            }
            if (next != through) throw StateError('Missing turn history');
            segments.add(turns);
          }
          if (row['parent_id'] == null) break;
          if (through > base) through = base;
          row = await _parent(tx, row);
          _checkRevision(row, through);
        }
        return List.unmodifiable(segments.reversed.expand((turns) => turns));
      });

  @override
  Future<CommitReceipt> commit(TurnCommit turn) =>
      _db.transaction((tx) async {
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
        final state = reduceWorld(_snapshot(row, 'head_json'), turn.events);
        final revision = current + 1;

        await tx.insert('turns', {
          'timeline_id': turn.timelineId, 'revision': revision,
          'request_id': turn.requestId, 'turn_json': encoded,
        });
        final updated = await tx.update('timelines', {
          'head_revision': revision, 'head_json': canonicalJson(state.toJson()),
        }, where: 'id = ? AND head_revision = ?',
          whereArgs: [turn.timelineId, current]);
        if (updated != 1) throw RevisionConflict(current, current + 1);
        // Any exception above rolls back BOTH ledger and projection.
        return CommitReceipt(revision: revision, state: state, alreadyCommitted: false);
      });
}
