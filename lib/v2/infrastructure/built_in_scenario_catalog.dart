import '../domain/json_value.dart';
import '../domain/scenario_definition.dart';
import 'built_ins/adventurers_under_one_roof.dart';
import 'built_ins/analog_heart_rebuilt.dart';
import 'built_ins/arcanum_rebuilt.dart';
import 'built_ins/bullies_rebuilt.dart';
import 'built_ins/ellen_rebuilt.dart';
import 'built_ins/gameplay_revisions.dart';
import 'built_ins/roleplay_revisions.dart';
import 'built_ins/hollow_crown_rebuilt.dart';
import 'built_ins/last_light_rebuilt.dart';
import 'built_ins/ninth_hour_rebuilt.dart';
import 'built_ins/ones_they_cast_aside.dart';
import 'built_ins/only_human_beyond_border.dart';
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
  static final List<ScenarioDefinition> _originals = List.unmodifiable([
    ...LegacyScenarioCatalog().load(),
    unhurriedScenario(),
    unhurriedRoadScenario(),
    arcanumRebuiltScenario(),
    summonedTogetherScenario(),
    villainessRebuiltScenario(),
    bulliesRebuiltScenario(),
    towerRebuiltScenario(),
    hollowCrownRebuiltScenario(),
    ninthHourRebuiltScenario(),
    ellenRebuiltScenario(),
    analogHeartRebuiltScenario(),
    lastLightRebuiltScenario(),
    adventurersUnderOneRoofScenario(),
    onesTheyCastAsideScenario(),
    onlyHumanBeyondBorderScenario(),
  ]);

  static final _gameplay = gameplayRevisions(_originals);

  static final List<ScenarioDefinition> _definitions = List.unmodifiable([
    ..._originals,
    ..._gameplay,
    ...roleplayRevisions(_gameplay),
  ]);

  static final Map<(String, int), String> _canonical = {
    for (final definition in _definitions)
      (definition.id, definition.revision): canonicalJson(definition.toJson()),
  };

  /// All canonical editions, in ascending order per identity, for installation
  /// and trusted historical restore. Never use this as a discovery list.
  static List<ScenarioDefinition> allRevisions() => _definitions;

  /// Exactly one latest edition per identity. Retired IDs remain available
  /// for existing adventures and are filtered by the discovery layer.
  static final List<ScenarioDefinition> _latest = List.unmodifiable({
    for (final definition in _definitions) definition.id: definition,
  }.values);

  static List<ScenarioDefinition> load() => _latest;

  static bool matches(ScenarioDefinition definition) =>
      _canonical[(definition.id, definition.revision)] ==
          canonicalJson(definition.toJson());

  static const _retired = {
    'legacy:walking-path',
    'legacy:second-life-unhurried',
    'legacy:arcanum-academy',
    'legacy:entire-class-isekai',
    'legacy:villainess-extra',
    'legacy:bullies-isekai',
    'legacy:tower-ascension',
    'legacy:hollow-crown',
    'legacy:ninth-hour',
    'legacy:low-orbit-ellen',
    'legacy:analog-heart',
    'legacy:last-light',
    // Retired from the approved launch lineup, not from the trusted registry.
    'legacy:hero-academy',
    'legacy:fault-lines',
    'legacy:cast-out',
    'legacy:kicked-to-the-curb',
    'legacy:heros-shadow',
  };

  static bool isRetired(String id) => _retired.contains(id);
}
