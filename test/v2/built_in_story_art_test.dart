import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/presentation/built_in_story_art.dart';
import 'package:storyyou/v2/presentation/material_compat.dart';
import 'package:storyyou/v2/presentation/reader_scene_artwork.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const id = BuiltInStoryArt.unhurried;
  const root = 'assets/storyloom_v2/unhurried/';
  const lyra = '${root}portrait_lyra.webp';
  const market = '${root}bg_market.webp';
  const ford = '${root}bg_ford.webp';
  const cover = '${root}cover.webp';
  const installed = {lyra, market, ford, cover};

  test('scene location and directed speaker are independent art keys', () {
    for (final place in ['loc:market', 'loc:ford']) {
      expect(BuiltInStoryArt.portrait(
        scenarioId: id,
        speakerId: 'npc:lyra',
        actorLocations: {'player': place, 'npc:lyra': place},
        available: installed,
      ), lyra);
    }
    expect(BuiltInStoryArt.background(id, 'loc:market', installed), market);
    expect(BuiltInStoryArt.background(id, 'loc:ford', installed), ford);
    expect(BuiltInStoryArt.cover(id, installed), cover);
  });

  test('Brynn uses only her replacement portrait for the stable actor ID', () {
    const brynn = '${root}portrait_brynn.webp';
    const obsolete = '${root}portrait_brann.webp';
    const locations = {'player': 'loc:waystation', 'npc:brann': 'loc:waystation'};
    expect(BuiltInStoryArt.portrait(
      scenarioId: id,
      speakerId: 'npc:brann',
      actorLocations: locations,
      available: {brynn, obsolete},
    ), brynn);
    expect(BuiltInStoryArt.portrait(
      scenarioId: id,
      speakerId: 'npc:brann',
      actorLocations: locations,
      available: {obsolete},
    ), isNull);
  });

  test('all installed Unhurried artwork resolves and decodes', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final available = manifest.listAssets().toSet();
    const backgrounds = {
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
    const portraits = {
      'npc:lyra': 'portrait_lyra.webp',
      'npc:nemi': 'portrait_nemi.webp',
      'npc:eira': 'portrait_eira.webp',
      'npc:mavi': 'portrait_mavi.webp',
      'npc:brann': 'portrait_brynn.webp',
    };
    expect(BuiltInStoryArt.cover(id, available), cover);
    expect(available, isNot(contains('${root}portrait_brann.webp')));
    for (final location in backgrounds.entries) {
      expect(BuiltInStoryArt.background(id, location.key, available),
          '$root${location.value}');
      for (final actor in portraits.entries) {
        expect(BuiltInStoryArt.portrait(
          scenarioId: id,
          speakerId: actor.key,
          actorLocations: {'player': location.key, actor.key: location.key},
          available: available,
        ), '$root${actor.value}');
      }
    }
    final paths = [
      cover,
      ...backgrounds.values.map((name) => '$root$name'),
      ...portraits.values.map((name) => '$root$name'),
    ];
    for (final path in paths) {
      final bytes = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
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

  testWidgets('unmapped current scene never displays an empty artwork frame', (tester) async {
    final available = (await tester.runAsync(() => StoryArtBundle.available))!;
    expect(BuiltInStoryArt.hasSceneArt(id, available), isTrue);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(
      body: ReaderSceneArtwork(
        scenarioId: id, locationName: 'Unmapped location',
        actorLocations: {'player': 'loc:unmapped'},
      ),
    )));
    await tester.pumpAndSettle();
    expect(find.byType(AspectRatio), findsNothing);
    expect(find.byType(Image), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('scene preview is bounded on a short phone and can expand explicitly', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final available = (await tester.runAsync(() => StoryArtBundle.available))!;
    expect(available, contains(market));
    expect(StoryArtBundle.resolved, same(available));
    expect(BuiltInStoryArt.background(id, 'loc:market', available), market);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Center(
      child: ReaderSceneArtwork(
        scenarioId: id, locationName: 'Market',
        actorLocations: {'player': 'loc:market'},
      ),
    ))));
    await tester.pumpAndSettle();
    final preview = find.byKey(const ValueKey('reader-scene-preview'));
    expect(preview, findsOneWidget);
    expect(find.byKey(const ValueKey(market)), findsOneWidget);
    expect(tester.getSize(preview).height, lessThanOrEqualTo(137));
    await tester.tap(find.byKey(const ValueKey('reader-expand-art')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reader-scene-dialog')), findsOneWidget);
    await tester.tap(find.byTooltip('Close artwork'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reader-scene-dialog')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fixed backdrop does not scroll and switches independently of portraits', (tester) async {
    await tester.runAsync(() => StoryArtBundle.available);
    Widget app(String? location, bool background, bool portraits) => MaterialApp(
      home: Scaffold(body: ReaderSceneBackdrop(
        scenarioId: id, locationId: location, enabled: background,
        builder: (context, hasBackground) => SingleChildScrollView(
          key: const ValueKey('test-chat-scroll'),
          child: Column(children: [
            Text(hasBackground ? 'Backdrop on' : 'Backdrop off'),
            if (portraits) const ReaderSpeakerPortrait(scenarioId: id, actorId: 'npc:lyra'),
            const SizedBox(height: 1600),
          ]),
        ),
      )),
    );
    await tester.pumpWidget(app('loc:market', true, true));
    await tester.pumpAndSettle();
    final bg = find.byKey(const ValueKey('reader-fixed-background'));
    final speaker = find.byKey(const ValueKey('reader-speaker-npc:lyra'));
    expect(bg, findsOneWidget);
    expect(speaker, findsOneWidget);
    expect((tester.widget<Image>(bg).image as ResizeImage).imageProvider,
        isA<AssetImage>().having((image) => image.assetName, 'asset', market));
    final position = tester.getTopLeft(bg);
    await tester.drag(find.byKey(const ValueKey('test-chat-scroll')), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(bg), position);
    await tester.pumpWidget(app('loc:ford', true, true));
    await tester.pumpAndSettle();
    expect((tester.widget<Image>(bg).image as ResizeImage).imageProvider,
        isA<AssetImage>().having((image) => image.assetName, 'asset', ford));
    await tester.pumpWidget(app('loc:ford', false, true));
    await tester.pumpAndSettle();
    expect(bg, findsNothing);
    expect(speaker, findsOneWidget);
    await tester.pumpWidget(app('loc:market', true, false));
    await tester.pumpAndSettle();
    expect(bg, findsOneWidget);
    expect(speaker, findsNothing);
    await tester.pumpWidget(app('loc:missing', true, true));
    await tester.pumpAndSettle();
    expect(bg, findsNothing);
    expect(find.text('Backdrop off'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('absent actors, unknown actors, and missing locations use fallback', () {
    for (final target in ['npc:lyra', 'npc:unknown', null]) {
      expect(BuiltInStoryArt.portrait(
        scenarioId: id,
        speakerId: target,
        actorLocations: {'player': 'loc:market', 'npc:lyra': 'loc:ford'},
        available: installed,
      ), isNull);
    }
    expect(BuiltInStoryArt.background(id, 'loc:inn', installed), isNull);
    expect(BuiltInStoryArt.cover(id, const {}), isNull);
    expect(BuiltInStoryArt.hasSceneArt(id, const {}), isFalse);
    expect(BuiltInStoryArt.hasSceneArt(id, installed), isTrue);
    expect(BuiltInStoryArt.hasSceneArt('custom:other', installed), isFalse);
    expect(BuiltInStoryArt.background('custom:other', 'loc:market', installed), isNull);
  });
}
