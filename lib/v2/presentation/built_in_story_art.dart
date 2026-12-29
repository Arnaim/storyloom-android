/// Presentation-only artwork mapping. Never changes an immutable scenario,
/// interprets model prose as a path, or depends on a user's filesystem.
/// Exact IDs from the fourteen active launch scenarios; unmapped content
/// and absent bundles retain the existing safe fallbacks.
abstract final class BuiltInStoryArt {
  static const unhurried = 'legacy:unhurried-road';
  static const arcanum = 'legacy:arcanum-rebuilt';

  static const _packs = <String, _StoryArtwork>{
    'legacy:adventurers-under-one-roof': _StoryArtwork(
      'assets/storyloom_v2/adventurers_under_one_roof/',
      {
        'npc:bram': 'portrait_bram.webp',
        'npc:kessa': 'portrait_kessa.webp',
        'npc:liora': 'portrait_liora.webp',
        'npc:marit': 'portrait_marit.webp',
        'npc:orin': 'portrait_orin.webp',
        'npc:tamsin': 'portrait_tamsin.webp',
      },
      {
        'loc:common': 'bg_common.webp',
        'loc:guild': 'bg_guild.webp',
        'loc:kitchen': 'bg_kitchen.webp',
        'loc:workshop': 'bg_workshop.webp',
      },
    ),
    'legacy:analog-heart-rebuilt': _StoryArtwork(
      'assets/storyloom_v2/analog_heart/',
      {
        'npc:evelyn': 'portrait_evelyn.webp',
        'npc:marcus': 'portrait_marcus.webp',
        'npc:mira': 'portrait_mira.webp',
        'npc:noah': 'portrait_noah.webp',
        'npc:rika': 'portrait_rika.webp',
      },
      {
        'loc:arcade': 'bg_arcade.webp',
        'loc:clinic': 'bg_clinic.webp',
        'loc:garage': 'bg_garage.webp',
        'loc:station': 'bg_station.webp',
      },
    ),
    'legacy:arcanum-rebuilt': _StoryArtwork(
      'assets/storyloom_v2/arcanum/',
      {
        'npc:cassius': 'portrait_cassius.webp',
        'npc:elena': 'portrait_elena.webp',
        'npc:kira': 'portrait_kira.webp',
        'npc:lune': 'portrait_lune.webp',
        'npc:mira': 'portrait_mira.webp',
        'npc:rhea': 'portrait_rhea.webp',
        'npc:sera': 'portrait_sera.webp',
        'npc:terra': 'portrait_terra.webp',
        'npc:professor-vale': 'portrait_vale.webp',
      },
      {
        'loc:alchemy': 'bg_alchemy.webp',
        'loc:archive-desk': 'bg_archive_desk.webp',
        'loc:arena': 'bg_arena.webp',
        'loc:arrival': 'bg_arrival.webp',
        'loc:courtyard': 'bg_courtyard.webp',
        'loc:dorms': 'bg_dorms.webp',
        'loc:garden': 'bg_garden.webp',
        'loc:library': 'bg_library.webp',
        'loc:threshold': 'bg_threshold.webp',
      },
    ),
    'legacy:bullies-rebuilt': _StoryArtwork(
      'assets/storyloom_v2/bullies/',
      {
        'npc:akane': 'portrait_akane.webp',
        'npc:kana': 'portrait_kana.webp',
        'npc:rei': 'portrait_rei.webp',
        'npc:riko': 'portrait_riko.webp',
        'npc:yui': 'portrait_yui.webp',
      },
      {
        'loc:archive': 'bg_archive.webp',
        'loc:arrival': 'bg_arrival.webp',
        'loc:gallery': 'bg_gallery.webp',
        'loc:nest': 'bg_nest.webp',
        'loc:passage': 'bg_passage.webp',
        'loc:refuge': 'bg_refuge.webp',
        'loc:relay': 'bg_relay.webp',
        'loc:training': 'bg_training.webp',
        'loc:vault': 'bg_vault.webp',
      },
    ),
    'legacy:ellen-rebuilt': _StoryArtwork(
      'assets/storyloom_v2/ellen/',
      {
        'npc:darius': 'portrait_darius.webp',
        'npc:elias': 'portrait_elias.webp',
        'npc:ellen': 'portrait_ellen.webp',
        'npc:mara': 'portrait_mara.webp',
        'npc:sera': 'portrait_sera.webp',
      },
      {
        'loc:bridge': 'bg_bridge.webp',
        'loc:engineering': 'bg_engineering.webp',
        'loc:lab': 'bg_lab.webp',
        'loc:ops': 'bg_ops.webp',
      },
    ),
    'legacy:hollow-crown-rebuilt': _StoryArtwork(
      'assets/storyloom_v2/hollow_crown/',
      {
        'npc:celestine': 'portrait_celestine.webp',
        'npc:edric': 'portrait_edric.webp',
        'npc:elara': 'portrait_elara.webp',
        'npc:kael': 'portrait_kael.webp',
        'npc:lucien': 'portrait_lucien.webp',
        'npc:mirelle': 'portrait_mirelle.webp',
      },
      {
        'loc:archive': 'bg_archive.webp',
        'loc:council': 'bg_council.webp',
        'loc:palace': 'bg_palace.webp',
        'loc:relief': 'bg_relief.webp',
      },
    ),
    'legacy:last-light-rebuilt': _StoryArtwork(
      'assets/storyloom_v2/last_light/',
      {
        'npc:hana': 'portrait_hana.webp',
        'npc:june': 'portrait_june.webp',
        'npc:kaori': 'portrait_kaori.webp',
        'npc:riley': 'portrait_riley.webp',
        'npc:sergei': 'portrait_sergei.webp',
      },
      {
        'loc:entrance': 'bg_entrance.webp',
        'loc:garage': 'bg_garage.webp',
        'loc:infirmary': 'bg_infirmary.webp',
        'loc:shelter': 'bg_shelter.webp',
      },
    ),
    'legacy:ninth-hour-rebuilt': _StoryArtwork(
      'assets/storyloom_v2/ninth_hour/',
      {
        'npc:clara': 'portrait_clara.webp',
        'npc:elise': 'portrait_elise.webp',
        'npc:leon': 'portrait_leon.webp',
        'npc:mira': 'portrait_mira.webp',
        'npc:noah': 'portrait_noah.webp',
      },
      {
        'loc:cafe': 'bg_cafe.webp',
        'loc:corner': 'bg_corner.webp',
        'loc:library': 'bg_library.webp',
        'loc:shop': 'bg_shop.webp',
      },
    ),
    'legacy:ones-they-cast-aside': _StoryArtwork(
      'assets/storyloom_v2/ones_they_cast_aside/',
      {
        'npc:celia': 'portrait_celia.webp',
        'npc:isara': 'portrait_isara.webp',
        'npc:maera': 'portrait_maera.webp',
        'npc:nyra': 'portrait_nyra.webp',
        'npc:renwick': 'portrait_renwick.webp',
        'npc:vela': 'portrait_vela.webp',
      },
      {
        'loc:hearth': 'bg_hearth.webp',
        'loc:market': 'bg_market.webp',
        'loc:oathcourt': 'bg_oathcourt.webp',
        'loc:yard': 'bg_yard.webp',
      },
    ),
    'legacy:only-human-beyond-border': _StoryArtwork(
      'assets/storyloom_v2/only_human_beyond_border/',
      {
        'npc:dharan': 'portrait_dharan.webp',
        'npc:kaida': 'portrait_kaida.webp',
        'npc:mireth': 'portrait_mireth.webp',
        'npc:orrik': 'portrait_orrik.webp',
        'npc:sylune': 'portrait_sylune.webp',
        'npc:vespera': 'portrait_vespera.webp',
      },
      {
        'loc:gate': 'bg_gate.webp',
        'loc:grove': 'bg_grove.webp',
        'loc:guesthouse': 'bg_guesthouse.webp',
        'loc:market': 'bg_market.webp',
      },
    ),
    'legacy:summoned-together': _StoryArtwork(
      'assets/storyloom_v2/summoned_together/',
      {
        'npc:airi': 'portrait_airi.webp',
        'npc:aurelia': 'portrait_aurelia.webp',
        'npc:daichi': 'portrait_daichi.webp',
        'npc:haruto': 'portrait_haruto.webp',
        'npc:kaito': 'portrait_kaito.webp',
        'npc:miyu': 'portrait_miyu.webp',
        'npc:reina': 'portrait_reina.webp',
        'npc:riku': 'portrait_riku.webp',
        'npc:yuna': 'portrait_yuna.webp',
      },
      {
        'loc:academy': 'bg_academy.webp',
        'loc:capital': 'bg_capital.webp',
        'loc:guest-hall': 'bg_guest_hall.webp',
        'loc:market': 'bg_market.webp',
        'loc:training': 'bg_training.webp',
      },
      hasCover: false,
    ),
    'legacy:tower-rebuilt': _StoryArtwork(
      'assets/storyloom_v2/tower/',
      {
        'npc:aria': 'portrait_aria.webp',
        'npc:dorian': 'portrait_dorian.webp',
        'npc:guide': 'portrait_guide.webp',
        'npc:han': 'portrait_han.webp',
        'npc:sera': 'portrait_sera.webp',
      },
      {
        'loc:archive': 'bg_archive.webp',
        'loc:arrival': 'bg_arrival.webp',
        'loc:cargo': 'bg_cargo.webp',
        'loc:commons': 'bg_commons.webp',
        'loc:council': 'bg_council.webp',
        'loc:embassy': 'bg_embassy.webp',
        'loc:forest': 'bg_forest.webp',
        'loc:hall': 'bg_hall.webp',
        'loc:hingegate': 'bg_hingegate.webp',
        'loc:lift-one': 'bg_lift_one.webp',
        'loc:market': 'bg_market.webp',
        'loc:shrine': 'bg_shrine.webp',
        'loc:thermal': 'bg_thermal.webp',
        'loc:training': 'bg_training.webp',
        'loc:wintergate': 'bg_wintergate.webp',
        'loc:wintermarket': 'bg_wintermarket.webp',
      },
    ),
    'legacy:unhurried-road': _StoryArtwork(
      'assets/storyloom_v2/unhurried/',
      {
        'npc:brann': 'portrait_brynn.webp',
        'npc:eira': 'portrait_eira.webp',
        'npc:lyra': 'portrait_lyra.webp',
        'npc:mavi': 'portrait_mavi.webp',
        'npc:nemi': 'portrait_nemi.webp',
      },
      {
        'loc:camp': 'bg_camp.webp',
        'loc:causeway': 'bg_causeway.webp',
        'loc:chapel': 'bg_chapel.webp',
        'loc:ford': 'bg_ford.webp',
        'loc:guild': 'bg_guild.webp',
        'loc:inn': 'bg_inn.webp',
        'loc:market': 'bg_market.webp',
        'loc:marsh': 'bg_marsh.webp',
        'loc:orchard': 'bg_orchard.webp',
        'loc:waystation': 'bg_waystation.webp',
      },
    ),
    'legacy:villainess-rebuilt': _StoryArtwork(
      'assets/storyloom_v2/villainess/',
      {
        'npc:adrian': 'portrait_adrian.webp',
        'npc:cedric': 'portrait_cedric.webp',
        'npc:elena': 'portrait_elena.webp',
        'npc:felix': 'portrait_felix.webp',
        'npc:isolde': 'portrait_isolde.webp',
        'npc:lucien': 'portrait_lucien.webp',
        'npc:marielle': 'portrait_marielle.webp',
        'npc:seraphina': 'portrait_seraphina.webp',
        'npc:theo': 'portrait_theo.webp',
      },
      {
        'loc:archive': 'bg_archive.webp',
        'loc:commons': 'bg_commons.webp',
        'loc:flight-yard': 'bg_flight_yard.webp',
        'loc:garden': 'bg_garden.webp',
        'loc:infirmary': 'bg_infirmary.webp',
        'loc:market': 'bg_market.webp',
        'loc:observatory': 'bg_observatory.webp',
        'loc:petition': 'bg_petition.webp',
        'loc:reception': 'bg_reception.webp',
        'loc:salon': 'bg_salon.webp',
        'loc:workshop': 'bg_workshop.webp',
      },
    ),
  };

  static bool supports(String scenarioId) => _packs.containsKey(scenarioId);

  /// Exact trusted paths, used for validation of the optional runtime bundle.
  static Set<String> expectedAssets(String scenarioId) {
    final pack = _packs[scenarioId];
    if (pack == null) return const {};
    return {
      if (pack.hasCover) '${pack.root}cover.webp',
      for (final name in pack.portraits.values) '${pack.root}$name',
      for (final name in pack.backgrounds.values) '${pack.root}$name',
    };
  }

  static String? _available(
    String scenarioId,
    String? name,
    Set<String> available,
  ) {
    final root = _packs[scenarioId]?.root;
    if (root == null || name == null) return null;
    final path = '$root$name';
    return available.contains(path) ? path : null;
  }

  static bool hasSceneArt(String scenarioId, Set<String> available) {
    final pack = _packs[scenarioId];
    if (pack == null) return false;
    return [
      ...pack.portraits.values,
      ...pack.backgrounds.values,
    ].any((name) => _available(scenarioId, name, available) != null);
  }

  static String? cover(String scenarioId, Set<String> available) =>
      _packs[scenarioId]?.hasCover == true
          ? _available(scenarioId, 'cover.webp', available)
          : null;

  static String? background(
    String scenarioId,
    String? locationId,
    Set<String> available,
  ) => _available(
    scenarioId, _packs[scenarioId]?.backgrounds[locationId], available,
  );

  /// Public cast introduction portrait, not evidence of local presence.
  static String? publicPortrait(String scenarioId, String actorId, Set<String> available) =>
      _available(scenarioId, _packs[scenarioId]?.portraits[actorId], available);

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
    return publicPortrait(scenarioId, speakerId, available);
  }
}

final class _StoryArtwork {
  const _StoryArtwork(this.root, this.portraits, this.backgrounds, {
    this.hasCover = true,
  });

  final String root;
  final Map<String, String> portraits;
  final Map<String, String> backgrounds;
  final bool hasCover;
}
