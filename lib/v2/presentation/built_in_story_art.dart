/// Presentation-only artwork mapping. Never changes an immutable scenario,
/// interprets model prose as a path, or depends on a user's filesystem.
abstract final class BuiltInStoryArt {
  static const unhurried = 'legacy:unhurried-road';
  static const _root = 'assets/storyloom_v2/unhurried/';
  static const _portraits = {
    'npc:lyra': 'portrait_lyra.webp',
    'npc:nemi': 'portrait_nemi.webp',
    'npc:eira': 'portrait_eira.webp',
    'npc:mavi': 'portrait_mavi.webp',
    // Stable actor ID retained; use only the replacement female portrait.
    'npc:brann': 'portrait_brynn.webp',
  };
  static const _backgrounds = {
    'loc:waystation': 'bg_waystation.webp',
    'loc:guild': 'bg_guild.webp',
    'loc:inn': 'bg_inn.webp',
    'loc:market': 'bg_market.webp',
    'loc:causeway': 'bg_causeway.webp',
    'loc:ford': 'bg_ford.webp',
    'loc:chapel': 'bg_chapel.webp',
    'loc:marsh': 'bg_marsh.webp',
    'loc:orchard': 'bg_orchard.webp',
    'loc:camp': 'bg_camp.webp',
  };

  static String? _available(String? name, Set<String> available) {
    if (name == null) return null;
    final path = '$_root$name';
    return available.contains(path) ? path : null;
  }

  static bool hasSceneArt(String scenarioId, Set<String> available) =>
      scenarioId == unhurried &&
      [..._portraits.values, ..._backgrounds.values]
          .any((name) => _available(name, available) != null);

  static String? cover(String scenarioId, Set<String> available) =>
      scenarioId == unhurried ? _available('cover.webp', available) : null;

  static String? background(
    String scenarioId,
    String? locationId,
    Set<String> available,
  ) => scenarioId == unhurried
      ? _available(_backgrounds[locationId], available)
      : null;

  static String? portrait({
    required String scenarioId,
    required String? speakerId,
    required Map<String, String?> actorLocations,
    required Set<String> available,
  }) {
    final location = actorLocations['player'];
    if (scenarioId != unhurried ||
        speakerId == null ||
        location == null ||
        actorLocations[speakerId] != location) {
      return null;
    }
    return _available(_portraits[speakerId], available);
  }
}
