import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/infrastructure/built_in_scenario_catalog.dart';
import 'package:storyloom/v2/presentation/built_in_story_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final scenarios = BuiltInScenarioCatalog.load()
      .where((scenario) => !BuiltInScenarioCatalog.isRetired(scenario.id))
      .toList();

  test('all 191 planned art paths belong to exact canonical launch IDs', () {
    expect(scenarios, hasLength(14));
    final all = <String>{};
    for (final scenario in scenarios) {
      final id = scenario.id;
      expect(BuiltInStoryArt.supports(id), isTrue, reason: id);
      final paths = BuiltInStoryArt.expectedAssets(id);
      final found = <String>{};
      final cover = BuiltInStoryArt.cover(id, paths);
      if (cover != null) found.add(cover);
      expect(cover == null, id == 'legacy:summoned-together');
      for (final location in scenario.locations) {
        final bg = BuiltInStoryArt.background(id, location.id, paths);
        if (bg != null) found.add(bg);
      }
      for (final actor in scenario.actors) {
        final portrait = BuiltInStoryArt.publicPortrait(id, actor.id, paths);
        if (portrait == null) continue;
        found.add(portrait);
        for (final location in scenario.locations) {
          expect(BuiltInStoryArt.portrait(
            scenarioId: id, speakerId: actor.id,
            actorLocations: {'player': location.id, actor.id: location.id},
            available: paths,
          ), portrait);
          expect(BuiltInStoryArt.portrait(
            scenarioId: id, speakerId: actor.id,
            actorLocations: {'player': location.id, actor.id: 'loc:absent'},
            available: paths,
          ), isNull);
        }
        expect(BuiltInStoryArt.portrait(
          scenarioId: id, speakerId: actor.id,
          actorLocations: const {}, available: paths,
        ), isNull);
      }
      expect(found, paths, reason: id);
      expect(all.intersection(paths), isEmpty, reason: id);
      all.addAll(paths);
      expect(BuiltInStoryArt.hasSceneArt(id, const {}), isFalse);
      expect(BuiltInStoryArt.cover(id, const {}), isNull);
      expect(BuiltInStoryArt.background(id, 'loc:unmapped', paths), isNull);
      expect(BuiltInStoryArt.publicPortrait(id, 'npc:unmapped', paths), isNull);
    }
    expect(all, hasLength(191));
    expect(BuiltInStoryArt.expectedAssets('custom:other'), isEmpty);
    expect(BuiltInStoryArt.expectedAssets('legacy:bullies-isekai'), isEmpty);
  });

  test('installed runtime artwork is complete for the installed scope and decodes', () async {
    final bundle = await AssetManifest.loadFromAssetBundle(rootBundle);
    final available = bundle.listAssets().toSet();
    final expected = {
      for (final scenario in scenarios)
        ...BuiltInStoryArt.expectedAssets(scenario.id),
    };
    final installed = expected.intersection(available);
    final existing = BuiltInStoryArt.expectedAssets(BuiltInStoryArt.unhurried);
    // The mapping-only staging commit must still build with the original art.
    // Once any new pack is installed, the complete pinned bundle is required.
    expect(installed, installed.difference(existing).isEmpty ? existing : expected);
    for (final path in installed) {
      final bytes = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        targetWidth: 64,
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          expect(frame.image.width, greaterThan(0), reason: path);
          expect(frame.image.height, greaterThan(0), reason: path);
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    }
  });
}
