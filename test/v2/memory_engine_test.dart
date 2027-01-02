import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/character_engine.dart';
import 'package:storyyou/v2/application/memory_engine.dart';
import 'package:storyyou/v2/application/scene_lore.dart';
import 'package:storyyou/v2/application/timeline_repository.dart';
import 'package:storyyou/v2/application/turn_context.dart';
import 'package:storyyou/v2/application/turn_journal.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/memory_index.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/simulation_models.dart';
import 'package:storyyou/v2/domain/world_event.dart';
import 'package:storyyou/v2/domain/world_records.dart';
import 'package:storyyou/v2/domain/world_state.dart';

void main() {
  const engine = MemoryEngine();
  const context = TurnContextBuilder();
  final profile = AiProfile(id: 'test', provider: AiProvider.openRouter,
    model: 'openrouter/free', freeOnly: true);
  final scenario = ScenarioDefinition(
    id: 'memory-fixture', revision: 1, title: 'Memory fixture',
    rating: AudienceRating.general, rpgEnabled: false,
    actors: [
      ScenarioEntity(id: 'npc:ari', name: 'Ari', source: {}),
      ScenarioEntity(id: 'npc:bo', name: 'Bo', source: {}),
    ],
    locations: [
      ScenarioEntity(id: 'location:hall', name: 'Hall', source: {}),
    ],
    source: {'rules': 'Respect player agency.', 'opening_scene': 'A hall.'},
  );

  WorldState initial() => WorldState.initial(
    scenario, mode: ExperienceMode.livingWorld, playerName: 'Player', randomSeed: 11,
  );

  TurnIntent intent(String id, int revision, PlayerAction action, {int budget = 8000}) =>
      TurnIntent(requestId: id, sourceId: 'root', expectedHead: revision,
        action: action, profile: profile, inputTokenBudget: budget);

  WorldState accept(WorldState state, TurnIntent request, String narration,
      {List<WorldEvent> observations = const []}) {
    final local = planAction(state, request.action, request.baseRevision);
    final captured = engine.capture(intent: request, scenario: scenario,
      before: state, narration: narration, observations: observations);
    return reduceWorld(state, [...local, ...observations, ...captured]);
  }

  Map<String, dynamic> prompt(WorldState state, TurnIntent request,
      {List<TurnCommit> history = const []}) {
    final planned = reduceWorld(state, planAction(state, request.action, request.baseRevision));
    final built = context.narration(intent: request, scenario: scenario,
      before: state, planned: planned, history: history);
    expect(built.estimatedInputTokens, lessThanOrEqualTo(request.inputTokenBudget));
    return jsonDecode(built.messages.last.text) as Map<String, dynamic>;
  }

  test('continuity excerpts preserve the ending and bound Unicode runes', () {
    final text = 'Opening beat. ${List.filled(400, '🧭').join()} Final question?';
    final excerpt = continuityExcerpt(text, 90);
    expect(excerpt.runes, hasLength(90));
    expect(excerpt, startsWith('Opening beat.'));
    expect(excerpt, endsWith('Final question?'));
    expect(excerpt, contains('[...]'));
    expect(continuityExcerpt('short', 10), 'short');
    expect(continuityExcerpt('abc🧭', 1), '🧭');
  });

  test('long narration ends survive capture, prompt and history omission', () {
    final action = PlayerAction.act('Inspect the hall.');
    final narration = 'The door opens. ${List.filled(1500, 'x').join()} Final question: where is the compass?';
    final state = accept(initial(), intent('first', 0, action), narration);
    expect(state.memories['episode:first']!.text, contains('Final question'));
    final request = intent('next', 1, PlayerAction.continueStory());
    // Even when history is unavailable, the current episode must not vanish.
    expect(canonicalJson(prompt(state, request)['longTermMemory']), contains('Final question'));
    final turn = TurnCommit(timelineId: 'root', requestId: 'first',
      expectedRevision: 0, action: action.text, playerAction: action,
      narration: narration, events: []);
    final data = prompt(state, request, history: [turn]);
    expect(canonicalJson(data['recentTurns']), contains('Final question'));
    expect(canonicalJson(data['longTermMemory']), isNot(contains('episode:first')));
  });

  test('structured actor and destination links survive even without a name', () {
    final before = initial();
    final spoken = accept(before, intent('directed', 0,
      PlayerAction.sayTo('npc:ari', 'I promise to return tomorrow.')), 'A nod.');
    expect(spoken.memories['episode:directed']!.entityIds, contains('npc:ari'));
    expect(spoken.memories['promise:directed']!.entityIds, contains('npc:ari'));
    final moved = accept(before, intent('travel', 0,
      PlayerAction.move('location:hall')), 'A quiet doorway.');
    expect(moved.memories['episode:travel']!.entityIds, contains('location:hall'));
  });

  test('directed dialogue retrieves old actor-linked memories without a name', () {
    final before = initial();
    final state = reduceWorld(before, [
      ...const CharacterEngine().bootstrap(scenario, before, 1),
      WorldEvent.moveActor('player', 'location:hall'),
      WorldEvent.moveActor('npc:ari', 'location:hall'),
      WorldEvent.recordMemory(MemoryRecord(id: 'old-actor-link', kind: MemoryKind.episodic,
        ownerId: 'player', text: 'Cobalt compass.', importance: 45, evidenceId: 'old',
        revision: 1, origin: MemoryOrigin.narration, entityIds: ['npc:ari'])),
    ]);
    final request = intent('direct-recall', 40,
      PlayerAction.sayTo('npc:ari', 'What now?'));
    final data = prompt(state, request);
    expect(data['dialogueTargetId'], 'npc:ari');
    expect(canonicalJson(data['longTermMemory']), contains('old-actor-link'));
  });

  test('current intent wins over incidental scene vocabulary in a long archive', () {
    final background = 'lantern gallery amber corridor stone arch';
    final records = [
      MemoryRecord(id: 'compass', kind: MemoryKind.semantic,
        ownerId: 'player', text: 'The sapphire compass is in the locker.',
        importance: 60, evidenceId: 'old-compass', revision: 1,
        origin: MemoryOrigin.curated),
      for (var i = 2; i <= 1001; i++)
        MemoryRecord(id: 'episode-$i', kind: MemoryKind.episodic,
          ownerId: 'player', text: '$background Account $i.',
          importance: 70, evidenceId: 'old-$i', revision: i,
          origin: MemoryOrigin.narration),
      MemoryRecord(id: 'private', kind: MemoryKind.semantic,
        ownerId: 'npc:ari', text: 'Sapphire compass PRIVATE_RECALL',
        importance: 100, evidenceId: 'private', revision: 1,
        origin: MemoryOrigin.curated, pinned: true),
    ];
    WorldState snapshot(Iterable<MemoryRecord> source) => WorldState.fromJson({
      ...initial().toJson(),
      'memories': {for (final record in source) record.id: record.toJson()},
    });
    List<String> ranked(WorldState state) => MemoryIndex(state, ownerId: 'player')
        .rank(query: '$background sapphire compass',
          priorityQuery: 'sapphire compass', revision: 1001, limit: 12)
        .map((hit) => hit.record.id).toList();
    final state = snapshot(records);
    final result = ranked(state);
    expect(result.first, 'compass');
    expect(result, hasLength(12));
    expect(result, isNot(contains('private')));
    expect(ranked(snapshot(records.reversed)), result);
    final action = PlayerAction.say('Where is the sapphire compass?');
    final history = [TurnCommit(timelineId: 'root', requestId: 'background',
      expectedRevision: 1000, action: 'Look around.', narration: background,
      events: [])];
    final data = prompt(state, intent('recall-many', 1001, action), history: history);
    expect(canonicalJson(data['longTermMemory']), contains('old-compass'));
    expect(canonicalJson(data), isNot(contains('PRIVATE_RECALL')));
  });

  test('tight context preserves the latest ending and a relevant older fact', () {
    final before = initial();
    final action = PlayerAction.say('Where is the sapphire compass?');
    final base = intent('baseline', 0, action);
    final planned = reduceWorld(before, planAction(before, action, 0));
    final baseTokens = context.narration(intent: base, scenario: scenario,
      before: before, planned: planned, history: []).estimatedInputTokens;
    final state = reduceWorld(before, [
      WorldEvent.recordMemory(MemoryRecord(id: 'old-compass',
        kind: MemoryKind.semantic, ownerId: 'player',
        text: 'The sapphire compass is in the locker.', importance: 95,
        evidenceId: 'old', revision: 1, origin: MemoryOrigin.curated)),
    ]);
    final latest = TurnCommit(timelineId: 'root', requestId: 'latest',
      expectedRevision: 39, action: 'Look around.',
      narration: 'A door opens. ${List.filled(1700, 'x').join()} The lantern goes out.',
      events: []);
    final request = intent('small-recall', 40, action, budget: baseTokens + 450);
    final data = prompt(state, request, history: [latest]);
    expect(canonicalJson(data['recentTurns']), contains('The lantern goes out.'));
    expect(canonicalJson(data['longTermMemory']), contains('old-compass'));
    expect((data['action'] as Map)['text'], action.text);
  });

  test('v3 keeps chapter evidence and captures only spoken mixed-message promises', () {
    var state = initial();
    for (var i = 0; i < 12; i++) {
      final action = PlayerAction.roleplay(i == 0
          ? '*I wonder if I can keep my word.* I promise Ari a sapphire compass.'
          : i == 1 ? '*I promise myself to leave.*' : '*I walk quietly.*');
      final request = TurnIntent(requestId: 'v3-$i', sourceId: 'root',
        expectedHead: i, action: action, profile: profile,
        simulationRulesVersion: narrativeSimulationRulesVersion);
      final events = engine.capture(intent: request, scenario: scenario,
        before: state, narration: 'A quiet scene.', observations: []);
      state = reduceWorld(state, events);
    }
    expect(state.memories['promise:v3-0']?.text, 'I promise Ari a sapphire compass.');
    expect(state.memories.containsKey('promise:v3-1'), isFalse);
    final chapter = state.memories['summary:v3-11']!;
    expect(chapter.sourceMemoryIds, hasLength(12));
    expect(chapter.text, contains('[Turn 1]'));
    expect(chapter.text, contains('[Turn 12]'));
    expect(state.memories['episode:v3-0']?.isActive, isTrue);
    final request = TurnIntent(requestId: 'later', sourceId: 'root', expectedHead: 12,
      action: PlayerAction.roleplay('Ari, the sapphire compass?'), profile: profile,
      simulationRulesVersion: narrativeSimulationRulesVersion);
    final data = prompt(state, request);
    expect(canonicalJson(data['longTermMemory']), contains('I promise Ari a sapphire compass.'));
  });

  test('authored lore is selected by relevance and confirmed scene only', () {
    final setting = ScenarioDefinition(id: 'lore', revision: 1, title: 'Lore',
      rating: AudienceRating.general, rpgEnabled: false, actors: [],
      locations: [
        ScenarioEntity(id: 'hall', name: 'Hall',
          source: {'description': 'A public stone hall.', 'secret': 'PRIVATE_FIELD'}),
        ScenarioEntity(id: 'garden', name: 'Garden',
          source: {'description': 'A garden of roses.'}),
        ScenarioEntity(id: 'vault', name: 'Vault',
          source: {'description': 'UNRELATED_VAULT'}),
      ],
      source: {'world_description':
        '${List.filled(100, 'A quiet day.').join(' ')} Sapphire compasses cannot cross water.'});
    final state = reduceWorld(WorldState.initial(setting, mode: ExperienceMode.story,
      playerName: 'Player', randomSeed: 1), [WorldEvent.moveActor('player', 'hall')]);
    final lore = sceneLore(setting, state, 'What about sapphire compasses?',
      requestedLocationId: 'garden');
    final json = canonicalJson(lore);
    expect(json, contains('A public stone hall.'));
    expect(json, contains('requestedDestination'));
    expect(json, contains('Sapphire compasses cannot cross water.'));
    expect(json, isNot(contains('PRIVATE_FIELD')));
    expect(json, isNot(contains('UNRELATED_VAULT')));
  });

  test('legacy memory JSON remains byte-compatible for prior timeline replay', () {
    final old = {
      'id': 'old', 'kind': 'episodic', 'ownerId': 'player',
      'text': 'Old memory', 'importance': 50, 'evidenceId': 'old-turn',
    };
    final record = MemoryRecord.fromJson(old);
    expect(canonicalJson(record.toJson()), canonicalJson(old));
    expect(record.status, MemoryStatus.active);
    expect(record.origin, MemoryOrigin.legacy);
    final event = WorldEvent.recordMemory(record);
    expect(canonicalJson(WorldEvent.fromJson(event.toJson()).toJson()),
        canonicalJson(event.toJson()));
  });

  test('a promise from turn one remains retrievable after 260 committed turns', () {
    var state = accept(initial(), intent('promise', 0,
      PlayerAction.say('I promise Ari that I will return the sapphire compass.')),
      'Ari accepts the promise.');
    for (var i = 1; i <= 260; i++) {
      state = accept(state, intent('filler-$i', i, PlayerAction.act('Walk along the road.')),
        'A traveler walks past the roadside trees.');
    }
    expect(state.memories['promise:promise']?.isActive, isTrue);
    expect(state.memories.values.where((m) => m.kind == MemoryKind.summary), isNotEmpty);
    final index = MemoryIndex(state, ownerId: 'player');
    final hits = index.rank(query: 'Ari sapphire compass', revision: 261,
      entities: ['npc:ari'], limit: 8);
    expect(hits.first.record.id, 'promise:promise');
    final data = prompt(state, intent('return', 261,
      PlayerAction.say('Ari, where is the sapphire compass?')));
    expect(canonicalJson(data['longTermMemory']), contains('return the sapphire compass'));
    expect(canonicalJson(data['longTermMemory']), contains('"unresolved":true'));
    expect(state.memories['episode:promise']?.evidenceId, 'turn:promise');
  });

  test('ordinary captures and consolidation are deterministic and never delete originals', () {
    var state = initial();
    for (var i = 0; i < 12; i++) {
      final request = intent('turn-$i', i, PlayerAction.act('Explore the Hall.'));
      final first = engine.capture(intent: request, scenario: scenario, before: state,
        narration: 'Ari walks through the Hall.', observations: []);
      final second = engine.capture(intent: request, scenario: scenario, before: state,
        narration: 'Ari walks through the Hall.', observations: []);
      expect(canonicalJson(first.map((e) => e.toJson()).toList()),
          canonicalJson(second.map((e) => e.toJson()).toList()));
      state = reduceWorld(state, first);
    }
    expect(state.memories.values.where((m) => m.kind == MemoryKind.episodic), hasLength(12));
    final summary = state.memories.values.singleWhere((m) => m.kind == MemoryKind.summary);
    expect(summary.sourceMemoryIds, hasLength(4));
    for (final source in summary.sourceMemoryIds) {
      expect(state.memories[source]?.ownerId, 'player');
      expect(state.memories[source]?.isActive, isTrue);
    }
    expect(summary.entityIds, containsAll(['npc:ari', 'location:hall']));
    expect(canonicalJson(WorldState.fromJson(state.toJson()).toJson()),
        canonicalJson(state.toJson()));
    final archived = reduceWorld(state, [engine.changeStatus(state: state,
      ownerId: 'player', memoryId: summary.sourceMemoryIds.first,
      status: MemoryStatus.archived, evidenceId: 'curator:archive')]);
    final hits = MemoryIndex(archived, ownerId: 'player')
        .rank(query: 'Ari Hall', revision: 12, limit: 50);
    expect(hits.map((h) => h.record.id), isNot(contains(summary.id)));
    expect(archived.memories, hasLength(state.memories.length));
  });

  test('only explicit player speech captures a promise; exact repeats deduplicate', () {
    var state = initial();
    state = accept(state, intent('a', 0, PlayerAction.act('I promise Ari a book.')),
      'Bo says, "I promise a book."');
    expect(state.memories.values.where((m) => m.kind == MemoryKind.promise), isEmpty);
    state = accept(state, intent('b', 1, PlayerAction.say('I promise Ari a book.')), 'Ari nods.');
    state = accept(state, intent('c', 2, PlayerAction.say('I promise Ari a book.')), 'Ari nods.');
    expect(state.memories.values.where((m) => m.kind == MemoryKind.promise), hasLength(1));
    final resolved = reduceWorld(state, [engine.changeStatus(state: state,
      ownerId: 'player', memoryId: 'promise:b', status: MemoryStatus.resolved,
      evidenceId: 'curator:fulfilled')]);
    expect(resolved.memories['promise:b']?.status, MemoryStatus.resolved);
    expect(MemoryIndex(resolved, ownerId: 'player').rank(query: 'Ari book', revision: 3)
      .map((h) => h.record.id), isNot(contains('promise:b')));
    expect(state.memories['promise:b']?.status, MemoryStatus.active);
  });

  test('local curator preserves competing claims and makes explicit correction auditable', () {
    var state = initial();
    final first = engine.curate(state: state, id: 'first', ownerId: 'player',
      text: 'The vault code is amber.', subject: 'Vault code', value: 'amber',
      evidenceId: 'curator:1', revision: 1, pinned: true);
    state = reduceWorld(state, [first]);
    final second = engine.curate(state: state, id: 'second', ownerId: 'player',
      text: 'The vault code is cobalt.', subject: ' vault  CODE ', value: 'cobalt',
      evidenceId: 'curator:2', revision: 2);
    state = reduceWorld(state, [second]);
    final conflicts = MemoryIndex(state, ownerId: 'player').conflicts();
    expect(conflicts.single.subject, 'vault code');
    expect(conflicts.single.records.map((m) => m.id).toSet(), {'first', 'second'});
    final data = prompt(state, intent('conflict', 2, PlayerAction.say('Check the vault code.')));
    expect(canonicalJson(data['longTermMemory']), contains('"conflictingClaim":true'));
    expect(() => engine.changeStatus(state: state, ownerId: 'player',
      memoryId: 'first', status: MemoryStatus.archived, evidenceId: 'curator:bad'),
      throwsFormatException);

    final correction = engine.curate(state: state, id: 'corrected', ownerId: 'player',
      text: 'The corrected vault code is cobalt.', subject: 'vault code', value: 'cobalt',
      evidenceId: 'curator:3', revision: 3, correctsId: 'first');
    final changed = reduceWorld(state, [correction]);
    expect(changed.memories['first']?.status, MemoryStatus.superseded);
    expect(changed.memories['first']?.text, 'The vault code is amber.');
    expect(changed.memories['corrected']?.pinned, isTrue);
    expect(changed.memories['corrected']?.supersedesId, 'first');
    expect(MemoryIndex(changed, ownerId: 'player').conflicts(), isEmpty);
    expect(state.memories['first']?.status, MemoryStatus.active);
  });

  test('ownership is enforced before search and summaries cannot cross owners', () {
    var state = initial();
    state = reduceWorld(state, [
      WorldEvent.recordMemory(MemoryRecord(id: 'private', ownerId: 'npc:ari',
        kind: MemoryKind.semantic, text: 'NPC_SECRET_SAPPHIRE', importance: 100,
        evidenceId: 'private', revision: 1, origin: MemoryOrigin.curated,
        pinned: true, entityIds: ['npc:ari'])),
      WorldEvent.recordMemory(MemoryRecord(id: 'public', ownerId: 'player',
        kind: MemoryKind.episodic, text: 'Public sapphire memory', importance: 90,
        evidenceId: 'public', revision: 1, origin: MemoryOrigin.narration)),
    ]);
    final player = MemoryIndex(state, ownerId: 'player').rank(query: 'sapphire Ari', revision: 2);
    expect(player.map((h) => h.record.id), ['public']);
    final npc = MemoryIndex(state, ownerId: 'npc:ari').rank(query: 'sapphire', revision: 2);
    expect(npc.map((h) => h.record.id), ['private']);
    expect(canonicalJson(prompt(state, intent('privacy', 2, PlayerAction.say('Ari, sapphire?')))),
      isNot(contains('NPC_SECRET_SAPPHIRE')));
    expect(() => reduceWorld(state, [
      WorldEvent.recordMemory(MemoryRecord(id: 'bad-summary', ownerId: 'player',
        kind: MemoryKind.summary, text: 'private', importance: 100, evidenceId: 'bad',
        revision: 2, origin: MemoryOrigin.extractiveSummary, sourceMemoryIds: ['private'])),
    ]), throwsFormatException);
    expect(() => engine.changeStatus(state: state, ownerId: 'player',
      memoryId: 'private', status: MemoryStatus.archived, evidenceId: 'bad'),
      throwsFormatException);
  });

  test('budget is enforced without discarding pinned records or explicit player intent', () {
    var state = initial();
    state = reduceWorld(state, [engine.curate(state: state,
      id: 'pin', ownerId: 'player', text: List.filled(200, 'important').join(' '),
      subject: 'permanent fact', value: 'important', evidenceId: 'curator',
      revision: 1, pinned: true)]);
    final data = prompt(state, intent('large', 1, PlayerAction.say('Keep my entire action.'), budget: 8000));
    expect(canonicalJson(data['longTermMemory']), contains('"id":"pin"'));
    expect((data['action'] as Map)['text'], 'Keep my entire action.');
    final request = intent('small', 1, PlayerAction.say('Keep my entire action.'), budget: 700);
    final plan = reduceWorld(state, planAction(state, request.action, 1));
    expect(() => context.narration(intent: request, scenario: scenario,
      before: state, planned: plan, history: []), throwsA(isA<AiFailure>()
      .having((e) => e.kind, 'kind', AiFailureKind.budget)));
  });

  test('multilingual terms and complete-name matching are deterministic', () {
    expect(memoryTerms('স্মৃতি ফিরিয়ে দাও'), contains('স্মৃতি'));
    expect(memoryTerms('魔法学院'), contains('魔法'));
    expect(mentionedMemoryEntities(scenario, 'Ari visited the Hall.'),
      containsAll(['npc:ari', 'location:hall']));
    expect(mentionedMemoryEntities(scenario, 'A book about bowling.'), isEmpty);
  });

  test('observation capture deduplicates only exact scoped evidence', () {
    final request = intent('observe', 0, PlayerAction.act('Look.'));
    final record = KnowledgeRecord(id: 'obs', holderId: 'player',
      claim: 'A bell rings.', source: 'turn:observe', confidence: 60);
    final state = accept(initial(), request, 'A bell rings.',
      observations: [WorldEvent.recordKnowledge(record)]);
    final observations = state.memories.values.where((m) => m.origin == MemoryOrigin.observation);
    expect(observations.single.text, 'A bell rings.');
    expect(state.facts, isEmpty);
    final next = intent('next', 1, PlayerAction.act('Listen.'));
    final repeated = WorldEvent.recordKnowledge(KnowledgeRecord(id: 'obs2',
      holderId: 'player', claim: 'A bell rings.', source: 'turn:next', confidence: 60));
    final changed = accept(state, next, 'A bell rings.', observations: [repeated]);
    expect(changed.memories.values.where((m) => m.origin == MemoryOrigin.observation), hasLength(1));
    expect(() => engine.capture(intent: next, scenario: scenario, before: state,
      narration: 'Silence.', observations: [repeated]), throwsFormatException);
  });

  test('unspaced CJK retrieval enforces its term cap within a single word', () {
    final runes = List.generate(6000, (index) => 0x4e00 + index);
    final text = String.fromCharCodes(runes);
    final terms = memoryTerms(text);
    expect(terms, hasLength(256));
    expect(terms.first, String.fromCharCodes(runes.take(2)));
    expect(terms.last, String.fromCharCodes(runes.skip(255).take(2)));
    expect(memoryTerms(text).toList(), terms.toList());
    final words = List.generate(255, (index) => 'word$index').join(' ');
    final combined = memoryTerms('$words $text');
    expect(combined, hasLength(256));
    expect(combined.last, String.fromCharCodes(runes.take(2)));
    expect(combined, isNot(contains(String.fromCharCodes(runes.skip(1).take(2)))));
    expect(memoryTerms('${List.filled(10000, 'x').join()} sentinel'), {'sentinel'});
  });

  test('legacy observation projection packs distinct claims rather than repeated text', () {
    final records = [
      for (var i = 0; i < 20; i++)
        KnowledgeRecord(id: 'repeated:$i', holderId: 'player',
          claim: 'The cobalt key is in the cabinet.', source: 'turn:$i', confidence: 100),
      KnowledgeRecord(id: 'alternative', holderId: 'player',
        claim: 'The cobalt key is not in the cabinet.', source: 'old-report', confidence: 90),
      KnowledgeRecord(id: 'other', holderId: 'player',
        claim: 'The cabinet is locked.', source: 'old-observation', confidence: 70),
    ];
    final state = WorldState.fromJson({
      ...initial().toJson(),
      'knowledge': {for (final record in records) record.id: record.toJson()},
    });
    final request = intent('distinct-observations', 21,
      PlayerAction.say('Check the cobalt key and cabinet.'));
    final data = prompt(state, request);
    expect(data['playerObservations'], [
      'The cobalt key is in the cabinet.',
      'The cobalt key is not in the cabinet.',
      'The cabinet is locked.',
    ]);
    expect(state.knowledge, hasLength(records.length));
  });

  test('large observation ranking preserves score order, ties, pins and owner privacy', () {
    final records = [
      for (var index = 0; index < 1000; index++) KnowledgeRecord(
        id: 'observation:${index.toString().padLeft(4, '0')}',
        holderId: 'player',
        claim: 'Account $index mentions ${index.isEven ? 'the cobalt key' : 'a garden'} near the hall.',
        source: 'past:$index', confidence: index % 101,
      ),
    ];
    final private = KnowledgeRecord(id: 'private', holderId: 'npc:ari',
      claim: 'PRIVATE_COBALT_SECRET', source: 'npc-note', confidence: 100, isSecret: true);
    final pin = MemoryRecord(id: 'pin', kind: MemoryKind.semantic,
      ownerId: 'player', text: 'The sapphire compass belongs to the reader.',
      importance: 100, evidenceId: 'curator', revision: 1,
      origin: MemoryOrigin.curated, pinned: true,
      subjectKey: 'compass owner', claimValue: 'reader');
    WorldState snapshot(Iterable<KnowledgeRecord> visible) => WorldState.fromJson({
      ...initial().toJson(),
      'knowledge': {for (final record in [...visible, private]) record.id: record.toJson()},
      'memories': {pin.id: pin.toJson()},
    });
    final request = intent('rank-many', 1001, PlayerAction.say('Where is the cobalt key?'));
    final query = memoryTerms(request.action.text);
    final expected = records.toList()..sort((a, b) {
      int score(KnowledgeRecord record) =>
          memoryTerms(record.claim).intersection(query).length * 100 + record.confidence;
      final comparison = score(b).compareTo(score(a));
      return comparison != 0 ? comparison : a.id.compareTo(b.id);
    });
    final data = prompt(snapshot(records), request);
    expect(data['playerObservations'], expected.take(8).map((record) => record.claim).toList());
    expect(canonicalJson(data['longTermMemory']), contains('"id":"pin"'));
    expect(canonicalJson(data), isNot(contains('PRIVATE_COBALT_SECRET')));
    expect(canonicalJson(prompt(snapshot(records.reversed), request)), canonicalJson(data));
  });
}
