/// Presentation-only artwork mapping. Never changes an immutable scenario,
/// interprets model prose as a path, or depends on a user's filesystem.
abstract final class BuiltInStoryArt {
  static const unhurried = 'legacy:unhurried-road';
  static const arcanum = 'legacy:arcanum-rebuilt';
  static const _unhurriedRoot = 'assets/storyloom_v2/unhurried/';
  static const _unhurriedPortraits = {
    'npc:lyra': 'portrait_lyra.webp',
    'npc:nemi': 'portrait_nemi.webp',
    'npc:eira': 'portrait_eira.webp',
    'npc:mavi': 'portrait_mavi.webp',
    // Stable actor ID retained; use only the replacement female portrait.
    'npc:brann': 'portrait_brynn.webp',
  };
  static const _unhurriedBackgrounds = {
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

  static const _arcanumRoot = 'assets/storyloom_v2/arcanum/';
  static const _arcanumPortraits = {
    'npc:elena': 'portrait_elena.webp',
    'npc:sera': 'portrait_sera.webp',
    'npc:kira': 'portrait_kira.webp',
    'npc:rhea': 'portrait_rhea.webp',
    'npc:terra': 'portrait_terra.webp',
    'npc:lune': 'portrait_lune.webp',
    'npc:mira': 'portrait_mira.webp',
    'npc:cassius': 'portrait_cassius.webp',
    'npc:professor-vale': 'portrait_vale.webp',
  };
  static const _arcanumBackgrounds = {
    'loc:arrival': 'bg_arrival.webp',
    'loc:courtyard': 'bg_courtyard.webp',
    'loc:dorms': 'bg_dorms.webp',
    'loc:library': 'bg_library.webp',
    'loc:arena': 'bg_arena.webp',
    'loc:alchemy': 'bg_alchemy.webp',
    'loc:archive-desk': 'bg_archive_desk.webp',
    'loc:garden': 'bg_garden.webp',
    'loc:threshold': 'bg_threshold.webp',
  };

  static bool supports(String scenarioId) =>
      scenarioId == unhurried || scenarioId == arcanum;

  static String? _root(String scenarioId) => switch (scenarioId) {
    unhurried => _unhurriedRoot,
    arcanum => _arcanumRoot,
    _ => null,
  };

  static Map<String, String> _portraits(String scenarioId) =>
      switch (scenarioId) {
        unhurried => _unhurriedPortraits,
        arcanum => _arcanumPortraits,
        _ => const {},
      };

  static Map<String, String> _backgrounds(String scenarioId) =>
      switch (scenarioId) {
        unhurried => _unhurriedBackgrounds,
        arcanum => _arcanumBackgrounds,
        _ => const {},
      };

  static String? _available(
    String scenarioId,
    String? name,
    Set<String> available,
  ) {
    final root = _root(scenarioId);
    if (root == null || name == null) return null;
    final path = '$root$name';
    return available.contains(path) ? path : null;
  }

  static bool hasSceneArt(String scenarioId, Set<String> available) => [
    ..._portraits(scenarioId).values,
    ..._backgrounds(scenarioId).values,
  ].any((name) => _available(scenarioId, name, available) != null);

  static String? cover(String scenarioId, Set<String> available) =>
      _available(scenarioId, 'cover.webp', available);

  static String? background(
    String scenarioId,
    String? locationId,
    Set<String> available,
  ) => _available(
    scenarioId, _backgrounds(scenarioId)[locationId], available,
  );

  /// Public cast introduction portrait, not evidence of local presence.
  static String? publicPortrait(String scenarioId, String actorId, Set<String> available) =>
      _available(scenarioId, _portraits(scenarioId)[actorId], available);

  static String? portrait({
    required String scenarioId,
    required String? speakerId,
    required Map<String, String?> actorLocations,
    required Set<String> available,
  }) {
    final location = actorLocations['player'];
    if (!supports(scenarioId) ||
        speakerId == null ||
        location == null ||
        actorLocations[speakerId] != location) {
      return null;
    }
    return _available(scenarioId, _portraits(scenarioId)[speakerId], available);
  }
}
