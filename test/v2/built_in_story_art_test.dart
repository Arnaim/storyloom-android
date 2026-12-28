import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/presentation/built_in_story_art.dart';

void main() {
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
