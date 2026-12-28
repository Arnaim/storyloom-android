import '../domain/json_value.dart';
import '../domain/scenario_definition.dart';
import 'built_ins/arcanum_rebuilt.dart';
import 'built_ins/bullies_rebuilt.dart';
import 'built_ins/hollow_crown_rebuilt.dart';
import 'built_ins/summoned_together.dart';
import 'built_ins/tower_rebuilt.dart';
import 'built_ins/unhurried.dart';
import 'built_ins/unhurried_road.dart';
import 'built_ins/villainess_rebuilt.dart';
import 'legacy_scenario_catalog.dart';

/// One trusted registry for bundled installation and adventure restore.
/// The rebuilt editions use fresh identities; old editions remain readable
/// but are not offered as new adventures once replaced.
final class BuiltInScenarioCatalog {
  static final List<ScenarioDefinition> _definitions = List.unmodifiable([
    ...LegacyScenarioCatalog().load(),
    unhurriedScenario(),
    unhurriedRoadScenario(),
    arcanumRebuiltScenario(),
    summonedTogetherScenario(),
    villainessRebuiltScenario(),
    bulliesRebuiltScenario(),
    towerRebuiltScenario(),
    hollowCrownRebuiltScenario(),
  ]);

  static final Map<String, String> _canonical = {
    for (final definition in _definitions)
      definition.id: canonicalJson(definition.toJson()),
  };

  static List<ScenarioDefinition> load() => _definitions;

  static bool matches(ScenarioDefinition definition) =>
      _canonical[definition.id] == canonicalJson(definition.toJson());

  static const _retired = {
    'legacy:walking-path',
    'legacy:second-life-unhurried',
    'legacy:arcanum-academy',
    'legacy:entire-class-isekai',
    'legacy:villainess-extra',
    'legacy:bullies-isekai',
    'legacy:tower-ascension',
    'legacy:hollow-crown',
  };

  static bool isRetired(String id) => _retired.contains(id);
}
