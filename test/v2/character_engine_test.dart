import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/character_engine.dart';
import 'package:storyyou/v2/application/turn_context.dart';
import 'package:storyyou/v2/application/turn_journal.dart';
import 'package:storyyou/v2/domain/character_profile.dart';
import 'package:storyyou/v2/domain/character_state.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/simulation_models.dart';
import 'package:storyyou/v2/domain/world_event.dart';
import 'package:storyyou/v2/domain/world_records.dart';
import 'package:storyyou/v2/domain/world_state.dart';
import 'package:storyyou/v2/infrastructure/legacy_scenario_catalog.dart';

void main() {
  const engine = CharacterEngine();
  final profile = AiProfile(id: 'test', provider: AiProvider.openRouter,
    model: 'openrouter/free', freeOnly: true);

  ScenarioDefinition fixture({String name = 'Ari', int revision = 1,
    bool pair = false}) => ScenarioDefinition(
    id: 'characters', revision: revision, title: 'Character fixture',
    rating: AudienceRating.mature, rpgEnabled: false,
    actors: [
      ScenarioEntity(id: 'npc:a', name: name, source: {
        'character': {
          'ageYears': 26,
          'personality': 'PRIVATE_PERSONALITY_A',
          'description': 'PRIVATE_DESCRIPTION_A',
          'speech_style': 'PRIVATE_SPEECH_A',
          'public': {'personality': 'Quiet and patient.', 'speech_style': 'Measured.'},
          'values': ['Loyalty'], 'fears': ['PRIVATE_FEAR_A'],
          'backstory_hook': 'PRIVATE_BACKSTORY_A',
          'knowledge': ['A map suggests the north road is closed.'],
          'secrets': ['PRIVATE_SECRET_A'],
          if (!pair) 'initialLocationId': 'location:hall',
          'goals': [
            {'id': 'a-high', 'objective': 'PRIVATE_GOAL_A', 'priority': 90},
            {'id': 'a-low', 'objective': 'Study history', 'priority': 20, 'public': true},
          ],
        },
      }),
      if (!pair) ScenarioEntity(id: 'npc:b', name: 'Bo', source: {
        'character': {
          'ageYears': 17, 'initialLocationId': 'location:garden',
          'public': {'personality': 'Curious and cautious.'},
          'knowledge': ['A map suggests the north road is open.'],
          'secrets': ['PRIVATE_SECRET_B'],
          'goals': [{'id': 'b-goal', 'objective': 'Study botany', 'priority': 70, 'public': true}],
        },
      }),
    ],
    locations: [
      ScenarioEntity(id: 'location:hall', name: 'Hall', source: {}),
      ScenarioEntity(id: 'location:garden', name: 'Garden', source: {}),
    ],
    source: {'rules': 'Respect player agency.'},
  );

  WorldState genesis(ScenarioDefinition scenario, {ExperienceMode mode = ExperienceMode.livingWorld}) =>
      WorldState.initial(scenario, mode: mode, playerName: 'Player', randomSeed: 10, adultOptIn: true);

  WorldState initialized(ScenarioDefinition scenario, {ExperienceMode mode = ExperienceMode.livingWorld}) {
    final before = genesis(scenario, mode: mode);
    return reduceWorld(before, engine.bootstrap(scenario, before, 1));
  }

  TurnIntent intent(String id, int rev, PlayerAction action) => TurnIntent(
    requestId: id, sourceId: 'root', expectedHead: rev, action: action, profile: profile,
  );

  test('mixed roleplay shares only spoken words with the chosen listener', () {
    final scenario = fixture();
    final before = reduceWorld(initialized(scenario), [
      WorldEvent.moveActor('player', 'location:hall'),
    ]);
    final action = PlayerAction.roleplay(
      '*I hide my suspicion.* Are you alright? *I wonder if she lied.*',
      targetActorId: 'npc:a',
    );
    final events = engine.planCommand(scenario, before,
      action: action, revision: 2, requestId: 'mixed');
    final after = reduceWorld(before, events);
    expect(after.knowledge['speech:mixed:npc:a']!.claim, 'Are you alright?');
    expect(after.memories['heard:mixed:npc:a']!.text, 'The player said: Are you alright?');
    expect(after.knowledge.values.where((k) => k.holderId == 'npc:a')
      .map((k) => k.claim).join(' '), isNot(contains('suspicion')));
  });

  test('local cast takes priority over an absent mentioned actor', () {
    final scenario = fixture();
    final state = reduceWorld(initialized(scenario), [
      WorldEvent.moveActor('player', 'location:hall'),
    ]);
    final views = engine.narratorViews(scenario, state, query: 'Bo', limit: 1);
    expect(views.single['id'], 'npc:a');
    expect(views.single['presence'], 'confirmedCoLocated');
  });

  test('all 16 legacy scenarios adapt without rewriting source; ages remain separate from rating', () {
    final scenarios = LegacyScenarioCatalog().load();
    expect(scenarios, hasLength(16));
    var total = 0;
    for (final scenario in scenarios) {
      final original = canonicalJson(scenario.toJson());
      final characters = scenarioCharacters(scenario);
      expect(characters, hasLength(scenario.actors.length));
      total += characters.length;
      final before = WorldState.initial(scenario, mode: ExperienceMode.story,
        playerName: 'Player', randomSeed: 1,
        adultOptIn: scenario.rating == AudienceRating.mature);
      final state = reduceWorld(before, engine.bootstrap(scenario, before, 1));
      expect(state.characters, hasLength(characters.length));
      expect(state.knowledge.values.where((k) => k.holderId == 'player'), isEmpty);
      expect(canonicalJson(scenario.toJson()), original);
    }
    expect(total, greaterThan(100));
    final academy = scenarios.firstWhere((s) => s.id == 'legacy:arcanum-academy');
    final valeria = scenarioCharacters(academy).firstWhere((p) => p.name == 'Valeria Belmont');
    expect(academy.rating, AudienceRating.mature);
    expect(valeria.ageYears, 13);
    expect(valeria.ageBand, CharacterAgeBand.minor);
    final unknown = CharacterProfile.fromEntity(ScenarioEntity(id: 'npc:x', name: 'Unknown',
      source: {'description': 'A traveler.'}));
    expect(unknown.ageBand, CharacterAgeBand.unknown);
  });

  test('profile data is revision-specific and stable IDs survive a renamed character', () {
    final old = fixture();
    final revised = fixture(name: 'Renamed Ari', revision: 2);
    final a = scenarioCharacters(old).first;
    final b = scenarioCharacters(revised).first;
    expect(a.id, b.id);
    expect(a.name, 'Ari');
    expect(b.name, 'Renamed Ari');
    expect(a.goals.map((g) => g.id), b.goals.map((g) => g.id));
    expect(a.values, ['Loyalty']);
    expect(a.fears, ['PRIVATE_FEAR_A']);
    expect(initialized(old).scenarioRevision, 1);
    expect(initialized(revised).scenarioRevision, 2);
    final ambiguous = CharacterProfile.fromEntity(ScenarioEntity(id: 'npc:x', name: 'X',
      source: {'character': {'ageYears': 25, 'description': 'Student, age 16.'}}));
    expect(ambiguous.ageBand, CharacterAgeBand.minor);
  });

  test('bootstrap is deterministic, idempotent and does not alter old checkpoint encoding', () {
    final scenario = fixture();
    final before = genesis(scenario);
    expect(before.toJson().containsKey('characters'), isFalse);
    final events = engine.bootstrap(scenario, before, 1);
    final a = reduceWorld(before, events);
    final b = reduceWorld(before, events.map((e) => WorldEvent.fromJson(e.toJson())));
    expect(canonicalJson(a.toJson()), canonicalJson(b.toJson()));
    expect(canonicalJson(WorldState.fromJson(a.toJson()).toJson()), canonicalJson(a.toJson()));
    expect(a.characters['npc:a']?.goals.keys.toSet(), {'a-high', 'a-low'});
    expect(a.characters['npc:b']?.energy, 100);
    expect(a.actorLocations['npc:a'], 'location:hall');
    expect(a.actorLocations['player'], isNull);
    expect(engine.bootstrap(scenario, a, 2), isEmpty);
    expect(before.characters, isEmpty);
    expect(before.knowledge, isEmpty);
  });

  test('actor perspectives never include another owner\'s private records or memory', () {
    final scenario = fixture();
    var state = initialized(scenario);
    state = reduceWorld(state, [
      WorldEvent.recordMemory(MemoryRecord(id: 'a-memory', kind: MemoryKind.episodic,
        ownerId: 'npc:a', text: 'PRIVATE_MEMORY_A', importance: 90,
        evidenceId: 'test', revision: 1)),
      WorldEvent.recordMemory(MemoryRecord(id: 'b-memory', kind: MemoryKind.episodic,
        ownerId: 'npc:b', text: 'PRIVATE_MEMORY_B', importance: 90,
        evidenceId: 'test', revision: 1)),
    ]);
    final a = engine.perspective(scenario, state, 'npc:a', query: 'private', revision: 1);
    final b = engine.perspective(scenario, state, 'npc:b', query: 'private', revision: 1);
    expect(a.beliefs.map((k) => k.claim), contains('PRIVATE_SECRET_A'));
    expect(a.beliefs.map((k) => k.claim), isNot(contains('PRIVATE_SECRET_B')));
    expect(a.memories.map((m) => m.record.id), ['a-memory']);
    expect(b.beliefs.map((k) => k.claim), contains('PRIVATE_SECRET_B'));
    expect(b.memories.map((m) => m.record.id), ['b-memory']);
    expect(state.facts, isEmpty);
    final views = canonicalJson(engine.narratorViews(scenario, state, query: 'Ari Bo'));
    expect(views, contains('Quiet and patient.'));
    expect(views, contains('minor'));
    for (final secret in ['PRIVATE_SECRET_A', 'PRIVATE_SECRET_B', 'PRIVATE_MEMORY_A',
      'PRIVATE_BACKSTORY_A', 'PRIVATE_DESCRIPTION_A', 'PRIVATE_PERSONALITY_A',
      'PRIVATE_SPEECH_A', 'PRIVATE_GOAL_A', 'PRIVATE_FEAR_A']) {
      expect(views, isNot(contains(secret)));
    }
    expect(views, isNot(contains('north road is closed')));
  });

  test('sharing requires actual source, consent to disclose a secret and a valid channel', () {
    final scenario = fixture();
    var state = initialized(scenario);
    state = reduceWorld(state, [WorldEvent.moveActor('player', 'location:hall')]);
    final secret = state.knowledge.values.singleWhere((k) =>
      k.holderId == 'npc:a' && k.isSecret);
    WorldEvent share({String speaker = 'npc:a', String recipient = 'player',
      String id = 'shared', bool disclose = false}) => engine.share(state,
      id: id, sourceId: secret.id, speakerId: speaker, recipientId: recipient,
      evidenceId: 'conversation', discloseSecret: disclose);
    expect(() => share(), throwsFormatException);
    expect(() => share(recipient: 'npc:b', disclose: true), throwsFormatException);
    expect(() => share(speaker: 'npc:b', disclose: true), throwsFormatException);
    final original = state;
    state = reduceWorld(state, [share(disclose: true)]);
    final learned = state.knowledge['shared']!;
    expect(learned.holderId, 'player');
    expect(learned.claim, secret.claim);
    expect(learned.confidence, 80);
    expect(knowledgeRoot(learned, state.knowledge), secret.id);
    expect(() => share(id: 'duplicate', disclose: true), throwsFormatException);
    expect(state.knowledge.values.where((k) => k.holderId == 'npc:b').map((k) => k.claim),
      isNot(contains(secret.claim)));
    expect(original.knowledge.containsKey('shared'), isFalse);
    final views = engine.narratorViews(scenario, state, query: 'Ari Bo');
    final a = views.singleWhere((v) => v['id'] == 'npc:a');
    final b = views.singleWhere((v) => v['id'] == 'npc:b');
    expect(canonicalJson(a), contains(secret.claim));
    expect(canonicalJson(b), isNot(contains(secret.claim)));
    state = reduceWorld(state, [WorldEvent.moveActor('npc:b', 'location:hall')]);
    final relayed = engine.share(state, id: 'relayed', sourceId: learned.id,
      speakerId: 'player', recipientId: 'npc:b', evidenceId: 'conversation-2',
      discloseSecret: true);
    state = reduceWorld(state, [relayed]);
    expect(state.knowledge['relayed']?.confidence, 70);
    expect(knowledgeRoot(state.knowledge['relayed']!, state.knowledge), secret.id);
    expect(state.facts, isEmpty);
  });

  test('explicit directed dialogue records only the addressed actor and rejects remote targets', () {
    final scenario = fixture();
    var state = initialized(scenario);
    state = reduceWorld(state, [WorldEvent.moveActor('player', 'location:hall')]);
    final action = PlayerAction.sayTo('npc:a', 'The red key is missing.');
    expect(canonicalJson(PlayerAction.fromJson(action.toJson()).toJson()), canonicalJson(action.toJson()));
    expect(() => engine.planTurn(scenario, state,
      intent('remote', 1, PlayerAction.sayTo('npc:b', 'Listen.'))), throwsFormatException);
    final free = engine.planTurn(scenario, state,
      intent('free', 1, PlayerAction.say('Ari, the red key is missing.')));
    expect(free.where((e) => e.kind == WorldEventKind.shareKnowledge), isEmpty);
    final events = engine.planTurn(scenario, state, intent('direct', 1, action));
    final next = reduceWorld(state, events);
    expect(next.knowledge['speech:direct:npc:a']?.claim, 'The red key is missing.');
    expect(next.knowledge['speech:direct:npc:a']?.origin, KnowledgeOrigin.reported);
    expect(next.knowledge.containsKey('speech:direct:npc:b'), isFalse);
    expect(next.memories['heard:direct:npc:a']?.ownerId, 'npc:a');
    expect(next.characters['npc:a']?.activity, CharacterActivity.converse);
    expect(state.characters['npc:a']?.activity, CharacterActivity.idle);
  });

  test('natural roleplay identifies a local listener, not every nearby character', () {
    final scenario = fixture();
    final state = reduceWorld(initialized(scenario), [
      WorldEvent.moveActor('player', 'location:hall'),
    ]);
    String? target(WorldState world, String input) => engine.dialogueTarget(
      world, PlayerAction.roleplay(input), scenario: scenario, inferRoleplayTarget: true);
    expect(target(state, 'Good morning.'), 'npc:a');
    expect(target(state, 'Bo, where are you?'), isNull);
    expect(target(state, '*I privately wonder about Ari.*'), isNull);
    final group = reduceWorld(state, [WorldEvent.moveActor('npc:b', 'location:hall')]);
    expect(target(group, 'What happened?'), isNull);
    expect(target(group, 'Hey Bo, what happened?'), 'npc:b');
    expect(target(group, '*I hesitate.* Ari, tell me more.'), 'npc:a');
    expect(target(group, 'I saw Ari earlier.'), isNull);
    expect(target(group, 'Ari, hello. *I turn.* Bo, hello.'), isNull);
    final events = engine.planCommand(scenario, group,
      action: PlayerAction.roleplay('*I hide my doubts.* Ari, tell me more.'),
      revision: 2, requestId: 'natural-address', inferRoleplayTarget: true);
    final after = reduceWorld(group, events);
    expect(after.knowledge['speech:natural-address:npc:a']?.claim, 'Ari, tell me more.');
    expect(after.knowledge.containsKey('speech:natural-address:npc:b'), isFalse);
    expect(after.memories['heard:natural-address:npc:a']?.text,
      'The player said: Ari, tell me more.');
    expect(canonicalJson(events.map((event) => event.toJson()).toList()),
      isNot(contains('hide my doubts')));
  });

  test('v3 present actors recall only their own evidenced conversations and relevant lore', () {
    final scenario = fixture();
    final state = reduceWorld(initialized(scenario), [
      WorldEvent.moveActor('player', 'location:hall'),
    ]);
    final after = reduceWorld(state, engine.planCommand(scenario, state,
      action: PlayerAction.roleplay('The red key is missing.'),
      revision: 2, requestId: 'prior-speech', inferRoleplayTarget: true, activateGoals: false));
    final request = TurnIntent(requestId: 'new-question', sourceId: 'root',
      expectedHead: 2, action: PlayerAction.roleplay('Is the north road open?'),
      profile: profile, simulationRulesVersion: narrativeSimulationRulesVersion);
    final planned = reduceWorld(after, engine.planTurn(scenario, after, request));
    final result = const TurnContextBuilder().narration(intent: request,
      scenario: scenario, before: after, planned: planned, history: []);
    final data = decodeObject(result.messages.last.text);
    final views = requireList(data['narratorCharacterProfiles'], 'views').map(jsonObject);
    final a = views.singleWhere((row) => row['id'] == 'npc:a');
    final b = views.singleWhere((row) => row['id'] == 'npc:b');
    expect(data['dialogueTargetId'], 'npc:a');
    expect(canonicalJson(a['ownRelevantLore']), contains('north road is closed'));
    expect(canonicalJson(a['personalRecollections']), contains('red key is missing'));
    expect(canonicalJson(a['personalRecollections']), isNot(contains('Is the north road open')));
    expect(a['possibleOwnAgenda'], 'Study history');
    expect(b['presence'], 'confirmedElsewhere');
    expect(b.containsKey('ownRelevantLore'), isFalse);
    expect(b.containsKey('personalRecollections'), isFalse);
    expect(result.messages.last.text, isNot(contains('PRIVATE_SECRET')));
    expect(result.messages.last.text, isNot(contains('north road is open.')));
  });

  test('one-to-one character mode allows its explicit pair without inventing a physical location', () {
    final scenario = fixture(pair: true);
    final state = initialized(scenario, mode: ExperienceMode.character);
    final next = reduceWorld(state, engine.planTurn(scenario, state,
      intent('pair', 1, PlayerAction.say('Good morning.'))));
    expect(next.knowledge['speech:pair:npc:a']?.claim, 'Good morning.');
    expect(next.actorLocations.values.every((location) => location == null), isTrue);
    final world = initialized(scenario, mode: ExperienceMode.story);
    expect(() => engine.planTurn(scenario, world,
      intent('unknown', 1, PlayerAction.sayTo('npc:a', 'Good morning.'))), throwsFormatException);
  });

  test('initiative selects authored priorities without automatic progress or emotional drift', () {
    final scenario = fixture();
    final state = initialized(scenario);
    final candidates = engine.initiatives(scenario, state);
    expect(candidates.map((c) => c.goal.id), ['a-high', 'b-goal']);
    final active = reduceWorld(state, engine.planTurn(scenario, state,
      intent('plan', 1, PlayerAction.act('Read quietly.'))));
    expect(active.characters['npc:a']?.activeGoalId, 'a-high');
    expect(active.characters['npc:b']?.activeGoalId, 'b-goal');
    expect(active.characters['npc:a']?.goals['a-high']?.progress, 0);
    expect(active.characters['npc:a']?.mood, 0);
    expect(active.characters['npc:b']?.energy, 100);
    expect(engine.planTurn(scenario, active, intent('another', 2, PlayerAction.act('Read.'))), isEmpty);
    expect(() => engine.updateGoal(active, 'npc:a', 'a-high', GoalStatus.completed,
      100, 3, 'invalid'), throwsFormatException);
    final progress = engine.updateGoal(active, 'npc:a', 'a-high', GoalStatus.active,
      20, 3, 'observed progress');
    final signal = engine.signal(active, 'npc:a', CharacterSignal.achievement, 3, 'observed success');
    final advanced = reduceWorld(active, [progress, signal]);
    expect(advanced.characters['npc:a']?.goals['a-high']?.progress, 20);
    expect(advanced.characters['npc:a']?.mood, 10);
    expect(advanced.characters['npc:b']?.mood, 0);
    expect(advanced.characters['npc:b']?.goals['b-goal']?.progress, 0);
    expect(active.characters['npc:a']?.goals['a-high']?.progress, 0);
  });

  test('local scene changes preserve endpoints and never expose remote routes', () {
    final scenario = fixture();
    final before = reduceWorld(initialized(scenario), [
      WorldEvent.moveActor('player', 'location:hall'),
    ]);
    final action = PlayerAction.wait(15);
    final planned = reduceWorld(before, [
      ...planAction(before, action, 1),
      WorldEvent.moveActor('npc:a', 'location:garden'),
      WorldEvent.moveActor('npc:b', 'location:hall'),
    ]);
    final changes = engine.localSceneChanges(before, planned);
    expect(changes, [
      {'actorId': 'npc:a', 'presence': 'noLongerPresent'},
      {'actorId': 'npc:b', 'presence': 'nowPresent'},
    ]);
    expect(engine.localSceneChanges(before, planned, limit: 1), [changes.first]);
    expect(canonicalJson(changes), isNot(contains('location:garden')));
    final request = const TurnContextBuilder().narration(
      intent: intent('changes', 1, action), scenario: scenario,
      before: before, planned: planned, history: [],
    );
    final data = decodeObject(request.messages.last.text);
    expect(data['localSceneChanges'], changes);
    final traveled = reduceWorld(planned, [WorldEvent.moveActor('player', 'location:garden')]);
    expect(engine.localSceneChanges(before, traveled), isEmpty);
    expect(engine.localSceneChanges(before, before), isEmpty);
  });

  test('local activity changes are bounded and exclude an absent character', () {
    final scenario = fixture();
    final before = reduceWorld(initialized(scenario), [
      WorldEvent.moveActor('player', 'location:hall'),
    ]);
    final after = reduceWorld(before, [
      WorldEvent.setCharacterActivity('npc:a', CharacterActivity.work, 2, 'turn:work'),
      WorldEvent.setCharacterActivity('npc:b', CharacterActivity.rest, 2, 'turn:work'),
    ]);
    expect(engine.localSceneChanges(before, after), [
      {'actorId': 'npc:a', 'activity': 'work'},
    ]);
    final focused = initialized(fixture(pair: true), mode: ExperienceMode.character);
    expect(engine.localSceneChanges(focused, focused), isEmpty);
  });

  test('narration prompt uses scoped character views and protects unshared structured secrets', () {
    final scenario = fixture();
    final state = initialized(scenario);
    final request = intent('prompt', 1, PlayerAction.act('Look toward Ari.'));
    final planned = reduceWorld(state, planAction(state, request.action, 1));
    final result = const TurnContextBuilder().narration(intent: request, scenario: scenario,
      before: state, planned: planned, history: []);
    final text = result.messages.map((m) => m.text).join();
    expect(text, contains('Quiet and patient.'));
    expect(text, contains('ageBand'));
    expect(text, isNot(contains('PRIVATE_SECRET_A')));
    expect(text, isNot(contains('PRIVATE_SECRET_B')));
    expect(text, isNot(contains('PRIVATE_PERSONALITY_A')));
    expect(text, isNot(contains('PRIVATE_GOAL_A')));
    expect(result.estimatedInputTokens, lessThanOrEqualTo(request.inputTokenBudget));
  });
}
