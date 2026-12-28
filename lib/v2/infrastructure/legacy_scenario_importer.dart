import '../domain/json_value.dart';
import '../domain/scenario_definition.dart';
import '../domain/scenario_package.dart';
import '../domain/scenario_validation.dart';

/// Explicit conversion of one standalone legacy Scenario JSON document into
/// a new custom identity. This does not import adventure backups or settings,
/// consult the frozen sample-title registry, or read artwork from a path.
///
/// The legacy row ID, sample flag, play count and seed version are bookkeeping
/// for the old database and are removed. Every other accepted source value,
/// including prose, rating, ages and raw forks, is retained without rewriting.
final class LegacyScenarioImporter {
  const LegacyScenarioImporter();

  static const maxBytes = ScenarioValidator.maxDocumentBytes;
  static const _fields = {
    'id',
    'title',
    'description',
    'genre',
    'tags',
    'premise',
    'opening_scene',
    'world_description',
    'rules',
    'tone',
    'narrator_style',
    'content_rating',
    'rpg_enabled',
    'player_role',
    'npcs',
    'locations',
    'lore',
    'opening_suggestions',
    'is_sample',
    'play_count',
    'author',
    'cover_art',
    'background_art',
    'seed_version',
    'forks',
  };
  static const _bookkeeping = {'id', 'is_sample', 'play_count', 'seed_version'};

  ScenarioDefinition decode(String text, {required String scenarioId}) {
    final raw = parseScenarioJson(text, maxBytes: maxBytes);
    if (raw is! Map<String, Object?>) {
      throw const FormatException('Expected standalone legacy Scenario JSON.');
    }
    return adapt(raw, scenarioId: scenarioId);
  }

  ScenarioDefinition adapt(
    Map<String, Object?> raw, {
    required String scenarioId,
  }) {
    ScenarioValidator.checkJson(raw);
    requireText(scenarioId, 'custom scenario ID');
    if (scenarioId.trim().toLowerCase().startsWith('legacy:')) {
      throw const FormatException(
        'A custom import cannot use a legacy catalog ID.',
      );
    }
    if (raw.keys.any((key) => !_fields.contains(key))) {
      throw const FormatException(
        'Expected standalone legacy Scenario JSON, without backup or settings fields.',
      );
    }
    for (final field in ['id', 'play_count', 'seed_version']) {
      if (raw.containsKey(field)) {
        final value = raw[field];
        if (value is! int || value < 0 || value > 0x7fffffff) {
          throw const FormatException('Invalid legacy bookkeeping value.');
        }
      }
    }
    if (raw.containsKey('is_sample')) {
      _legacyFlag(raw['is_sample']);
    }
    final title = requireText(raw['title'], 'legacy title');
    final rating = switch (raw['content_rating']) {
      'general' => AudienceRating.general,
      'mature' => AudienceRating.mature,
      _ => throw const FormatException(
        'Legacy content rating must be explicit.',
      ),
    };
    final rpgEnabled = _legacyFlag(raw['rpg_enabled']);
    final source = {
      for (final entry in raw.entries)
        if (!_bookkeeping.contains(entry.key)) entry.key: entry.value,
    };
    final scenario = ScenarioDefinition(
      id: scenarioId,
      revision: 1,
      title: title,
      rating: rating,
      rpgEnabled: rpgEnabled,
      actors: _entities(raw['npcs'], 'npc'),
      locations: _entities(raw['locations'], 'location'),
      source: source,
    );
    return const ScenarioValidator().requireValid(scenario);
  }

  bool _legacyFlag(Object? value) {
    if (value is bool) {
      return value;
    }
    if (value is int && (value == 0 || value == 1)) {
      return value == 1;
    }
    throw const FormatException('Invalid legacy boolean flag.');
  }

  List<ScenarioEntity> _entities(Object? raw, String prefix) {
    if (raw is! List || raw.length > 256) {
      throw const FormatException('Invalid legacy scenario entity list.');
    }
    final result = <ScenarioEntity>[];
    final ids = <String>{};
    for (final item in raw) {
      final source = jsonObject(item);
      final name = requireText(source['name'], 'legacy entity name');
      // This normalization is used once, for the new identity only. Later
      // revisions retain these IDs when presentation names change.
      final normalized = name
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ')
          .toLowerCase();
      final id = '$prefix:${Uri.encodeComponent(normalized)}';
      if (!ids.add(id)) {
        throw const FormatException(
          'Legacy entity names produce duplicate IDs.',
        );
      }
      result.add(ScenarioEntity(id: id, name: name, source: source));
    }
    return List.unmodifiable(result);
  }
}
