import '../../data/seed_scenarios.dart';
import '../domain/json_value.dart';
import '../domain/scenario_definition.dart';

/// Stable IDs for the frozen v1 catalog. Do not derive scenario identity from
/// a list index or database row ID. Future edited versions retain these IDs.
final class LegacyScenarioCatalog {
  static const _ids = <String, String>{
    'Arcanum Academy': 'arcanum-academy',
    'My Entire Class Got Isekaied... Including the Bullies': 'entire-class-isekai',
    "The Hero's Shadow": 'heros-shadow',
    'Kicked to the Curb': 'kicked-to-the-curb',
    'The Extra in the Villainess Story': 'villainess-extra',
    'The Ninth Hour': 'ninth-hour',
    'Low Orbit: ELLEN': 'low-orbit-ellen',
    'The Hollow Crown': 'hollow-crown',
    'Analog Heart': 'analog-heart',
    'Fault Lines': 'fault-lines',
    'Cast Out by the Kingdom': 'cast-out',
    'My Bullies Got Isekaied Too!': 'bullies-isekai',
    'Hero Academy: Underdog': 'hero-academy',
    'Tower of Ascension': 'tower-ascension',
    'Zombie Apocalypse: Last Light': 'last-light',
    'Wholesome Isekai: Walking Path': 'walking-path',
  };

  List<ScenarioDefinition> load() {
    final definitions = SeedScenarios.all.map(adapt).toList();
    final ids = definitions.map((e) => e.id).toSet();
    if (ids.length != definitions.length || ids.length != _ids.length) {
      throw const FormatException('Legacy scenario registry mismatch');
    }
    return List.unmodifiable(definitions);
  }

  ScenarioDefinition adapt(Map<String, Object?> raw) {
    final title = requireText(raw['title'], 'legacy title');
    final id = _ids[title];
    if (id == null) throw FormatException('Unregistered legacy scenario: $title');
    final rating = AudienceRating.values.byName(
      requireText(raw['content_rating'], 'legacy rating'),
    );
    final rpg = raw['rpg_enabled'];
    if (rpg is! bool && rpg != 0 && rpg != 1) {
      throw const FormatException('Invalid legacy RPG flag');
    }
    return ScenarioDefinition(
      id: 'legacy:$id',
      revision: 1,
      title: title,
      rating: rating,
      rpgEnabled: rpg == true || rpg == 1,
      actors: _entities(raw['npcs'], 'npc'),
      locations: _entities(raw['locations'], 'location'),
      source: raw,
    );
  }

  // Names are stable in the frozen seed revision. New scenario revisions must
  // retain IDs when entities are renamed rather than re-running this adapter.
  Iterable<ScenarioEntity> _entities(Object? raw, String prefix) sync* {
    for (final item in requireList(raw, prefix)) {
      final source = jsonObject(item);
      final name = requireText(source['name'], '$prefix name');
      final key = Uri.encodeComponent(name.trim().toLowerCase());
      yield ScenarioEntity(id: '$prefix:$key', name: name, source: source);
    }
  }
}
