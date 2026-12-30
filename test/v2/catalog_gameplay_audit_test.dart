import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/application/character_engine.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/rpg_engine.dart';
import 'package:storyyou/v2/domain/rpg_models.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/world_event.dart';
import 'package:storyyou/v2/domain/world_state.dart';
import 'package:storyyou/v2/domain/simulation_models.dart';
import 'package:storyyou/v2/infrastructure/built_in_scenario_catalog.dart';

void main() {
  final latest = BuiltInScenarioCatalog.load()
      .where((scenario) => !BuiltInScenarioCatalog.isRetired(scenario.id)).toList();
  final originals = {
    for (final definition in BuiltInScenarioCatalog.allRevisions())
      if (definition.revision == 1) definition.id: definition,
  };
  const engine = RpgEngine();

  test('fourteen gameplay editions preserve canonical IDs and first editions', () {
    expect(latest, hasLength(14));
    expect(latest.every((scenario) => scenario.revision == 3), isTrue);
    expect(latest.every(BuiltInScenarioCatalog.matches), isTrue);
    expect(latest.every((scenario) => BuiltInScenarioCatalog.matches(originals[scenario.id]!)), isTrue);
    expect(latest.where((scenario) => RpgDefinition.fromScenario(scenario)!.companions.isNotEmpty),
      hasLength(8));
    expect(latest.expand((scenario) => RpgDefinition.fromScenario(scenario)!.checks.values)
      .where((check) => check.combat), hasLength(4));
  });

  for (final scenario in latest) {
    test('${scenario.id}: finite supplies, earned gear and unchanged core story', () {
      final original = originals[scenario.id]!;
      final previous = RpgDefinition.fromScenario(original)!;
      final rules = RpgDefinition.fromScenario(scenario)!;
      expect(scenario.title, original.title);
      expect(canonicalJson(scenario.actors.map((actor) => actor.toJson()).toList()),
        canonicalJson(original.actors.map((actor) => actor.toJson()).toList()));
      expect(canonicalJson(scenario.locations.map((location) => location.toJson()).toList()),
        canonicalJson(original.locations.map((location) => location.toJson()).toList()));
      final unchanged = Map<String, Object?>.of(scenario.source)
        ..remove('rpg')..remove('worldSimulation')
        ..remove('opening_scene')..remove('narrator_style');
      final oldUnchanged = Map<String, Object?>.of(original.source)
        ..remove('rpg')..remove('worldSimulation')
        ..remove('opening_scene')..remove('narrator_style');
      expect(canonicalJson(unchanged), canonicalJson(oldUnchanged));
      expect(canonicalJson(jsonObject(scenario.source['worldSimulation'])['tasks']),
        canonicalJson(jsonObject(original.source['worldSimulation'])['tasks']));
      WorldSimulationDefinition.fromScenario(scenario);
      expect(rules.checks.keys, containsAll(previous.checks.keys));
      for (final entry in previous.checks.entries) {
        final updated = rules.checks[entry.key]!;
        final old = entry.value;
        expect(updated.dc, old.dc);
        expect(updated.minutes, old.minutes);
        expect(updated.costs, old.costs);
        expect(updated.requiresFacts, old.requiresFacts);
        expect(updated.success.facts, old.success.facts);
        expect(updated.failure.facts, old.failure.facts);
        expect(updated.success.xp, old.success.xp);
        expect(updated.failure.xp, old.failure.xp);
      }
      expect(rules.recipes, hasLength(2));
      expect(rules.items['m14f-tool']!.initial, 0);
      expect(rules.items['m14f-component']!.initial, 0);
      expect(rules.checks['m14f-follow-up']!.minLevel, 2);
      expect(rules.checks['m14f-follow-up']!.maxAttempts, 1);
      for (final recipe in rules.recipes.values) {
        expect(recipe.ingredients, isNotEmpty);
        expect(recipe.outputs.keys.any(recipe.ingredients.containsKey), isFalse);
      }
      // A controlled, legal RPG fixture tests actual exchanges; this is not
      // a claim that every travel route has been played through.
      final recipe = rules.recipes['m14f-prepare-provisions']!;
      final initial = WorldState.initial(scenario, mode: ExperienceMode.story,
        playerName: 'Audit player', randomSeed: 1,
        adultOptIn: scenario.rating == AudienceRating.mature);
      final located = reduceWorld(initial, [
        WorldEvent.moveActor('player', recipe.locationId!),
      ]);
      final before = reduceWorld(located, engine.bootstrap(scenario, located, 1));
      final command = RpgCommand.craft(recipe.id);
      final minutes = engine.actionMinutes(scenario, before, command);
      final clocked = reduceWorld(before, [WorldEvent.advanceTime(minutes)]);
      final crafted = reduceWorld(clocked, engine.planCommand(scenario, clocked,
        command: command, revision: 1, requestId: 'catalog-supply'));
      expect(crafted.rpg!.inventory['m14f-provisions'], 0);
      final output = recipe.outputs.keys.single;
      expect(crafted.rpg!.inventory[output], before.rpg!.inventory[output]! + 1);
      expect(crafted.rpg!.xp, 0);
      expect(crafted.randomState, before.randomState);
      expect(() => engine.actionMinutes(scenario, crafted, command), throwsFormatException);
      expect(() => engine.actionMinutes(scenario, before,
        RpgCommand.equip('m14f-tool')), throwsFormatException);
      final gear = rules.items['m14f-tool']!.equipment!;
      expect(gear.skillBonuses.values.single, 2);
      expect(rules.skillModifier(gear.skillBonuses.keys.single, 1, {gear.slot: 'm14f-tool'}),
        greaterThan(rules.skillModifier(gear.skillBonuses.keys.single, 1, const {})));
    });

    if (RpgDefinition.fromScenario(scenario)!.companions.isNotEmpty) {
      test('${scenario.id}: authored cooperation offer and local assistance gate', () {
        final rules = RpgDefinition.fromScenario(scenario)!;
        final companion = rules.companions.values.single;
        final offer = rules.checks['m14f-read-offer']!;
        final initial = WorldState.initial(scenario, mode: ExperienceMode.story,
          playerName: 'Audit player', randomSeed: 1,
          adultOptIn: scenario.rating == AudienceRating.mature);
        final characters = reduceWorld(initial,
          const CharacterEngine().bootstrap(scenario, initial, 1));
        final local = reduceWorld(characters, [
          WorldEvent.moveActor('player', offer.locationId!),
          WorldEvent.moveActor(companion.actorId, offer.locationId!),
        ]);
        var state = reduceWorld(local, engine.bootstrap(scenario, local, 1));
        final recruit = RpgCommand.recruit(companion.actorId);
        expect(() => engine.actionMinutes(scenario, state, recruit), throwsFormatException);
        WorldState perform(RpgCommand command, int revision) {
          final time = engine.actionMinutes(scenario, state, command);
          final clocked = reduceWorld(state, [WorldEvent.advanceTime(time)]);
          return reduceWorld(clocked, engine.planCommand(scenario, clocked,
            command: command, revision: revision, requestId: 'catalog-$revision'));
        }
        state = perform(RpgCommand.check(offer.id), 1);
        expect(state.facts['m14f-cooperation-offer'], 'recorded');
        expect(state.rpg!.party, isEmpty);
        state = perform(recruit, 2);
        expect(state.rpg!.party, [companion.actorId]);
        final supported = rules.checks.values.singleWhere((check) => check.allowSupport);
        final solo = rules.checkModifier(supported, state.rpg!);
        expect(rules.checkModifier(supported, state.rpg!, assistantId: companion.actorId),
          greaterThan(solo));
        final remote = scenario.locations.firstWhere((location) => location.id != offer.locationId);
        state = reduceWorld(state, [WorldEvent.moveActor(companion.actorId, remote.id)]);
        expect(engine.companionAvailable(state, companion), isFalse);
        state = perform(RpgCommand.dismiss(companion.actorId), 3);
        expect(state.rpg!.party, isEmpty);
      });
    }
  }
}
