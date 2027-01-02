import 'dart:isolate';
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';

import '../application/adventure_backup_store.dart';
import '../domain/adventure_backup.dart';
import '../domain/json_value.dart';
import '../domain/scenario_assets.dart';
import '../domain/scenario_package.dart';
import '../domain/scenario_validation.dart';
import 'built_in_scenario_catalog.dart';

/// Shares the active v2 connection without owning it. A restore writes only
/// immutable scenario/artwork rows and a new timeline namespace. It never
/// imports journals, secrets, provider settings or unaccepted operations.
final class SqliteAdventureBackupStore implements AdventureBackupStore {
  SqliteAdventureBackupStore(this._db);

  final Database _db;

  @override
  Future<AdventureBackup> exportAdventure(String timelineId) async {
    backupId(timelineId);
    final rows = await _db.transaction((tx) async {
      final selection = await tx.query('timelines',
        columns: ['adventure_id', 'scenario_id', 'scenario_revision'],
        where: 'id = ?', whereArgs: [timelineId]);
      if (selection.isEmpty) {
        throw StateError('Adventure not found.');
      }
      final selected = selection.single;
      final adventureId = selected['adventure_id'] as String;
      final scenarioId = selected['scenario_id'] as String;
      final scenarioRevision = selected['scenario_revision'] as int;
      final timelineSize = (await tx.rawQuery('''
SELECT COUNT(*) AS count,
  COALESCE(SUM(LENGTH(CAST(base_json AS BLOB)) + LENGTH(CAST(head_json AS BLOB))), 0) AS bytes
FROM timelines WHERE adventure_id = ?
''', [adventureId])).single;
      final turnSize = (await tx.rawQuery('''
SELECT COUNT(*) AS count, COALESCE(SUM(LENGTH(CAST(t.turn_json AS BLOB))), 0) AS bytes
FROM turns t JOIN timelines b ON b.id = t.timeline_id WHERE b.adventure_id = ?
''', [adventureId])).single;
      final definitions = await tx.rawQuery('''
SELECT LENGTH(CAST(definition_json AS BLOB)) AS bytes
FROM scenario_revisions WHERE scenario_id = ? AND revision = ?
''', [scenarioId, scenarioRevision]);
      final assetSize = (await tx.rawQuery('''
SELECT COUNT(*) AS count, COALESCE(SUM(LENGTH(a.data)), 0) AS bytes
FROM scenario_revision_assets r JOIN scenario_assets a
  ON r.scenario_id = a.scenario_id AND r.asset_id = a.asset_id
WHERE r.scenario_id = ? AND r.revision = ?
''', [scenarioId, scenarioRevision])).single;
      if (definitions.length != 1 ||
          (timelineSize['count'] as int) > AdventureBackupLimits.maxTimelines ||
          (turnSize['count'] as int) > AdventureBackupLimits.maxTurns ||
          (definitions.single['bytes'] as int) > ScenarioValidator.maxDocumentBytes ||
          (assetSize['count'] as int) > ScenarioPackage.maxAssets ||
          (assetSize['bytes'] as int) > ScenarioPackage.maxAssetBytes ||
          (timelineSize['bytes'] as int) + (turnSize['bytes'] as int) +
              (definitions.single['bytes'] as int) + ((assetSize['bytes'] as int) * 4 + 2) ~/ 3 >
              AdventureBackupLimits.maxBytes) {
        throw const FormatException('Adventure exceeds the portable backup limits.');
      }
      final branches = await tx.query('timelines',
        where: 'adventure_id = ?', whereArgs: [adventureId], orderBy: 'id');
      if (branches.any((branch) => branch['scenario_id'] != scenarioId ||
          branch['scenario_revision'] != scenarioRevision)) {
        throw const FormatException('Adventure branches have different scenario revisions.');
      }
      final definition = (await tx.query('scenario_revisions', columns: ['definition_json'],
        where: 'scenario_id = ? AND revision = ?', whereArgs: [scenarioId, scenarioRevision]))
        .single['definition_json'] as String;
      final turns = await tx.rawQuery('''
SELECT t.timeline_id, t.revision, t.request_id, t.turn_json
FROM turns t JOIN timelines b ON b.id = t.timeline_id
WHERE b.adventure_id = ? ORDER BY t.timeline_id, t.revision
''', [adventureId]);
      final assets = await tx.rawQuery('''
SELECT a.asset_id, a.mime_type, a.data FROM scenario_assets a
JOIN scenario_revision_assets r ON r.scenario_id = a.scenario_id AND r.asset_id = a.asset_id
WHERE r.scenario_id = ? AND r.revision = ? ORDER BY a.asset_id
''', [scenarioId, scenarioRevision]);
      final notes = await tx.query('chat_notes', columns: ['note'],
        where: 'adventure_id = ?', whereArgs: [adventureId]);
      return _ExportRows(adventureId, timelineId, definition, branches, turns, assets,
        notes.isEmpty ? null : notes.single['note'] as String);
    }, exclusive: false);
    // The transaction has ended before parsing/replay begins. The worker
    // captures plain data only, never a connection or live repository.
    return _decodeOutsideTransaction(rows);
  }

  @override
  Future<AdventureRestoreReceipt> restore(AdventureBackup backup,
      {required String newAdventureId}) async {
    if (!RegExp(r'^[A-Za-z0-9][A-Za-z0-9._:-]{0,111}$').hasMatch(newAdventureId)) {
      throw const FormatException('Invalid restore destination identity.');
    }
    // AdventureBackup can only be constructed after full bounded validation.
    // Its models/collections are immutable, so no replay is needed while the
    // write lock is held. Serialize large ledgers outside the UI isolate too.
    final prepared = await _prepareOutsideTransaction(backup, newAdventureId);
    final definition = backup.scenario.scenario;
    final builtIn = BuiltInScenarioCatalog.matches(definition);
    if (definition.id.startsWith('legacy:') && !builtIn) {
      throw const AdventureBackupConflict(AdventureBackupConflictKind.scenario);
    }
    return _db.transaction((tx) async {
      final targets = prepared.ids.values.toList();
      final placeholders = List.filled(targets.length, '?').join(',');
      final existingTimelines = await tx.rawQuery(
        'SELECT id FROM timelines WHERE id IN ($placeholders) LIMIT 1', targets);
      final reservedTargets = await tx.rawQuery(
        "SELECT target_id FROM turn_requests WHERE status = 'pending' AND target_id IN ($placeholders) LIMIT 1",
        targets);
      if (existingTimelines.isNotEmpty || reservedTargets.isNotEmpty) {
        throw const AdventureBackupConflict(AdventureBackupConflictKind.namespace);
      }
      final scenarioRows = await tx.query('scenario_revisions', columns: ['definition_json'],
        where: 'scenario_id = ? AND revision = ?', whereArgs: [definition.id, definition.revision]);
      if (scenarioRows.isNotEmpty && scenarioRows.single['definition_json'] != prepared.definition) {
        throw const AdventureBackupConflict(AdventureBackupConflictKind.scenario);
      }
      final existingLinks = await tx.query('scenario_revision_assets', columns: ['asset_id'],
        where: 'scenario_id = ? AND revision = ?', whereArgs: [definition.id, definition.revision]);
      final linkedIds = existingLinks.map((row) => row['asset_id'] as String).toSet();
      final assetIds = backup.scenario.assets.map((asset) => asset.id).toSet();
      if (linkedIds.any((id) => !assetIds.contains(id))) {
        throw const AdventureBackupConflict(AdventureBackupConflictKind.asset);
      }
      final missingAssets = <ScenarioAsset>[];
      for (final asset in backup.scenario.assets) {
        final existing = await tx.query('scenario_assets', columns: ['mime_type', 'data'],
          where: 'scenario_id = ? AND asset_id = ?', whereArgs: [definition.id, asset.id]);
        if (existing.isEmpty) {
          missingAssets.add(asset);
        } else if (existing.single['mime_type'] != asset.mimeType ||
            !_sameBytes(existing.single['data'] as List<int>, asset.bytes)) {
          throw const AdventureBackupConflict(AdventureBackupConflictKind.asset);
        }
      }
      // All logical conflicts were checked before any write. SQLite also
      // rolls back every row if an insertion/disk failure occurs afterwards.
      if (scenarioRows.isEmpty) {
        await tx.insert('scenario_revisions', {
          'scenario_id': definition.id, 'revision': definition.revision,
          'definition_json': prepared.definition,
        });
      }
      final catalogRows = await tx.query('scenario_catalog', columns: ['latest_revision'],
        where: 'scenario_id = ?', whereArgs: [definition.id]);
      if (catalogRows.isEmpty) {
        await tx.insert('scenario_catalog', {
          'scenario_id': definition.id, 'latest_revision': definition.revision,
          'origin': builtIn ? 'builtIn' : 'imported',
        });
      } else if ((catalogRows.single['latest_revision'] as int) < definition.revision) {
        await tx.update('scenario_catalog', {'latest_revision': definition.revision},
          where: 'scenario_id = ?', whereArgs: [definition.id]);
      }
      final batch = tx.batch();
      for (final asset in missingAssets) {
        batch.insert('scenario_assets', {
          'scenario_id': definition.id, 'asset_id': asset.id,
          'mime_type': asset.mimeType, 'data': Uint8List.fromList(asset.bytes),
        });
      }
      for (final id in assetIds.difference(linkedIds)) {
        batch.insert('scenario_revision_assets', {
          'scenario_id': definition.id, 'revision': definition.revision, 'asset_id': id,
        });
      }
      for (final branch in prepared.timelines) {
        batch.insert('timelines', branch);
      }
      for (final turn in prepared.turns) {
        batch.insert('turns', turn);
      }
      await batch.commit(noResult: true);
      if (backup.storyNote != null) {
        await tx.insert('chat_notes', {'adventure_id': newAdventureId, 'note': backup.storyNote});
      }
      // The exported selection, not arbitrary branch insertion order, is
      // the active chat when the portable adventure is restored.
      final activity = (await tx.rawQuery(
        'SELECT COALESCE(MAX(activity_order), 0) + 1 AS next_activity FROM timelines')).single;
      await tx.update('timelines', {'activity_order': activity['next_activity']},
        where: 'id = ?', whereArgs: [prepared.ids[backup.selectedTimelineId]!]);
      return AdventureRestoreReceipt(adventureId: newAdventureId,
        selectedTimelineId: prepared.ids[backup.selectedTimelineId]!,
        timelineIds: prepared.ids, turnCount: backup.turnCount);
    });
  }
}

bool _sameBytes(List<int> first, List<int> second) {
  if (first.length != second.length) {
    return false;
  }
  for (var i = 0; i < first.length; i++) {
    if (first[i] != second[i]) {
      return false;
    }
  }
  return true;
}

final class _ExportRows {
  const _ExportRows(this.adventureId, this.selectedId, this.definition,
    this.timelines, this.turns, this.assets, this.storyNote);
  final String adventureId, selectedId, definition;
  final String? storyNote;
  final List<Map<String, Object?>> timelines, turns, assets;
}

Future<AdventureBackup> _decodeOutsideTransaction(_ExportRows rows) =>
    Isolate.run(() => _decodeRows(rows));

Object? _decodeJson(String text) => parseBoundedJson(text,
  maxBytes: AdventureBackupLimits.maxBytes, maxDepth: AdventureBackupLimits.maxDepth,
  maxNodes: AdventureBackupLimits.maxNodes);

AdventureBackup _decodeRows(_ExportRows rows) {
  final turns = <String, List<Object?>>{};
  for (final row in rows.turns) {
    final raw = _decodeJson(row['turn_json'] as String);
    if (raw is! Map || raw['timelineId'] != row['timeline_id'] ||
        raw['requestId'] != row['request_id'] || raw['expectedRevision'] is! int ||
        (raw['expectedRevision'] as int) + 1 != row['revision']) {
      throw const FormatException('Stored turn identity differs from its ledger row.');
    }
    (turns[row['timeline_id'] as String] ??= []).add(raw);
  }
  return AdventureBackup.fromJson({
    'format': AdventureBackup.format,
    'version': AdventureBackup.formatVersion,
    'adventureId': rows.adventureId,
    'selectedTimelineId': rows.selectedId,
    if (rows.storyNote != null) 'storyNote': rows.storyNote,
    'scenario': {
      'format': ScenarioPackage.format,
      'version': ScenarioPackage.formatVersion,
      'scenario': _decodeJson(rows.definition),
      'assets': rows.assets.map((row) => ScenarioAsset(id: row['asset_id'] as String,
        mimeType: row['mime_type'] as String, bytes: row['data'] as List<int>).toJson()).toList(),
    },
    'timelines': rows.timelines.map((row) => {
      'id': row['id'], 'parentId': row['parent_id'],
      'forkRevision': row['fork_revision'], 'headRevision': row['head_revision'],
      'base': _decodeJson(row['base_json'] as String),
      'head': _decodeJson(row['head_json'] as String),
      'turns': turns[row['id']] ?? const [],
    }).toList(),
  });
}

final class _RestoreRows {
  const _RestoreRows(this.ids, this.definition, this.timelines, this.turns);
  final Map<String, String> ids;
  final String definition;
  final List<Map<String, Object?>> timelines, turns;
}

Future<_RestoreRows> _prepareOutsideTransaction(AdventureBackup backup, String id) =>
    Isolate.run(() => _prepareRows(backup, id));

_RestoreRows _prepareRows(AdventureBackup backup, String newId) {
  final ids = <String, String>{backup.adventureId: newId};
  var index = 0;
  for (final branch in backup.timelines) {
    if (branch.id != backup.adventureId) {
      ids[branch.id] = '$newId-branch-${(++index).toString().padLeft(3, '0')}';
    }
  }
  final byId = {for (final branch in backup.timelines) branch.id: branch};
  final children = <String, List<AdventureBackupTimeline>>{};
  for (final branch in backup.timelines) {
    final parent = branch.parentId;
    if (parent != null) {
      (children[parent] ??= []).add(branch);
    }
  }
  final ordered = [byId[backup.adventureId]!];
  for (var i = 0; i < ordered.length; i++) {
    ordered.addAll(children[ordered[i].id] ?? const []);
  }
  final definition = backup.scenario.scenario;
  final branches = <Map<String, Object?>>[];
  final turns = <Map<String, Object?>>[];
  for (final branch in ordered) {
    branches.add({
      'id': ids[branch.id], 'adventure_id': newId, 'parent_id': ids[branch.parentId],
      'scenario_id': definition.id, 'scenario_revision': definition.revision,
      'fork_revision': branch.forkRevision, 'head_revision': branch.headRevision,
      'base_json': canonicalJson(branch.base.toJson()),
      'head_json': canonicalJson(branch.head.toJson()),
    });
    for (final turn in branch.turns) {
      final json = {...turn.toJson(), 'timelineId': ids[branch.id]};
      turns.add({
        'timeline_id': ids[branch.id], 'revision': turn.expectedRevision + 1,
        'request_id': turn.requestId, 'turn_json': canonicalJson(json),
      });
    }
  }
  return _RestoreRows(Map.unmodifiable(ids), canonicalJson(definition.toJson()), branches, turns);
}
