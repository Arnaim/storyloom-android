import 'json_value.dart';
import 'scenario_definition.dart';
import 'scenario_validation.dart';

/// An editable document, not a playable or published scenario revision.
/// Identity and JSON structure remain valid while titles, references and
/// authored rules may be incomplete until publication validation succeeds.
final class ScenarioDraft {
  ScenarioDraft._({
    required this.draftId,
    required this.scenarioId,
    required this.baseRevision,
    required this.version,
    required this.document,
    this.publishedRevision,
  });

  factory ScenarioDraft({
    required String draftId,
    required String scenarioId,
    required int baseRevision,
    required int version,
    required Map<String, Object?> document,
    int? publishedRevision,
  }) {
    // Check depth, size, cycles and value types before recursively freezing.
    ScenarioValidator.checkJson(document);
    _identifier(draftId, 'draft ID', 128);
    _identifier(scenarioId, 'scenario ID', 128);
    if (scenarioId.startsWith('legacy:')) {
      throw const FormatException(
        'Built-in scenarios must be copied to a new identity',
      );
    }
    if (baseRevision < 0 ||
        baseRevision >= _maxRevision ||
        version < 0 ||
        version > _maxRevision) {
      throw const FormatException('Invalid draft revision or edit version');
    }
    if (publishedRevision != null &&
        (publishedRevision != baseRevision + 1 || version == 0)) {
      throw const FormatException('Invalid draft publication receipt');
    }
    final frozen = jsonObject(document);
    _fields(frozen, const {
      'schema',
      'id',
      'revision',
      'title',
      'rating',
      'rpgEnabled',
      'actors',
      'locations',
      'source',
    });
    if (frozen['schema'] is! int ||
        frozen['schema'] != ScenarioDefinition.schemaVersion ||
        frozen['id'] != scenarioId ||
        frozen['revision'] is! int ||
        frozen['revision'] != baseRevision + 1 ||
        frozen['title'] is! String ||
        frozen['rpgEnabled'] is! bool ||
        !AudienceRating.values.any(
          (rating) => rating.name == frozen['rating'],
        ) ||
        frozen['source'] is! Map) {
      throw const FormatException(
        'Invalid draft document structure or identity',
      );
    }
    final ids = <String>{'player'};
    for (final field in ['actors', 'locations']) {
      for (final raw in requireList(frozen[field], field)) {
        final entity = jsonObject(raw);
        _fields(entity, const {'id', 'name', 'source'});
        final id = _identifier(entity['id'], 'entity ID', 512);
        if (!ids.add(id) ||
            entity['name'] is! String ||
            entity['source'] is! Map) {
          throw const FormatException(
            'Invalid draft entity structure or identity',
          );
        }
      }
    }
    return ScenarioDraft._(
      draftId: draftId,
      scenarioId: scenarioId,
      baseRevision: baseRevision,
      version: version,
      document: frozen,
      publishedRevision: publishedRevision,
    );
  }

  factory ScenarioDraft.create({
    required String draftId,
    required String scenarioId,
    String title = '',
  }) => ScenarioDraft(
    draftId: draftId,
    scenarioId: scenarioId,
    baseRevision: 0,
    version: 0,
    document: {
      'schema': ScenarioDefinition.schemaVersion,
      'id': scenarioId,
      'revision': 1,
      'title': title,
      'rating': AudienceRating.general.name,
      'rpgEnabled': false,
      'actors': <Object?>[],
      'locations': <Object?>[],
      'source': <String, Object?>{},
    },
  );

  /// The base remains the selected immutable revision. Publishing later must
  /// still win the catalog's expected-latest-revision comparison.
  factory ScenarioDraft.editing({
    required String draftId,
    required ScenarioDefinition scenario,
  }) => ScenarioDraft(
    draftId: draftId,
    scenarioId: scenario.id,
    baseRevision: scenario.revision,
    version: 0,
    document: {...scenario.toJson(), 'revision': scenario.revision + 1},
  );

  /// Copy only the scenario identity. Entity IDs, references, prose, ages and
  /// audience settings retain their exact authored values.
  factory ScenarioDraft.copying({
    required String draftId,
    required String newScenarioId,
    required ScenarioDefinition scenario,
  }) {
    if (newScenarioId == scenario.id) {
      throw const FormatException('A copy requires a new scenario identity');
    }
    return ScenarioDraft(
      draftId: draftId,
      scenarioId: newScenarioId,
      baseRevision: 0,
      version: 0,
      document: {...scenario.toJson(), 'id': newScenarioId, 'revision': 1},
    );
  }

  static const schemaVersion = 1;
  static const _maxRevision = 0x7fffffff;
  final String draftId;
  final String scenarioId;
  final int baseRevision;

  /// Zero is an unsaved draft. The store increments this token on each save.
  final int version;
  final Map<String, Object?> document;
  final int? publishedRevision;

  bool get isPublished => publishedRevision != null;

  void _requireEditable() {
    if (isPublished) throw StateError('Published drafts are read-only');
  }

  ScenarioDraft _replace(Map<String, Object?> next) {
    _requireEditable();
    return ScenarioDraft(
      draftId: draftId,
      scenarioId: scenarioId,
      baseRevision: baseRevision,
      version: version,
      document: next,
    );
  }

  ScenarioDraft update({
    String? title,
    AudienceRating? rating,
    bool? rpgEnabled,
  }) => _replace({
    ...document,
    'title': ?title,
    'rating': ?rating?.name,
    'rpgEnabled': ?rpgEnabled,
  });

  ScenarioDraft withSourceField(String key, Object? value) {
    _requireEditable();
    _identifier(key, 'source field', 128);
    return _replace({
      ...document,
      'source': {...jsonObject(document['source']), key: value},
    });
  }

  ScenarioDraft removeSourceField(String key) {
    _requireEditable();
    final source = Map<String, Object?>.from(jsonObject(document['source']))
      ..remove(key);
    return _replace({...document, 'source': source});
  }

  ScenarioDraft putActor(ScenarioEntity actor) => _put('actors', actor);
  ScenarioDraft putLocation(ScenarioEntity location) =>
      _put('locations', location);
  ScenarioDraft renameActor(String id, String name) =>
      _rename('actors', id, name);
  ScenarioDraft renameLocation(String id, String name) =>
      _rename('locations', id, name);
  ScenarioDraft removeActor(String id) => _remove('actors', id);
  ScenarioDraft removeLocation(String id) => _remove('locations', id);
  ScenarioDraft reorderActors(Iterable<String> ids) => _reorder('actors', ids);
  ScenarioDraft reorderLocations(Iterable<String> ids) =>
      _reorder('locations', ids);

  List<Map<String, Object?>> _entities(String field) =>
      requireList(document[field], field).map(jsonObject).toList();

  ScenarioDraft _put(String field, ScenarioEntity entity) {
    _requireEditable();
    final entities = _entities(field);
    final index = entities.indexWhere((row) => row['id'] == entity.id);
    if (index == -1) {
      entities.add(entity.toJson());
    } else {
      entities[index] = entity.toJson();
    }
    return _replace({...document, field: entities});
  }

  ScenarioDraft _rename(String field, String id, String name) {
    _requireEditable();
    final entities = _entities(field);
    final index = entities.indexWhere((row) => row['id'] == id);
    if (index == -1) throw const FormatException('Unknown draft entity');
    entities[index] = {...entities[index], 'name': name};
    return _replace({...document, field: entities});
  }

  ScenarioDraft _remove(String field, String id) {
    _requireEditable();
    final entities = _entities(field);
    final index = entities.indexWhere((row) => row['id'] == id);
    if (index == -1) throw const FormatException('Unknown draft entity');
    entities.removeAt(index);
    // References are intentionally retained for the author to repair.
    return _replace({...document, field: entities});
  }

  ScenarioDraft _reorder(String field, Iterable<String> ids) {
    _requireEditable();
    final entities = _entities(field);
    final byId = {
      for (final entity in entities) entity['id'] as String: entity,
    };
    final ordered = ids.take(entities.length + 1).toList();
    if (ordered.length != entities.length ||
        ordered.toSet().length != ordered.length ||
        ordered.any((id) => !byId.containsKey(id))) {
      throw const FormatException(
        'Entity order must contain each existing ID exactly once',
      );
    }
    return _replace({
      ...document,
      field: [for (final id in ordered) byId[id]!],
    });
  }

  ScenarioDraft withVersion(int nextVersion) {
    _requireEditable();
    return ScenarioDraft(
      draftId: draftId,
      scenarioId: scenarioId,
      baseRevision: baseRevision,
      version: nextVersion,
      document: document,
    );
  }

  ScenarioDraft markPublished(int revision) {
    if (isPublished) {
      if (revision == publishedRevision) return this;
      throw StateError('Published drafts are read-only');
    }
    return ScenarioDraft(
      draftId: draftId,
      scenarioId: scenarioId,
      baseRevision: baseRevision,
      version: version,
      document: document,
      publishedRevision: revision,
    );
  }

  Map<String, Object?> toJson() => {
    'schema': schemaVersion,
    'draftId': draftId,
    'scenarioId': scenarioId,
    'baseRevision': baseRevision,
    'version': version,
    'document': document,
    if (publishedRevision != null) 'publishedRevision': publishedRevision,
  };

  factory ScenarioDraft.fromJson(Object? value) {
    // The document has the same depth/byte budget whether newly edited or
    // reopened. Validate the small, fixed outer envelope without counting it
    // as another level of authored JSON or recursively freezing unknown keys.
    if (value is! Map || value.keys.any((key) => key is! String)) {
      throw const FormatException('Invalid draft envelope');
    }
    final data = value.cast<String, Object?>();
    _fields(data, {
      'schema',
      'draftId',
      'scenarioId',
      'baseRevision',
      'version',
      'document',
      if (data.containsKey('publishedRevision')) 'publishedRevision',
    });
    if (data['schema'] is! int || data['schema'] != schemaVersion) {
      throw const FormatException('Unsupported draft schema');
    }
    ScenarioValidator.checkJson(data['document']);
    final draft = ScenarioDraft(
      draftId: requireText(data['draftId'], 'draft ID'),
      scenarioId: requireText(data['scenarioId'], 'scenario ID'),
      baseRevision: requireInt(data['baseRevision'], 'base revision'),
      version: requireInt(data['version'], 'edit version'),
      document: jsonObject(data['document']),
      publishedRevision: data.containsKey('publishedRevision')
          ? requireInt(data['publishedRevision'], 'published revision', min: 1)
          : null,
    );
    if (canonicalJson(draft.toJson()) != canonicalJson(data)) {
      throw const FormatException('Invalid draft envelope');
    }
    return draft;
  }

  static String _identifier(Object? value, String field, int limit) {
    final id = requireText(value, field);
    if (id.length > limit ||
        id != id.trim() ||
        RegExp(
          r'[\x00-\x1f\x7f-\x9f\u200b-\u200f\u202a-\u202e\u2060-\u206f\ufeff]',
        ).hasMatch(id)) {
      throw FormatException('Invalid $field');
    }
    return id;
  }

  static void _fields(Map<String, Object?> value, Set<String> keys) {
    if (value.length != keys.length || !value.keys.toSet().containsAll(keys)) {
      throw const FormatException('Invalid draft document fields');
    }
  }
}
