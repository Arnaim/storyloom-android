import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/data/seed_scenarios.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/world_event.dart';
import 'package:storyloom/v2/domain/world_records.dart';
import 'package:storyloom/v2/domain/world_state.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_catalog.dart';

void main() {
  final scenarios = LegacyScenarioCatalog().load();
  final general = scenarios.firstWhere((s) => s.rating == AudienceRating.general);

  test('all frozen scenarios retain complete raw content and stable IDs', () {
    expect(scenarios, hasLength(16));
    expect(scenarios.map((s) => s.id).toSet(), hasLength(16));
    for (var i = 0; i < scenarios.length; i++) {
      final scenario = scenarios[i];
      expect(canonicalJson(scenario.source), canonicalJson(SeedScenarios.all[i]));
      expect(canonicalJson(ScenarioDefinition.fromJson(scenario.toJson()).toJson()),
          canonicalJson(scenario.toJson()));
      final state = WorldState.initial(
        scenario, mode: ExperienceMode.story, playerName: 'Test',
        randomSeed: 17, adultOptIn: scenario.rating == AudienceRating.mature,
      );
      expect(state.actorLocations, hasLength(scenario.actors.length + 1));
      expect(state.locationIds, hasLength(scenario.locations.length));
      expect(state.rpgEnabled, scenario.rpgEnabled);
      expect(state.minute, 0);
      expect(canonicalJson(WorldState.fromJson(state.toJson()).toJson()),
          canonicalJson(state.toJson()));
    }
  });

  test('adult rating requires explicit opt-in; it does not change character data', () {
    final mature = scenarios.firstWhere((s) => s.rating == AudienceRating.mature);
    expect(() => WorldState.initial(
      mature, mode: ExperienceMode.story, playerName: 'Test', randomSeed: 1,
    ), throwsFormatException);
    final accepted = WorldState.initial(
      mature, mode: ExperienceMode.story, playerName: 'Test', randomSeed: 1,
      adultOptIn: true,
    );
    expect(accepted.adultOptIn, isTrue);
    expect(accepted.rating, AudienceRating.mature);
    expect(mature.source['content_rating'], 'mature');
  });

  test('nested scenario JSON is immutable and canonical order is stable', () {
    final nested = <String, Object?>{'z': [{'name': 'Original'}], 'a': true};
    final frozen = jsonObject(nested);
    (nested['z'] as List).clear();
    expect(frozen['z'], hasLength(1));
    expect(() => frozen['a'] = false, throwsUnsupportedError);
    final record = (frozen['z'] as List).single as Map;
    expect(() => record['name'] = 'Changed', throwsUnsupportedError);
    expect(canonicalJson({'b': 2, 'a': 1}), '{"a":1,"b":2}');
  });

  test('reducer replays typed events without mutating its input', () {
    final state = WorldState.initial(
      general, mode: ExperienceMode.livingWorld, playerName: 'Test', randomSeed: 5,
    );
    final actor = general.actors.first.id;
    final other = general.actors[1].id;
    final location = general.locations.first.id;
    final events = [
      WorldEvent.advanceTime(10),
      WorldEvent.moveActor(actor, location),
      WorldEvent.setFact('weather', 'Rain'),
      WorldEvent.setRelationship(RelationshipState(
        from: actor, to: other, dimensions: {'trust': 65},
      )),
      WorldEvent.recordKnowledge(KnowledgeRecord(
        id: 'secret-1', holderId: actor, claim: 'A door exists',
        source: 'observation-1', confidence: 70,
      )),
      WorldEvent.recordMemory(MemoryRecord(
        id: 'promise-1', kind: MemoryKind.promise, ownerId: other,
        text: 'Return tomorrow', importance: 99, evidenceId: 'encounter-1',
      )),
      WorldEvent.schedule(ScheduledWorldEvent(
        id: 'event-1', dueMinute: 25, kind: 'meeting', payload: {'actor': actor},
      )),
      WorldEvent.setRandomState(99),
    ];
    final changed = reduceWorld(state, events);
    final decoded = events.map((e) => WorldEvent.fromJson(e.toJson()));
    expect(canonicalJson(reduceWorld(state, decoded).toJson()),
        canonicalJson(changed.toJson()));
    expect(changed.minute, 10);
    expect(changed.actorLocations[actor], location);
    expect(changed.relationships.values.single.from, actor);
    expect(changed.relationships.values.single.to, other);
    expect(changed.knowledge.values.single.holderId, actor);
    expect(changed.memories.values.single.ownerId, other);
    expect(changed.randomState, 99);
    expect(state.minute, 0);
    expect(state.facts, isEmpty);
    expect(state.relationships, isEmpty);
    expect(state.actorLocations[actor], isNull);
    expect(() => changed.facts['x'] = 'changed', throwsUnsupportedError);
    expect(() => reduceWorld(changed, [WorldEvent.resolveScheduled('event-1')]),
        throwsFormatException);
    final later = reduceWorld(changed, [
      WorldEvent.advanceTime(15), WorldEvent.resolveScheduled('event-1'),
    ]);
    expect(later.scheduled, isEmpty);
    expect(changed.scheduled, hasLength(1));
  });

  test('invalid references and schema versions fail closed', () {
    final state = WorldState.initial(
      general, mode: ExperienceMode.story, playerName: 'Test', randomSeed: 5,
    );
    expect(() => reduceWorld(state, [
      WorldEvent.advanceTime(5), WorldEvent.moveActor('unknown', general.locations.first.id),
    ]), throwsFormatException);
    expect(state.minute, 0);
    expect(() => WorldEvent.advanceTime(0), throwsFormatException);
    expect(() => WorldEvent.fromJson({
      'schema': 999, 'kind': 'advanceTime', 'data': {'minutes': 10},
    }), throwsFormatException);
    expect(() => reduceWorld(state, [
      WorldEvent.recordMemory(MemoryRecord(
        id: 'm', kind: MemoryKind.episodic, ownerId: 'unknown', text: 'Memory',
        importance: 80, evidenceId: 'event',
      )),
    ]), throwsFormatException);
  });
}
