import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/presentation/built_in_story_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const id = BuiltInStoryArt.arcanum;
  const root = 'assets/storyloom_v2/arcanum/';
  const portraits = {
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
  const backgrounds = {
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
  final paths = {
    '${root}cover.webp',
    ...portraits.values.map((name) => '$root$name'),
    ...backgrounds.values.map((name) => '$root$name'),
  };

  test('Arcanum resolves every canonical location and principal NPC', () {
    expect(BuiltInStoryArt.supports(id), isTrue);
    expect(BuiltInStoryArt.cover(id, paths), '${root}cover.webp');
    expect(BuiltInStoryArt.hasSceneArt(id, paths), isTrue);
    for (final location in backgrounds.entries) {
      expect(
        BuiltInStoryArt.background(id, location.key, paths),
        '$root${location.value}',
      );
      for (final actor in portraits.entries) {
        expect(
          BuiltInStoryArt.portrait(
            scenarioId: id,
            speakerId: actor.key,
            actorLocations: {
              'player': location.key,
              actor.key: location.key,
            },
            available: paths,
          ),
          '$root${actor.value}',
        );
      }
    }
  });

  test('missing, remote, unsupported and cross-story art falls back', () {
    expect(BuiltInStoryArt.hasSceneArt(id, const {}), isFalse);
    expect(BuiltInStoryArt.cover(id, const {}), isNull);
    expect(BuiltInStoryArt.background(id, 'loc:arrival', const {}), isNull);
    expect(BuiltInStoryArt.background(id, 'loc:market', paths), isNull);
    expect(
      BuiltInStoryArt.cover(BuiltInStoryArt.unhurried, paths),
      isNull,
    );
    expect(BuiltInStoryArt.hasSceneArt('legacy:arcanum-academy', paths), isFalse);
    for (final speaker in [
      'npc:elena',
      'npc:valeria',
      'npc:flynn',
      'npc:matthias',
      'npc:registrar',
      'player',
      null,
    ]) {
      expect(
        BuiltInStoryArt.portrait(
          scenarioId: id,
          speakerId: speaker,
          actorLocations: {'player': 'loc:arrival', 'npc:elena': 'loc:garden'},
          available: paths,
        ),
        isNull,
      );
    }
    expect(
      BuiltInStoryArt.portrait(
        scenarioId: id,
        speakerId: 'npc:elena',
        actorLocations: {'player': 'loc:arrival', 'npc:elena': 'loc:arrival'},
        available: const {},
      ),
      isNull,
    );
  });

  test('installed Arcanum pack is either absent or complete and decodable',
      () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final available = manifest.listAssets().toSet();
    final actual = available.where((path) =>
        path.startsWith(root) && path.endsWith('.webp')).toSet();
    if (actual.isEmpty) {
      expect(BuiltInStoryArt.hasSceneArt(id, available), isFalse);
      expect(BuiltInStoryArt.cover(id, available), isNull);
      return;
    }
    expect(actual, equals(paths));
    for (final path in paths) {
      final bytes = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          final width = path.contains('/bg_') ? 1280 :
              path.endsWith('/cover.webp') ? 960 : 448;
          final height = path.contains('/bg_') ? 720 :
              path.endsWith('/cover.webp') ? 1200 : 448;
          expect(frame.image.width, width, reason: path);
          expect(frame.image.height, height, reason: path);
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    }
  });
}
