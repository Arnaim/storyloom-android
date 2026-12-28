import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/narrative_director.dart';
import 'package:storyloom/v2/domain/narrative_models.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/social_models.dart';
import 'package:storyloom/v2/domain/world_event.dart';
import 'package:storyloom/v2/domain/world_records.dart';
import 'package:storyloom/v2/domain/world_state.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_catalog.dart';

void main() {
  const director = NarrativeDirector();

  Map<String, Object?> fact(String key, String value) =>
      {'kind': 'factEquals', 'key': key, 'value': value};
  Map<String, Object?> clock(int minute) =>
      {'kind': 'minuteAtLeast', 'key': 'clock', 'minute': minute};

  ScenarioDefinition fixture() => ScenarioDefinition(
    id: 'director-fixture', revision: 1, title: 'Director fixture',
    rating: AudienceRating.general, rpgEnabled: false,
    actors: [ScenarioEntity(id: 'npc:ari', name: 'Ari',
      source: {'character': {'ageYears': 25, 'initialLocationId': 'hall'}})],
    locations: [ScenarioEntity(id: 'hall', name: 'Hall', source: {})],
    source: {'narrativeArcs': [
      {'id': 'mystery', 'kind': 'mystery', 'priority': 90, 'publicTitle': 'Lost map',
        'publicResolution': 'The map has been returned.',
        'steps': [
          {'id': 'clue', 'publicHint': 'Ari may have heard about the map.',
            'completeWhen': [fact('map_found', 'yes')],
            'revealWhen': [{'kind': 'playerKnows', 'key': 'Ari saw the map.'}]},
          {'id': 'return', 'publicHint': 'The map can be returned.',
            'completeWhen': [fact('map_returned', 'yes')]},
        ]},
      {'id': 'festival', 'kind': 'personal', 'priority': 40, 'publicTitle': 'Festival',
        'failWhen': [clock(60)],
        'publicFailure': 'The festival window has closed.',
        'outcomeRevealWhen': [{'kind': 'playerAt', 'key': 'hall'}],
        'steps': [{'id': 'prepare', 'publicHint': 'Festival preparations are open.',
          'completeWhen': [fact('festival_prepared', 'yes')]}]},
      {'id': 'private', 'kind': 'conflict', 'activateWhen': [fact('private_trigger', 'SECRET_VALUE')],
        'steps': [{'id': 'secret', 'publicHint': 'PRIVATE_HOOK',
          'completeWhen': [fact('private_done', 'yes')]}]},
    ]},
  );

  WorldState genesis(ScenarioDefinition scenario, {ExperienceMode mode = ExperienceMode.story}) =>
      WorldState.initial(scenario, mode: mode, playerName: 'Player', randomSeed: 1);

  WorldState turn(ScenarioDefinition scenario, WorldState state, int revision,
      {PlayerAction? action, List<WorldEvent> events = const []}) {
    final planned = reduceWorld(state, events);
    final next = director.advance(scenario: scenario, before: state, planned: planned,
      action: action ?? PlayerAction.continueStory(), revision: revision,
      evidenceId: 'turn:$revision');
    return reduceWorld(planned, [WorldEvent.setNarrative(next)]);
  }

  test('all legacy scenarios retain frozen source and receive pacing without forced forks', () {
    final catalog = LegacyScenarioCatalog().load();
    expect(catalog, hasLength(16));
    for (final scenario in catalog) {
      final original = canonicalJson(scenario.toJson());
      final initial = WorldState.initial(scenario, mode: ExperienceMode.story,
        playerName: 'Player', randomSeed: 1, adultOptIn: scenario.rating == AudienceRating.mature);
      expect(initial.toJson().containsKey('narrative'), isFalse);
      final opened = turn(scenario, initial, 1, action: PlayerAction.opening());
      expect(opened.narrative?.pace, NarrativePace.opening);
      expect(opened.narrative?.arcs, isEmpty);
      final next = turn(scenario, opened, 2, action: PlayerAction.say('Hello.'));
      expect(next.narrative?.pace, NarrativePace.dialogue);
      expect(director.guidance(scenario, next).containsKey('optionalOpportunity'), isFalse);
      expect(canonicalJson(scenario.toJson()), original);
      expect(next.facts, isEmpty);
    }
  });

  test('parallel arcs activate independently, advance at most one step, and resolve by facts', () {
    final scenario = fixture();
    var state = turn(scenario, genesis(scenario), 1, action: PlayerAction.opening());
    expect(state.narrative?.arcs['mystery']?.status, ArcStatus.active);
    expect(state.narrative?.arcs['festival']?.status, ArcStatus.active);
    expect(state.narrative?.arcs['private']?.status, ArcStatus.dormant);
    state = turn(scenario, state, 2, events: [
      WorldEvent.setFact('map_found', 'yes'), WorldEvent.setFact('map_returned', 'yes'),
    ]);
    expect(state.narrative?.arcs['mystery']?.step, 1);
    expect(state.narrative?.arcs['mystery']?.status, ArcStatus.active);
    state = turn(scenario, state, 3);
    expect(state.narrative?.arcs['mystery']?.status, ArcStatus.resolved);
    expect(state.narrative?.arcs['festival']?.status, ArcStatus.active);
    expect(state.narrative?.pace, NarrativePace.aftermath);
    expect(canonicalJson(director.guidance(scenario, state)), contains('The map has been returned.'));
    expect(state.actorLocations['player'], isNull);
  });

  test('offers respect reveal scope and rotate with spacing instead of spamming', () {
    final scenario = fixture();
    var state = turn(scenario, genesis(scenario), 1, action: PlayerAction.opening());
    state = turn(scenario, state, 2, events: [
      WorldEvent.recordKnowledge(KnowledgeRecord(id: 'private', holderId: 'npc:ari',
        claim: 'Ari saw the map.', source: 'test', confidence: 90)),
    ]);
    state = turn(scenario, state, 3);
    expect(state.narrative?.offeredArcId, isNull);
    state = turn(scenario, state, 4);
    expect(state.narrative?.offeredArcId, 'festival');
    state = turn(scenario, state, 5, events: [
      WorldEvent.recordKnowledge(KnowledgeRecord(id: 'public', holderId: 'player',
        claim: 'Ari saw the map.', source: 'test', confidence: 80)),
    ]);
    expect(state.narrative?.offeredArcId, isNull);
    state = turn(scenario, state, 6);
    expect(state.narrative?.offeredArcId, isNull);
    state = turn(scenario, state, 7);
    expect(state.narrative?.offeredArcId, 'mystery');
    final guidance = canonicalJson(director.guidance(scenario, state));
    expect(guidance, contains('Ari may have heard about the map.'));
    expect(guidance, isNot(contains('map_returned')));
    expect(guidance, isNot(contains('PRIVATE_HOOK')));
    expect(guidance, isNot(contains('SECRET_VALUE')));
  });

  test('deferring an opportunity is local, but does not stop a later world deadline', () {
    final scenario = fixture();
    final opened = turn(scenario, genesis(scenario), 1, action: PlayerAction.opening());
    final action = PlayerAction.chooseArc('festival', ArcChoice.defer);
    expect(canonicalJson(PlayerAction.fromJson(action.toJson()).toJson()), canonicalJson(action.toJson()));
    final deferred = turn(scenario, opened, 2, action: action);
    expect(deferred.minute, opened.minute);
    expect(deferred.narrative?.arcs['festival']?.deferred, isTrue);
    expect(opened.narrative?.arcs['festival']?.deferred, isFalse);
    final resumed = turn(scenario, deferred, 3, action: PlayerAction.chooseArc('festival', ArcChoice.resume));
    expect(resumed.narrative?.arcs['festival']?.deferred, isFalse);
    final expired = turn(scenario, deferred, 3, action: PlayerAction.wait(60),
      events: [WorldEvent.advanceTime(60), WorldEvent.setFact('festival_prepared', 'yes')]);
    expect(expired.narrative?.arcs['festival']?.status, ArcStatus.failed);
    expect(expired.narrative?.arcs['festival']?.deferred, isFalse);
    expect(expired.narrative?.offeredArcId, isNull);
    expect(expired.narrative?.pace, NarrativePace.quiet);
    expect(expired.narrative?.lastBeatRevision, opened.narrative?.lastBeatRevision);
    expect(director.guidance(scenario, expired).containsKey('establishedPublicOutcomes'), isFalse);
    final witnessed = turn(scenario, deferred, 3, action: PlayerAction.wait(60), events: [
      WorldEvent.advanceTime(60), WorldEvent.moveActor('player', 'hall'),
    ]);
    expect(canonicalJson(director.guidance(scenario, witnessed)), contains('The festival window has closed.'));
    expect(witnessed.narrative?.pace, NarrativePace.aftermath);
    expect(() => turn(scenario, expired, 4, action: PlayerAction.chooseArc('festival', ArcChoice.resume)),
      throwsFormatException);
  });

  test('hidden arc transitions do not alter public pacing or opportunity spacing', () {
    final scenario = fixture();
    var state = turn(scenario, genesis(scenario), 1, action: PlayerAction.opening());
    state = turn(scenario, state, 2, events: [WorldEvent.setFact('private_trigger', 'SECRET_VALUE')]);
    expect(state.narrative?.arcs['private']?.status, ArcStatus.active);
    expect(state.narrative?.pace, NarrativePace.quiet);
    expect(state.narrative?.lastBeatRevision, 1);
    state = turn(scenario, state, 3, events: [WorldEvent.setFact('private_done', 'yes')]);
    expect(state.narrative?.arcs['private']?.status, ArcStatus.resolved);
    expect(state.narrative?.pace, NarrativePace.quiet);
    expect(state.narrative?.lastBeatRevision, 1);
    state = turn(scenario, state, 4);
    expect(state.narrative?.offeredArcId, 'festival');
    expect(canonicalJson(director.guidance(scenario, state)), isNot(contains('PRIVATE_HOOK')));
  });

  test('negative social pacing requires player involvement or witnessed co-location', () {
    final original = fixture();
    final scenario = ScenarioDefinition(
      id: original.id, revision: original.revision, title: original.title,
      rating: original.rating, rpgEnabled: original.rpgEnabled,
      actors: [...original.actors, ScenarioEntity(id: 'npc:bea', name: 'Bea', source: {})],
      locations: [...original.locations, ScenarioEntity(id: 'garden', name: 'Garden', source: {})],
      source: original.source,
    );
    final opened = turn(scenario, genesis(scenario), 1, action: PlayerAction.opening());
    WorldEvent argument(String to) => WorldEvent.socialInteraction(SocialInteraction(
      from: 'npc:ari', to: to, signal: SocialSignal.insult, revision: 2,
      evidenceId: 'turn:argument',
      policy: SocialPolicy(traits: SocialTraits(), compatibility: 50, romanceEligible: false),
    ));
    WorldState scene({String? playerLocation, String target = 'npc:bea'}) =>
        turn(scenario, opened, 2, action: PlayerAction.wait(1), events: [
          WorldEvent.advanceTime(1),
          WorldEvent.moveActor('npc:ari', 'hall'),
          WorldEvent.moveActor('npc:bea', 'hall'),
          if (playerLocation != null) WorldEvent.moveActor('player', playerLocation),
          argument(target),
        ]);
    for (final unseen in [scene(), scene(playerLocation: 'garden')]) {
      expect(unseen.narrative?.pace, NarrativePace.quiet);
      expect(unseen.narrative?.lastBeatRevision, opened.narrative?.lastBeatRevision);
    }
    expect(scene(playerLocation: 'hall').narrative?.pace, NarrativePace.tension);
    expect(scene(playerLocation: 'hall', target: 'player').narrative?.pace, NarrativePace.tension);
  });

  test('quiet turns and character mode never force new opportunities', () {
    final scenario = fixture();
    var state = turn(scenario, genesis(scenario), 1, action: PlayerAction.opening());
    for (var i = 2; i <= 12; i++) {
      state = turn(scenario, state, i, action: PlayerAction.wait(1), events: [WorldEvent.advanceTime(1)]);
      expect(state.narrative?.pace, NarrativePace.quiet);
      expect(state.narrative?.offeredArcId, isNull);
    }
    var pair = turn(scenario, genesis(scenario, mode: ExperienceMode.character), 1,
      action: PlayerAction.opening());
    for (var i = 2; i <= 12; i++) {
      pair = turn(scenario, pair, i);
      expect(pair.narrative?.offeredArcId, isNull);
    }
  });

  test('narrative state replay is deterministic and never changes canonical world facts', () {
    final scenario = fixture();
    final before = genesis(scenario);
    final next = director.advance(scenario: scenario, before: before, planned: before,
      action: PlayerAction.opening(), revision: 1, evidenceId: 'turn:opening');
    final event = WorldEvent.setNarrative(next);
    final a = reduceWorld(before, [event]);
    final b = reduceWorld(before, [WorldEvent.fromJson(event.toJson())]);
    expect(canonicalJson(a.toJson()), canonicalJson(b.toJson()));
    expect(canonicalJson(WorldState.fromJson(a.toJson()).toJson()), canonicalJson(a.toJson()));
    expect(a.facts, before.facts);
    expect(a.actorLocations, before.actorLocations);
    expect(a.relationships, before.relationships);
    expect(a.minute, before.minute);
    expect(() => reduceWorld(a, [event]), throwsFormatException);
  });

  test('bad scenario references and duplicate arcs are rejected before generation', () {
    final original = fixture();
    final raw = original.toJson();
    final invalid = ScenarioDefinition.fromJson({
      ...raw, 'source': {'narrativeArcs': [
        {'id': 'bad', 'steps': [
          {'id': 'step', 'completeWhen': [{'kind': 'playerAt', 'key': 'missing'}]},
        ]},
      ]},
    });
    expect(() => narrativeArcs(invalid), throwsFormatException);
    final duplicate = ScenarioDefinition.fromJson({
      ...raw, 'source': {'narrativeArcs': [
        {'id': 'dup', 'steps': [{'id': 'step', 'completeWhen': [clock(10)]}]},
        {'id': 'dup', 'steps': [{'id': 'step', 'completeWhen': [clock(10)]}]},
      ]},
    });
    expect(() => narrativeArcs(duplicate), throwsFormatException);
  });
}
