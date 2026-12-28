import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';

import '../application/scenario_catalog.dart';
import '../domain/json_value.dart';
import '../domain/scenario_assets.dart';
import '../domain/scenario_definition.dart';
import '../domain/scenario_draft.dart';
import '../domain/scenario_package.dart';
import '../domain/scenario_validation.dart';
import 'built_in_scenario_catalog.dart';

/// Shares the v2 database connection and immutable definition table with the
/// timeline repository. This object does not own or close that connection.
final class SqliteScenarioCatalog
    implements ScenarioCatalog, ScenarioDraftStore {
  SqliteScenarioCatalog(this._db);

  final Database _db;
  static const _validator = ScenarioValidator();

  static Future<void> createSchema(DatabaseExecutor db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS scenario_catalog (
  scenario_id TEXT PRIMARY KEY NOT NULL,
  latest_revision INTEGER NOT NULL CHECK (latest_revision >= 1),
  origin TEXT NOT NULL CHECK (origin IN ('builtIn','authored','imported')),
  FOREIGN KEY (scenario_id, latest_revision)
    REFERENCES scenario_revisions(scenario_id, revision) ON DELETE RESTRICT
)
''');
    await db.execute('''
INSERT OR IGNORE INTO scenario_catalog (scenario_id, latest_revision, origin)
SELECT scenario_id, MAX(revision), 'authored'
FROM scenario_revisions GROUP BY scenario_id
''');
    await db.execute('''
CREATE TABLE IF NOT EXISTS scenario_assets (
  scenario_id TEXT NOT NULL,
  asset_id TEXT NOT NULL,
  mime_type TEXT NOT NULL,
  data BLOB NOT NULL,
  PRIMARY KEY (scenario_id, asset_id)
)
''');
    await db.execute('''
CREATE TABLE IF NOT EXISTS scenario_revision_assets (
  scenario_id TEXT NOT NULL,
  revision INTEGER NOT NULL,
  asset_id TEXT NOT NULL,
  PRIMARY KEY (scenario_id, revision, asset_id),
  FOREIGN KEY (scenario_id, asset_id)
    REFERENCES scenario_assets(scenario_id, asset_id) ON DELETE RESTRICT,
  FOREIGN KEY (scenario_id, revision)
    REFERENCES scenario_revisions(scenario_id, revision) ON DELETE RESTRICT
)
''');
    await db.execute('''
CREATE TABLE IF NOT EXISTS scenario_drafts (
  draft_id TEXT PRIMARY KEY NOT NULL,
  scenario_id TEXT NOT NULL,
  base_revision INTEGER NOT NULL CHECK (base_revision >= 0),
  version INTEGER NOT NULL CHECK (version >= 1),
  published_revision INTEGER,
  draft_json TEXT NOT NULL,
  CHECK (published_revision IS NULL OR published_revision = base_revision + 1)
)
''');
    await db.execute('''
CREATE TABLE IF NOT EXISTS scenario_draft_assets (
  draft_id TEXT NOT NULL REFERENCES scenario_drafts(draft_id) ON DELETE CASCADE,
  scenario_id TEXT NOT NULL,
  asset_id TEXT NOT NULL,
  PRIMARY KEY (draft_id, asset_id),
  FOREIGN KEY (scenario_id, asset_id)
    REFERENCES scenario_assets(scenario_id, asset_id) ON DELETE RESTRICT
)
''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS scenario_revision_asset_lookup ON scenario_revision_assets(scenario_id, asset_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS scenario_draft_asset_lookup ON scenario_draft_assets(scenario_id, asset_id)',
    );
  }

  /// Installs trusted legacy and rebuilt definitions atomically and idempotently.
  /// This never replaces an existing revision, even in the reserved namespace.
  Future<void> installBuiltIns() => _db.transaction((tx) async {
    for (final definition in BuiltInScenarioCatalog.allRevisions()) {
      final heads = await tx.query('scenario_catalog',
        columns: ['latest_revision'], where: 'scenario_id = ?',
        whereArgs: [definition.id]);
      final latest = heads.isEmpty ? 0 : heads.single['latest_revision'] as int;
      await _publish(
        tx,
        definition: definition,
        expectedLatestRevision: latest,
        origin: ScenarioOrigin.builtIn,
        assets: const [],
        allowHistoricalBuiltIn: true,
      );
    }
  });

  static bool _isBuiltIn(ScenarioDefinition definition) =>
      BuiltInScenarioCatalog.matches(definition);

  /// Existing TimelineRepository.create callers retain their validation
  /// contract. Registration adds metadata only; it never changes a definition.
  Future<void> registerTimelineScenario(
    DatabaseExecutor tx,
    ScenarioDefinition definition,
  ) async {
    final builtIn = _isBuiltIn(definition);
    if (definition.id.startsWith('legacy:') && !builtIn) {
      throw StateError(
        'Bundled scenario identities require the frozen definition',
      );
    }
    final rows = await tx.query(
      'scenario_catalog',
      where: 'scenario_id = ?',
      whereArgs: [definition.id],
    );
    if (rows.isEmpty) {
      await tx.insert('scenario_catalog', {
        'scenario_id': definition.id,
        'latest_revision': definition.revision,
        'origin': builtIn
            ? ScenarioOrigin.builtIn.name
            : ScenarioOrigin.authored.name,
      });
    } else if ((rows.single['latest_revision'] as int) < definition.revision) {
      await tx.update(
        'scenario_catalog',
        {'latest_revision': definition.revision},
        where: 'scenario_id = ?',
        whereArgs: [definition.id],
      );
    } else if (builtIn &&
        rows.single['latest_revision'] == definition.revision) {
      await tx.update(
        'scenario_catalog',
        {'origin': ScenarioOrigin.builtIn.name},
        where: 'scenario_id = ?',
        whereArgs: [definition.id],
      );
    }
  }

  Future<ScenarioDefinition> _get(
    DatabaseExecutor db,
    String id,
    int? revision,
  ) async {
    final rows = revision == null
        ? await db.rawQuery(
            '''
SELECT r.definition_json FROM scenario_catalog c
JOIN scenario_revisions r ON r.scenario_id = c.scenario_id AND r.revision = c.latest_revision
WHERE c.scenario_id = ?
''',
            [id],
          )
        : await db.query(
            'scenario_revisions',
            columns: ['definition_json'],
            where: 'scenario_id = ? AND revision = ?',
            whereArgs: [id, revision],
          );
    if (rows.isEmpty) throw StateError('Scenario revision not found');
    return ScenarioDefinition.fromJson(
      decodeObject(rows.single['definition_json'] as String),
    );
  }

  @override
  Future<ScenarioDefinition> getScenario(String id, {int? revision}) =>
      _get(_db, id, revision);

  @override
  Future<List<ScenarioSummary>> listScenarios() async {
    final rows = await _db.rawQuery('''
SELECT r.definition_json, c.origin FROM scenario_catalog c
JOIN scenario_revisions r ON r.scenario_id = c.scenario_id AND r.revision = c.latest_revision
ORDER BY c.scenario_id
''');
    return List.unmodifiable(
      rows.map(
        (row) => ScenarioSummary.fromDefinition(
          ScenarioDefinition.fromJson(
            decodeObject(row['definition_json'] as String),
          ),
          ScenarioOrigin.values.byName(row['origin'] as String),
        ),
      ).where((entry) => entry.origin != ScenarioOrigin.builtIn ||
          !BuiltInScenarioCatalog.isRetired(entry.id)),
    );
  }

  @override
  Future<List<int>> listScenarioRevisions(String id) async => List.unmodifiable(
    (await _db.query(
      'scenario_revisions',
      columns: ['revision'],
      where: 'scenario_id = ?',
      whereArgs: [id],
      orderBy: 'revision',
    )).map((row) => row['revision'] as int),
  );

  ScenarioAsset _asset(Map<String, Object?> row) => ScenarioAsset(
    id: row['asset_id'] as String,
    mimeType: row['mime_type'] as String,
    bytes: row['data'] as List<int>,
  );

  Future<List<ScenarioAsset>> _revisionAssets(
    DatabaseExecutor db,
    String id,
    int revision,
  ) async => List.unmodifiable(
    (await db.rawQuery(
      '''
SELECT a.asset_id, a.mime_type, a.data FROM scenario_assets a
JOIN scenario_revision_assets r ON r.scenario_id = a.scenario_id AND r.asset_id = a.asset_id
WHERE r.scenario_id = ? AND r.revision = ? ORDER BY a.asset_id
''',
      [id, revision],
    )).map(_asset),
  );

  @override
  Future<List<ScenarioAsset>> assetsForScenario(String id, int revision) async {
    await _get(_db, id, revision);
    return _revisionAssets(_db, id, revision);
  }

  bool _sameAsset(ScenarioAsset first, ScenarioAsset second) {
    if (first.id != second.id ||
        first.mimeType != second.mimeType ||
        first.bytes.length != second.bytes.length) {
      return false;
    }
    for (var i = 0; i < first.bytes.length; i++) {
      if (first.bytes[i] != second.bytes[i]) return false;
    }
    return true;
  }

  void _assetBounds(List<ScenarioAsset> assets) {
    if (assets.length > 64 ||
        assets.map((asset) => asset.id).toSet().length != assets.length ||
        assets.fold<int>(0, (size, asset) => size + asset.bytes.length) >
            8 * 1024 * 1024) {
      throw const FormatException('Invalid scenario attachment collection');
    }
  }

  Future<void> _putAssets(
    DatabaseExecutor tx,
    String scenarioId,
    List<ScenarioAsset> assets,
  ) async {
    _assetBounds(assets);
    for (final asset in assets) {
      final rows = await tx.query(
        'scenario_assets',
        where: 'scenario_id = ? AND asset_id = ?',
        whereArgs: [scenarioId, asset.id],
      );
      if (rows.isEmpty) {
        await tx.insert('scenario_assets', {
          'scenario_id': scenarioId,
          'asset_id': asset.id,
          'mime_type': asset.mimeType,
          'data': Uint8List.fromList(asset.bytes),
        });
      } else if (!_sameAsset(_asset(rows.single), asset)) {
        throw StateError(
          'Artwork attachment identity already has different content',
        );
      }
    }
  }

  Future<List<ScenarioAsset>> _resolveAssets(
    DatabaseExecutor tx,
    ScenarioDefinition definition,
    List<ScenarioAsset> supplied,
  ) async {
    _assetBounds(supplied);
    final references = ScenarioArtwork.referencedAssetIds(definition);
    final incoming = {for (final asset in supplied) asset.id: asset};
    if (incoming.keys.any((id) => !references.contains(id))) {
      throw const FormatException('Unreferenced scenario attachment');
    }
    final result = <ScenarioAsset>[];
    for (final id in references.toList()..sort()) {
      final rows = await tx.query(
        'scenario_assets',
        where: 'scenario_id = ? AND asset_id = ?',
        whereArgs: [definition.id, id],
      );
      final stored = rows.isEmpty ? null : _asset(rows.single);
      final proposed = incoming[id];
      if (stored != null && proposed != null && !_sameAsset(stored, proposed)) {
        throw StateError(
          'Artwork attachment identity already has different content',
        );
      }
      final resolved = proposed ?? stored;
      if (resolved == null) {
        throw const FormatException('Missing scenario attachment');
      }
      result.add(resolved);
    }
    // This verifies both the full ruleset and the exact referenced asset set.
    return ScenarioPackage(scenario: definition, assets: result).assets;
  }

  @override
  Future<ScenarioPublication> publishScenario({
    required ScenarioDefinition definition,
    required int expectedLatestRevision,
    ScenarioOrigin origin = ScenarioOrigin.authored,
    List<ScenarioAsset> assets = const [],
  }) => _db.transaction(
    (tx) => _publish(
      tx,
      definition: definition,
      expectedLatestRevision: expectedLatestRevision,
      origin: origin,
      assets: assets,
    ),
  );

  Future<ScenarioPublication> _publish(
    DatabaseExecutor tx, {
    required ScenarioDefinition definition,
    required int expectedLatestRevision,
    required ScenarioOrigin origin,
    required List<ScenarioAsset> assets,
    bool allowHistoricalBuiltIn = false,
  }) async {
    requireInt(expectedLatestRevision, 'expected scenario revision');
    _validator.validate(definition);
    final isBuiltIn = _isBuiltIn(definition);
    if (definition.id.startsWith('legacy:') && !isBuiltIn ||
        origin == ScenarioOrigin.builtIn && !isBuiltIn) {
      throw StateError(
        'Bundled scenarios must be copied to a custom identity before editing',
      );
    }
    final resolved = await _resolveAssets(tx, definition, assets);
    final encoded = canonicalJson(definition.toJson());
    final existing = await tx.query(
      'scenario_revisions',
      where: 'scenario_id = ? AND revision = ?',
      whereArgs: [definition.id, definition.revision],
    );
    if (existing.isNotEmpty) {
      if (existing.single['definition_json'] != encoded) {
        throw ScenarioContentConflict(definition.id, definition.revision);
      }
      // Verify and attach existing content if this definition originally
      // entered through TimelineRepository rather than catalog publication.
      await _putAssets(tx, definition.id, resolved);
      for (final asset in resolved) {
        await tx.insert('scenario_revision_assets', {
          'scenario_id': definition.id,
          'revision': definition.revision,
          'asset_id': asset.id,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      if (isBuiltIn) await registerTimelineScenario(tx, definition);
      return ScenarioPublication(definition: definition, alreadyStored: true);
    }
    final heads = await tx.query(
      'scenario_catalog',
      where: 'scenario_id = ?',
      whereArgs: [definition.id],
    );
    final latest = heads.isEmpty ? 0 : heads.single['latest_revision'] as int;
    if (latest != expectedLatestRevision) {
      throw ScenarioRevisionConflict(expectedLatestRevision, latest);
    }
    // A restored newer bundled backup may predate local installation of an
    // older edition. Only the trusted installer can fill that missing exact
    // canonical revision, without changing the current discovery head.
    final backfill = allowHistoricalBuiltIn && isBuiltIn &&
        origin == ScenarioOrigin.builtIn && definition.revision < latest;
    if (!backfill && (definition.revision <= latest ||
        origin != ScenarioOrigin.imported &&
            definition.revision != latest + 1)) {
      throw const FormatException('Invalid new scenario revision');
    }
    await _putAssets(tx, definition.id, resolved);
    await tx.insert('scenario_revisions', {
      'scenario_id': definition.id,
      'revision': definition.revision,
      'definition_json': encoded,
    });
    for (final asset in resolved) {
      await tx.insert('scenario_revision_assets', {
        'scenario_id': definition.id,
        'revision': definition.revision,
        'asset_id': asset.id,
      });
    }
    if (backfill) return ScenarioPublication(definition: definition, alreadyStored: false);
    final values = {
      'latest_revision': definition.revision,
      'origin': (isBuiltIn ? ScenarioOrigin.builtIn : origin).name,
    };
    if (heads.isEmpty) {
      await tx.insert('scenario_catalog', {
        'scenario_id': definition.id,
        ...values,
      });
    } else {
      final changed = await tx.update(
        'scenario_catalog',
        values,
        where: 'scenario_id = ? AND latest_revision = ?',
        whereArgs: [definition.id, latest],
      );
      if (changed != 1) {
        throw StateError('Scenario head changed during publication');
      }
    }
    return ScenarioPublication(definition: definition, alreadyStored: false);
  }

  ScenarioDraft _draft(Map<String, Object?> row) {
    final draft = ScenarioDraft.fromJson(
      decodeObject(row['draft_json'] as String),
    );
    if (draft.draftId != row['draft_id'] ||
        draft.scenarioId != row['scenario_id'] ||
        draft.baseRevision != row['base_revision'] ||
        draft.version != row['version'] ||
        draft.publishedRevision != row['published_revision']) {
      throw StateError('Draft metadata does not match its document');
    }
    return draft;
  }

  Future<ScenarioDraft> _getDraft(DatabaseExecutor db, String id) async {
    final rows = await db.query(
      'scenario_drafts',
      where: 'draft_id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) throw StateError('Scenario draft not found');
    return _draft(rows.single);
  }

  Future<List<ScenarioAsset>> _draftAssets(
    DatabaseExecutor db,
    String id,
  ) async => List.unmodifiable(
    (await db.rawQuery(
      '''
SELECT a.asset_id, a.mime_type, a.data FROM scenario_assets a
JOIN scenario_draft_assets d ON d.scenario_id = a.scenario_id AND d.asset_id = a.asset_id
WHERE d.draft_id = ? ORDER BY a.asset_id
''',
      [id],
    )).map(_asset),
  );

  Future<void> _pruneOrphans(DatabaseExecutor tx) async {
    await tx.rawDelete('''
DELETE FROM scenario_assets
WHERE NOT EXISTS (SELECT 1 FROM scenario_revision_assets r
  WHERE r.scenario_id = scenario_assets.scenario_id AND r.asset_id = scenario_assets.asset_id)
AND NOT EXISTS (SELECT 1 FROM scenario_draft_assets d
  WHERE d.scenario_id = scenario_assets.scenario_id AND d.asset_id = scenario_assets.asset_id)
''');
  }

  @override
  Future<ScenarioDraft> getDraft(String id) => _getDraft(_db, id);

  @override
  Future<List<ScenarioDraft>> listDrafts({
    bool includePublished = false,
  }) async => List.unmodifiable(
    (await _db.query(
      'scenario_drafts',
      where: includePublished ? null : 'published_revision IS NULL',
      orderBy: 'draft_id',
    )).map(_draft),
  );

  @override
  Future<List<ScenarioAsset>> assetsForDraft(String id) async {
    await _getDraft(_db, id);
    return _draftAssets(_db, id);
  }

  @override
  Future<ScenarioDraft> saveDraft(
    ScenarioDraft draft, {
    required int expectedVersion,
    List<ScenarioAsset>? assets,
  }) => _db.transaction((tx) async {
    requireInt(expectedVersion, 'expected draft version');
    if (draft.version != expectedVersion || draft.publishedRevision != null) {
      throw const FormatException(
        'Invalid draft save version or published document',
      );
    }
    final rows = await tx.query(
      'scenario_drafts',
      where: 'draft_id = ?',
      whereArgs: [draft.draftId],
    );
    final previous = rows.isEmpty ? null : _draft(rows.single);
    final actual = previous?.version ?? 0;
    if (actual != expectedVersion) {
      throw DraftVersionConflict(expectedVersion, actual);
    }
    if (previous != null &&
        (previous.scenarioId != draft.scenarioId ||
            previous.baseRevision != draft.baseRevision ||
            previous.publishedRevision != null)) {
      throw StateError(
        'Draft identity is immutable and published drafts are read-only',
      );
    }
    final next = draft.withVersion(expectedVersion + 1);
    final attached =
        assets ??
        (previous == null
            ? <ScenarioAsset>[]
            : await _draftAssets(tx, draft.draftId));
    await _putAssets(tx, next.scenarioId, attached);
    final values = {
      'draft_id': next.draftId,
      'scenario_id': next.scenarioId,
      'base_revision': next.baseRevision,
      'version': next.version,
      'published_revision': null,
      'draft_json': canonicalJson(next.toJson()),
    };
    if (previous == null) {
      await tx.insert('scenario_drafts', values);
    } else {
      final changed = await tx.update(
        'scenario_drafts',
        values,
        where: 'draft_id = ? AND version = ? AND published_revision IS NULL',
        whereArgs: [next.draftId, expectedVersion],
      );
      if (changed != 1) throw StateError('Draft changed during save');
    }
    await tx.delete(
      'scenario_draft_assets',
      where: 'draft_id = ?',
      whereArgs: [next.draftId],
    );
    for (final asset in attached) {
      await tx.insert('scenario_draft_assets', {
        'draft_id': next.draftId,
        'scenario_id': next.scenarioId,
        'asset_id': asset.id,
      });
    }
    await _pruneOrphans(tx);
    return next;
  });

  @override
  Future<void> deleteDraft(String id, {required int expectedVersion}) =>
      _db.transaction((tx) async {
        final draft = await _getDraft(tx, id);
        if (draft.version != expectedVersion) {
          throw DraftVersionConflict(expectedVersion, draft.version);
        }
        final changed = await tx.delete(
          'scenario_drafts',
          where: 'draft_id = ? AND version = ?',
          whereArgs: [id, expectedVersion],
        );
        if (changed != 1) throw StateError('Draft changed during deletion');
        await _pruneOrphans(tx);
      });

  @override
  Future<ScenarioPublication> publishDraft(
    String id, {
    required int expectedVersion,
  }) => _db.transaction((tx) async {
    final draft = await _getDraft(tx, id);
    if (draft.version != expectedVersion) {
      throw DraftVersionConflict(expectedVersion, draft.version);
    }
    if (draft.publishedRevision != null) {
      return ScenarioPublication(
        definition: await _get(tx, draft.scenarioId, draft.publishedRevision),
        alreadyStored: true,
      );
    }
    final definition = _validator.requireValid(draft.document);
    final assets = await _draftAssets(tx, id);
    ScenarioPackage(scenario: definition, assets: assets);
    final result = await _publish(
      tx,
      definition: definition,
      expectedLatestRevision: draft.baseRevision,
      origin: ScenarioOrigin.authored,
      assets: assets,
    );
    final published = draft.markPublished(definition.revision);
    final changed = await tx.update(
      'scenario_drafts',
      {
        'published_revision': definition.revision,
        'draft_json': canonicalJson(published.toJson()),
      },
      where: 'draft_id = ? AND version = ? AND published_revision IS NULL',
      whereArgs: [id, expectedVersion],
    );
    if (changed != 1) throw StateError('Draft changed during publication');
    await tx.delete(
      'scenario_draft_assets',
      where: 'draft_id = ?',
      whereArgs: [id],
    );
    for (final asset in assets) {
      await tx.insert('scenario_draft_assets', {
        'draft_id': id,
        'scenario_id': draft.scenarioId,
        'asset_id': asset.id,
      });
    }
    await _pruneOrphans(tx);
    return result;
  });
}
