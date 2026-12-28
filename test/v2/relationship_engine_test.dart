import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/character_engine.dart';
import 'package:storyloom/v2/application/relationship_engine.dart';
import 'package:storyloom/v2/application/turn_journal.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/social_models.dart';
import 'package:storyloom/v2/domain/social_policy.dart';
import 'package:storyloom/v2/domain/social_rules.dart';
import 'package:storyloom/v2/domain/world_event.dart';
import 'package:storyloom/v2/domain/world_records.dart';
import 'package:storyloom/v2/domain/world_state.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_catalog.dart';

void main() {
  const engine = RelationshipEngine();
  const characters = CharacterEngine();
  final ai = AiProfile(id: 'free', provider: AiProvider.openRouter,
    model: 'openrouter/free', freeOnly: true);

  ScenarioDefinition fixture({int? playerAge = 25, int? secondAge = 27,
    bool allowRomance = true, bool compatible = true}) => ScenarioDefinition(
    id: 'social', revision: 1, title: 'Social fixture',
    rating: AudienceRating.mature, rpgEnabled: false,
    actors: [
      ScenarioEntity(id: 'a', name: 'Ari', source: {'character': {
        'ageYears': 25, 'initialLocationId': 'hall', 'values': ['loyalty'],
        'social': {'openness': 80, 'warmth': 80, 'caution': 20,
          'forgiveness': 80, 'romancePace': 100},
      }}),
      ScenarioEntity(id: 'b', name: 'Bo', source: {'character': {
        'ageYears': ?secondAge,
        'initialLocationId': 'hall',
        'values': [compatible ? 'loyalty' : 'ambition'],
        'social': {'openness': 20, 'warmth': 20, 'caution': 80,
          'forgiveness': 20, 'romancePace': 0},
      }}),
      ScenarioEntity(id: 'c', name: 'Cleo', source: {'character': {
        'ageYears': 30, 'initialLocationId': 'garden',
      }}),
    ],
    locations: [
      ScenarioEntity(id: 'hall', name: 'Hall', source: {}),
      ScenarioEntity(id: 'garden', name: 'Garden', source: {}),
    ],
    source: {'romanceEnabled': allowRomance, 'playerSocial': {
      'ageYears': ?playerAge,
      'values': ['loyalty'],
    }},
  );

  WorldState initial(ScenarioDefinition scenario) {
    final state = WorldState.initial(scenario, mode: ExperienceMode.livingWorld,
      playerName: 'Player', randomSeed: 1, adultOptIn: true);
    return reduceWorld(state, [...characters.bootstrap(scenario, state, 1),
      WorldEvent.moveActor('player', 'hall')]);
  }

  TurnIntent intent(String id, int head, PlayerAction action) => TurnIntent(
    requestId: id, sourceId: 'root', expectedHead: head, action: action, profile: ai,
  );

  WorldState apply(ScenarioDefinition scenario, WorldState state, String from, String to,
      SocialSignal signal, int revision, {int advance = 0}) {
    final timed = advance == 0 ? state : reduceWorld(state, [WorldEvent.advanceTime(advance)]);
    final event = engine.interaction(scenario, timed, from: from, to: to,
      signal: signal, revision: revision, evidenceId: 'turn:$revision');
    return reduceWorld(timed, [event]);
  }

  RelationshipState getEdge(WorldState state, String from, String to) => engine.edge(state, from, to)!;

  test('old score-only relationship records remain readable and replay compatible', () {
    final scenario = fixture();
    final old = {'from': 'a', 'to': 'b', 'dimensions': {'trust': 65}};
    final edge = RelationshipState.fromJson(old);
    expect(canonicalJson(edge.toJson()), canonicalJson(old));
    final before = reduceWorld(initial(scenario), [WorldEvent.setRelationship(edge)]);
    final next = apply(scenario, before, 'a', 'b', SocialSignal.conversation, 1);
    expect(getEdge(next, 'a', 'b').dimensions['trust'], 65);
    expect(getEdge(next, 'a', 'b').social?.stance, RomanticStance.neutral);
    expect(() => reduceWorld(next, [WorldEvent.setRelationship(edge)]), throwsFormatException);
    expect(getEdge(before, 'a', 'b').social, isNull);
    expect(canonicalJson(WorldState.fromJson(next.toJson()).toJson()), canonicalJson(next.toJson()));
  });

  test('hundreds of neutral conversations do not manufacture affection or attraction', () {
    final scenario = fixture();
    var state = initial(scenario);
    for (var i = 1; i <= 240; i++) {
      state = apply(scenario, state, 'a', 'b', SocialSignal.conversation, i, advance: 1);
    }
    final edge = getEdge(state, 'a', 'b');
    expect(edge.dimensions['familiarity'], greaterThan(0));
    expect(edge.dimensions['trust'], 25);
    expect(edge.dimensions['respect'], 25);
    expect(edge.dimensions['affection'], 0);
    expect(edge.dimensions['attraction'], 0);
    expect(edge.social?.positiveExperiences, 0);
    expect(engine.edge(state, 'b', 'a'), isNull);
    expect(() => apply(scenario, state, 'a', 'b', SocialSignal.expressInterest, 241),
      throwsFormatException);
  });

  test('meaningful experiences are directional, trait-dependent and rate limited', () {
    final scenario = fixture();
    final start = initial(scenario);
    var state = apply(scenario, start, 'a', 'b', SocialSignal.help, 1);
    state = apply(scenario, state, 'b', 'a', SocialSignal.help, 1);
    final a = getEdge(state, 'a', 'b');
    final b = getEdge(state, 'b', 'a');
    expect(a.dimensions['trust'], greaterThan(b.dimensions['trust']!));
    expect(a.dimensions['affection'], greaterThan(b.dimensions['affection']!));
    expect(a.social?.positiveExperiences, 1);
    expect(() => apply(scenario, state, 'a', 'b', SocialSignal.help, 1), throwsFormatException);
    state = apply(scenario, state, 'a', 'b', SocialSignal.help, 2, advance: 1);
    expect(getEdge(state, 'a', 'b').social?.positiveExperiences, 1);
    expect(getEdge(state, 'a', 'b').dimensions['trust'], a.dimensions['trust']);
    state = apply(scenario, state, 'a', 'b', SocialSignal.keptPromise, 3, advance: 31);
    expect(getEdge(state, 'a', 'b').social?.positiveExperiences, 2);
    expect(canonicalJson(getEdge(state, 'b', 'a').toJson()), canonicalJson(b.toJson()));
    expect(start.relationships, isEmpty);
  });

  test('betrayal, rivalry, fear and jealousy are independent; absence causes no decay', () {
    final scenario = fixture();
    var state = initial(scenario);
    state = apply(scenario, state, 'a', 'b', SocialSignal.help, 1);
    final trust = getEdge(state, 'a', 'b').dimensions['trust']!;
    state = apply(scenario, state, 'a', 'b', SocialSignal.betrayal, 2);
    state = apply(scenario, state, 'a', 'b', SocialSignal.threat, 3);
    state = apply(scenario, state, 'a', 'b', SocialSignal.competition, 4);
    state = apply(scenario, state, 'a', 'b', SocialSignal.jealousy, 5);
    final edge = getEdge(state, 'a', 'b');
    expect(edge.dimensions['trust'], lessThan(trust));
    for (final dimension in ['resentment', 'fear', 'rivalry', 'jealousy']) {
      expect(edge.dimensions[dimension], greaterThan(0));
    }
    final later = reduceWorld(state, [WorldEvent.advanceTime(100000)]);
    expect(canonicalJson(getEdge(later, 'a', 'b').toJson()), canonicalJson(edge.toJson()));
    expect(engine.edge(later, 'b', 'a'), isNull);
    expect(() => apply(scenario, later, 'a', 'c', SocialSignal.help, 6), throwsFormatException);
  });

  test('slow-burn interest must be independently earned and explicitly chosen', () {
    final scenario = fixture();
    var state = initial(scenario);
    for (var i = 1; i <= 7; i++) {
      state = apply(scenario, state, 'a', 'b', SocialSignal.keptPromise, i, advance: 100);
      state = apply(scenario, state, 'b', 'a', SocialSignal.keptPromise, i);
    }
    expect(getEdge(state, 'a', 'b').dimensions['attraction'], 0);
    expect(getEdge(state, 'b', 'a').dimensions['attraction'], 0);
    state = apply(scenario, state, 'a', 'b', SocialSignal.expressInterest, 8, advance: 100);
    expect(getEdge(state, 'a', 'b').social?.stance, RomanticStance.interested);
    expect(getEdge(state, 'b', 'a').social?.stance, RomanticStance.neutral);
    expect(mutualInterest(getEdge(state, 'a', 'b'), getEdge(state, 'b', 'a')), isFalse);
    state = apply(scenario, state, 'b', 'a', SocialSignal.expressInterest, 8);
    expect(mutualInterest(getEdge(state, 'a', 'b'), getEdge(state, 'b', 'a')), isTrue);
    state = apply(scenario, state, 'b', 'a', SocialSignal.declineInterest, 9);
    expect(getEdge(state, 'b', 'a').dimensions['attraction'], 0);
    expect(mutualInterest(getEdge(state, 'a', 'b'), getEdge(state, 'b', 'a')), isFalse);
    state = apply(scenario, state, 'a', 'b', SocialSignal.declineInterest, 10);
    state = apply(scenario, state, 'a', 'b', SocialSignal.reopenInterest, 11);
    expect(() => apply(scenario, state, 'a', 'b', SocialSignal.expressInterest, 12),
      throwsFormatException);
    state = apply(scenario, state, 'b', 'a', SocialSignal.reopenInterest, 12);
    expect(getEdge(state, 'b', 'a').social?.stance, RomanticStance.neutral);
  });

  test('scenario age, preferences and compatibility are not inferred from mature rating', () {
    expect(SocialPolicyResolver(fixture()).forPair('a', 'b').romanceEligible, isTrue);
    expect(SocialPolicyResolver(fixture(secondAge: 17)).forPair('a', 'b').romanceEligible, isFalse);
    expect(SocialPolicyResolver(fixture(secondAge: null)).forPair('a', 'b').romanceEligible, isFalse);
    expect(SocialPolicyResolver(fixture(playerAge: null)).forPair('a', 'player').romanceEligible, isFalse);
    expect(SocialPolicyResolver(fixture(allowRomance: false)).forPair('a', 'b').romanceEligible, isFalse);
    expect(SocialPolicyResolver(fixture(compatible: false)).forPair('a', 'b').compatibility, 30);
    for (final scenario in LegacyScenarioCatalog().load()) {
      final resolver = SocialPolicyResolver(scenario);
      for (final actor in scenario.actors) {
        expect(resolver.forPair(actor.id, 'player').romanceEligible, isFalse);
      }
    }
  });

  test('explicit gestures affect the listener, ordinary directed dialogue is neutral', () {
    final scenario = fixture();
    var state = initial(scenario);
    final plain = intent('plain', 0, PlayerAction.sayTo('a', 'Thank you.'));
    state = reduceWorld(state, engine.planTurn(scenario, state, plain));
    expect(getEdge(state, 'a', 'player').dimensions['trust'], 25);
    final gesture = PlayerAction.socialTo('a', SocialGesture.thank);
    expect(canonicalJson(PlayerAction.fromJson(gesture.toJson()).toJson()), canonicalJson(gesture.toJson()));
    state = reduceWorld(state, engine.planTurn(scenario, state, intent('thanks', 1, gesture)));
    expect(getEdge(state, 'a', 'player').dimensions['trust'], 26);
    expect(getEdge(state, 'player', 'a').dimensions['trust'], 25);
    expect(state.memories.values.single.kind, MemoryKind.relationship);
    expect(engine.edge(state, 'b', 'player'), isNull);
    expect(engine.planTurn(scenario, state, intent('undirected', 2, PlayerAction.say('Bo!'))), isEmpty);
    expect(() => engine.planTurn(scenario, state,
      intent('remote', 2, PlayerAction.socialTo('c', SocialGesture.thank))), throwsFormatException);
  });

  test('witnessed NPC proposals require exact evidence and valid scope; repeats do not farm', () {
    final scenario = fixture();
    var state = initial(scenario);
    const narration = 'Bo helped Ari carry the heavy box.';
    final raw = [{'from': 'a', 'to': 'b', 'signal': 'help', 'quote': narration}];
    final events = engine.validateProposals(scenario: scenario, state: state,
      intent: intent('witness', 0, PlayerAction.continueStory()), narration: narration, raw: raw);
    expect(events, hasLength(2));
    state = reduceWorld(state, events);
    expect(getEdge(state, 'a', 'b').social?.positiveExperiences, 1);
    expect(engine.edge(state, 'b', 'a'), isNull);
    expect(state.memories.values.single.ownerId, 'a');
    final timed = reduceWorld(state, [WorldEvent.advanceTime(100)]);
    expect(engine.validateProposals(scenario: scenario, state: timed,
      intent: intent('repeat', 1, PlayerAction.continueStory()), narration: narration, raw: raw), isEmpty);
    for (final invalid in [
      {'from': 'a', 'to': 'b', 'signal': 'expressInterest', 'quote': narration},
      {'from': 'a', 'to': 'c', 'signal': 'help', 'quote': narration},
      {'from': 'a', 'to': 'b', 'signal': 'help', 'quote': 'Invented quote.'},
      {'from': 'player', 'to': 'b', 'signal': 'help', 'quote': narration},
    ]) {
      expect(() => engine.validateProposals(scenario: scenario, state: timed,
        intent: intent('invalid', 1, PlayerAction.continueStory()), narration: narration, raw: [invalid]),
        throwsFormatException);
    }
  });

  test('qualitative narrator views hide remote relationships and numeric scores', () {
    final scenario = fixture();
    var state = initial(scenario);
    state = apply(scenario, state, 'a', 'b', SocialSignal.help, 1);
    final view = engine.portrayal(state, 'a', visibleActorIds: {'a', 'b'});
    expect(canonicalJson(view), contains('towardNearbyActors'));
    expect(canonicalJson(view), isNot(contains('dimensions')));
    expect(canonicalJson(view), isNot(contains('positiveExperiences')));
    state = reduceWorld(state, [WorldEvent.moveActor('player', 'garden')]);
    expect(engine.portrayal(state, 'a', visibleActorIds: {'a', 'b'}), isEmpty);
    expect(engine.outgoing(state, 'a').single.to, 'b');
  });

  test('reverse-only declined interest is retained without inventing an edge', () {
    final scenario = fixture();
    final state = apply(scenario, initial(scenario), 'b', 'a', SocialSignal.declineInterest, 1);
    final snapshot = canonicalJson(state.toJson());
    final view = engine.portrayal(state, 'a', visibleActorIds: {'a', 'b'});
    final row = jsonObject(requireList(view['towardNearbyActors'], 'nearby').single);
    expect(row['actorId'], 'b');
    expect(row['romanticBoundary'], 'Respect declined interest.');
    expect(row.containsKey('tone'), isFalse);
    expect(row.containsKey('mutualInterest'), isFalse);
    expect(engine.edge(state, 'a', 'b'), isNull);
    expect(canonicalJson(state.toJson()), snapshot);
    final remote = reduceWorld(state, [WorldEvent.moveActor('b', 'garden')]);
    expect(engine.portrayal(remote, 'a', visibleActorIds: {'a', 'b'}), isEmpty);
  });

  test('relationship cues preserve mixed feelings without revealing scores or motives', () {
    final scenario = fixture();
    var state = initial(scenario);
    for (var i = 1; i <= 4; i++) {
      state = apply(scenario, state, 'a', 'player', SocialSignal.competition, i, advance: 15);
    }
    for (var i = 5; i <= 7; i++) {
      state = apply(scenario, state, 'a', 'player', SocialSignal.threat, i, advance: 15);
    }
    final view = engine.portrayal(state, 'a', visibleActorIds: {'a'});
    expect(view['playerResponseCues'], containsAll([
      'Favor cautious replies and personal space.',
      'Allow competitive exchanges without inventing hostility.',
    ]));
    expect(canonicalJson(view), isNot(contains('dimensions')));
    expect(view.containsKey('mutualInterest'), isFalse);
    expect(engine.edge(state, 'player', 'a'), isNull);
  });

  test('validated extraction does not count an already planned encounter twice', () {
    final scenario = fixture();
    final state = apply(scenario, initial(scenario), 'a', 'b', SocialSignal.conversation, 1);
    const quote = 'Bo helped Ari carry the heavy box.';
    final request = intent('same-turn', 0, PlayerAction.continueStory());
    expect(engine.validateProposals(scenario: scenario, state: state,
      intent: request, narration: quote, raw: [
        {'from': 'a', 'to': 'b', 'signal': 'help', 'quote': quote},
      ]), isEmpty);
    expect(() => engine.validateProposals(scenario: scenario, state: state,
      intent: request, narration: quote, raw: [
        {'from': 'a', 'to': 'b', 'signal': 'expressInterest', 'quote': quote},
      ]), throwsFormatException);
    expect(getEdge(state, 'a', 'b').social?.positiveExperiences, 0);
  });

  test('event and projection replay are deterministic, including stance and evidence', () {
    final scenario = fixture();
    final before = initial(scenario);
    final first = engine.interaction(scenario, before, from: 'a', to: 'b',
      signal: SocialSignal.help, revision: 1, evidenceId: 'turn:one');
    final firstState = reduceWorld(before, [first]);
    final next = engine.interaction(scenario, firstState, from: 'a', to: 'b',
      signal: SocialSignal.declineInterest, revision: 2, evidenceId: 'turn:two');
    final original = reduceWorld(before, [first, next]);
    final replay = reduceWorld(before, [first, next].map((e) => WorldEvent.fromJson(e.toJson())));
    expect(canonicalJson(original.toJson()), canonicalJson(replay.toJson()));
    expect(canonicalJson(WorldState.fromJson(original.toJson()).toJson()), canonicalJson(original.toJson()));
  });
}
