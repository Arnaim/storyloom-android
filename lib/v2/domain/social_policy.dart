import 'character_profile.dart';
import 'json_value.dart';
import 'scenario_definition.dart';
import 'social_models.dart';

/// Explicit structured authoring, no hardcoded story or character names.
/// The player age is the fictional role's authored age, not the user's age
/// or the audience rating. Unknown/ambiguous ages cannot activate romance.
final class SocialPolicyResolver {
  SocialPolicyResolver(this.scenario)
      : _profiles = {for (final p in scenarioCharacters(scenario)) p.id: p},
        _entities = {for (final e in scenario.actors) e.id: e};

  final ScenarioDefinition scenario;
  final Map<String, CharacterProfile> _profiles;
  final Map<String, ScenarioEntity> _entities;

  Map<String, Object?> _player() => scenario.source['playerSocial'] == null
      ? const {} : jsonObject(scenario.source['playerSocial']);

  SocialTraits _traits(String actor) {
    if (actor == 'player') return SocialTraits.fromJson(_player()['traits'] ?? const {});
    final entity = _entities[actor];
    if (entity == null) throw const FormatException('Unknown social actor');
    final data = jsonObject(entity.source['character'] ?? const {});
    return SocialTraits.fromJson(data['social'] ?? const {});
  }

  bool _allowsPair(String actor, String other) {
    final data = actor == 'player' ? _player()
        : jsonObject(_entities[actor]!.source['character'] ?? const {});
    final raw = data['romanceWith'];
    if (raw == null) return true;
    return requireList(raw, 'romance counterpart IDs')
        .map((v) => requireText(v, 'counterpart ID')).contains(other);
  }

  bool _adult(String actor) {
    if (actor == 'player') {
      final age = _player()['ageYears'];
      return age is int && age >= 18 && age <= 150;
    }
    return _profiles[actor]?.ageBand == CharacterAgeBand.adult;
  }

  Set<String> _values(String actor) {
    final values = actor == 'player'
        ? requireList(_player()['values'] ?? const [], 'player values')
            .map((v) => requireText(v, 'value'))
        : _profiles[actor]!.values;
    return values.map((v) => v.trim().toLowerCase()).where((v) => v.isNotEmpty).toSet();
  }

  SocialPolicy forPair(String from, String to) {
    if (from == to) throw const FormatException('Self relationship');
    final a = _traits(from);
    final b = _traits(to);
    final left = _values(from);
    final right = _values(to);
    final shared = left.intersection(right).length;
    final union = left.union(right).length;
    final compatibility = left.isEmpty || right.isEmpty ? 50 : 30 + (60 * shared ~/ union);
    final enabled = scenario.source['romanceEnabled'];
    if (enabled != null && enabled is! bool) throw const FormatException('Invalid scenario romance setting');
    return SocialPolicy(traits: a, compatibility: compatibility,
      romanceEligible: enabled != false && a.romanceEnabled && b.romanceEnabled &&
          _adult(from) && _adult(to) && _allowsPair(from, to) && _allowsPair(to, from));
  }
}
