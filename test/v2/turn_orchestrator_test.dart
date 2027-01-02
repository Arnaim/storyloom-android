import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/character_engine.dart';
import 'package:storyyou/v2/application/memory_engine.dart';
import 'package:storyyou/v2/application/narration_validator.dart';
import 'package:storyyou/v2/application/local_turn_planner.dart';
import 'package:storyyou/v2/application/relationship_engine.dart';
import 'package:storyyou/v2/application/timeline_repository.dart';
import 'package:storyyou/v2/application/turn_journal.dart';
import 'package:storyyou/v2/application/turn_orchestrator.dart';
import 'package:storyyou/v2/domain/character_profile.dart';
import 'package:storyyou/v2/domain/character_state.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/narrative_models.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/roleplay_input.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/simulation_models.dart';
import 'package:storyyou/v2/domain/social_models.dart';
import 'package:storyyou/v2/domain/world_event.dart';
import 'package:storyyou/v2/domain/world_records.dart';
import 'package:storyyou/v2/infrastructure/sqlite_timeline_repository.dart';

typedef _Script = Stream<AiStreamEvent> Function(AiRequest, AiCancellation);

final class _Gateway implements AiGateway {
  final scripts = <_Script>[];
  final calls = <AiRequest>[];
  @override
  Stream<AiStreamEvent> generate(AiRequest request, AiCancellation cancellation) {
    calls.add(request);
    if (scripts.isEmpty) throw StateError('Unexpected AI request');
    return scripts.removeAt(0)(request, cancellation);
  }

  @override
  Future<List<AiModel>> discover(AiProfile profile, AiCancellation cancellation) async => [];
}

AiCompleted _completed(String text) => AiCompleted(
  text: text, usage: const AiUsage(totalTokens: 10),
  attempts: 1, estimatedInputTokens: 50,
);

_Script _reply(String text) => (_, _) async* {
  yield AiDelta(text);
  yield _completed(text);
};

Matcher _failure(AiFailureKind kind) =>
    isA<AiFailure>().having((e) => e.kind, 'kind', kind);

void main() {
  sqfliteFfiInit();
  final factory = databaseFactoryFfi;
  final profile = AiProfile(id: 'test-free', provider: AiProvider.openRouter,
    model: 'openrouter/free', freeOnly: true, supportsJson: true);
  final scenario = ScenarioDefinition(
    id: 'fixture', revision: 1, title: 'Fixture',
    rating: AudienceRating.general, rpgEnabled: false,
    actors: [
      ScenarioEntity(id: 'npc:a', name: 'Ari', source: {'personality': 'Curious'}),
      ScenarioEntity(id: 'npc:b', name: 'Bo', source: {'personality': 'Cautious'}),
    ],
    locations: [
      ScenarioEntity(id: 'location:hall', name: 'Hall', source: {}),
      ScenarioEntity(id: 'location:garden', name: 'Garden', source: {}),
    ],
    source: {'rules': 'Respect the player.', 'opening_scene': 'A quiet hall.'},
  );

  late Directory temp;
  late String path;
  late SqliteTimelineRepository repo;
  late _Gateway gateway;
  late TurnOrchestrator engine;

  void setupEngine() {
    gateway = _Gateway();
    engine = TurnOrchestrator(timelines: repo, journal: repo, gateway: gateway);
  }

  TurnIntent intent(String requestId, int head, {
    String timeline = 'root', PlayerAction? action, bool extract = false,
    int budget = 8000, String? branchId, int? branchRevision,
  }) => TurnIntent(
    requestId: requestId, sourceId: timeline, expectedHead: head,
    action: action ?? PlayerAction.say('Hello'), profile: profile,
    extractObservations: extract, inputTokenBudget: budget,
    branchId: branchId, branchRevision: branchRevision,
  );

  Future<void> reopen() async {
    await repo.close();
    repo = await SqliteTimelineRepository.open(factory: factory, path: path);
    setupEngine();
  }

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('storyloom-m3-');
    path = p.join(temp.path, SqliteTimelineRepository.databaseName);
    repo = await SqliteTimelineRepository.open(factory: factory, path: path);
    setupEngine();
    await repo.create(timelineId: 'root', scenario: scenario,
      mode: ExperienceMode.livingWorld, playerName: 'Player', randomSeed: 7);
  });

  tearDown(() async {
    await repo.close();
    await temp.delete(recursive: true);
  });

  test('third-person author direction stays separate from speech through history and reopen', () async {
    const cue = '*she starts speaking bout the demon lord attacking the world and thus they summoned heroes which is apparently us and then told us to say status to see our stats*';
    const prior = 'Ari explains that they had expected a single scholar-knight.';
    gateway.scripts.addAll([_reply(prior), _reply('Ari: "Our kingdom faces a threat. You can check your aptitude with the word status."')]);
    await engine.submit(intent('opening-author', 0, action: PlayerAction.opening()));
    final direction = PlayerAction.roleplay(cue);
    final outcome = await engine.submit(TurnIntent(
      requestId: 'author-cue', sourceId: 'root', expectedHead: 1, action: direction,
      profile: profile, simulationRulesVersion: adaptiveSimulationRulesVersion));
    final request = gateway.calls.last;
    final payload = decodeObject(request.messages.last.text);
    final segment = (payload['roleplaySegments'] as List).single as Map;
    expect(segment['meaning'], 'sceneDirection');
    expect(segment['channel'], 'narrated');
    expect(segment['text'], parseRoleplay(cue).single.text);
    expect(payload.containsKey('dialogueTargetId'), isFalse);
    expect(canonicalJson(payload['recentTurns']), contains(prior));
    expect(request.messages.first.text, contains('Carry out that direction'));
    expect(request.messages.first.text, contains('not as an in-world request'));
    expect(outcome.state.knowledge.values.where((record) =>
      record.source == 'turn:author-cue' && record.holderId != 'player' &&
      record.claim.contains('demon lord')), isEmpty);
    expect(outcome.turn.action, cue);
    expect(outcome.state.memories.values.where((record) =>
      record.ownerId != 'player' && record.text.contains('demon lord')), isEmpty);

    await reopen();
    gateway.scripts.add(_reply('Ari waits as the class discusses the explanation.'));
    await engine.submit(TurnIntent(
      requestId: 'author-followup', sourceId: 'root', expectedHead: 2,
      action: PlayerAction.roleplay('*I wonder if she knows more.*'),
      profile: profile, simulationRulesVersion: adaptiveSimulationRulesVersion));
    final next = decodeObject(gateway.calls.single.messages.last.text);
    final nextSegment = (next['roleplaySegments'] as List).single as Map;
    expect(nextSegment['meaning'], 'privateThought');
    final recent = next['recentTurns'] as List;
    final last = recent.last as Map;
    expect(last['action'], cue);
    expect((last['roleplaySegments'] as List).single, segment);
    expect(last['narrationExcerpt'], outcome.turn.narration);
  });

  test('invalid narrative replies never reach accepted history or memory', () async {
    gateway.scripts.add(_reply('A quiet hall.'));
    await engine.submit(intent('opening-validation', 0, action: PlayerAction.opening()));
    final snapshot = canonicalJson((await repo.head('root')).state.toJson());
    final request = TurnIntent(requestId: 'agency-violation', sourceId: 'root',
      expectedHead: 1, action: PlayerAction.roleplay('No, I will not go.'),
      profile: profile, simulationRulesVersion: narrativeSimulationRulesVersion);
    gateway.scripts.add(_reply('Player: "Yes, I agree to go."'));
    await expectLater(engine.submit(request), throwsA(isA<NarrationRejected>()
      .having((e) => e.reason, 'reason', NarrationRejection.playerSpeech)));
    expect(canonicalJson((await repo.head('root')).state.toJson()), snapshot);
    expect((await repo.history('root')), hasLength(1));
    expect((await repo.lookup(request.requestId))?.failureCode, 'narration.playerSpeech');
    expect(gateway.calls, hasLength(2));
    gateway.scripts.add(_reply('Ari: "Alright. You do not have to go."'));
    final accepted = await engine.submit(request, retry: true);
    expect(accepted.turn.narration, contains('do not have to go'));
    expect(accepted.state.memories.containsKey('episode:agency-violation'), isTrue);
    expect(gateway.calls, hasLength(3));
  });

  test('out-of-character rewrite guidance is journaled separately and never spoken', () async {
    gateway.scripts.addAll([_reply('Opening.'), _reply('An unwanted event.')]);
    await engine.submit(intent('opening-correction', 0, action: PlayerAction.opening()));
    final original = TurnIntent(requestId: 'original-correction', sourceId: 'root',
      expectedHead: 1, action: PlayerAction.roleplay('Can we talk?'), profile: profile,
      simulationRulesVersion: narrativeSimulationRulesVersion);
    await engine.submit(original);
    final rewrite = await engine.regeneration(requestId: 'corrected', sourceId: 'root',
      expectedHead: 2, replaceRevision: 2, branchId: 'corrected-branch', profile: profile,
      rewriteDirection: 'Stay in the present conversation.');
    expect(TurnIntent.fromJson(rewrite.toJson()).rewriteDirection, rewrite.rewriteDirection);
    gateway.scripts.add(_reply('Ari: "Of course."'));
    final accepted = await engine.submit(rewrite);
    final payload = decodeObject(gateway.calls.last.messages.last.text);
    expect(payload['rewriteDirection'], 'Stay in the present conversation.');
    expect((payload['action'] as Map)['text'], 'Can we talk?');
    expect(accepted.turn.action, original.action.text);
    expect(accepted.state.memories['episode:corrected']?.text, isNot(contains('Stay in the present')));
    expect((await repo.history('root')).last.narration, 'An unwanted event.');
    expect((await repo.listChats()).single.id, 'corrected-branch');
  });

  test('long chat recalls exact older evidence without a second AI request', () async {
    final padding = List.filled(1100, 'x').join();
    gateway.scripts.add(_reply('Start $padding The sapphire compass is behind the bookshelf. $padding End.'));
    await engine.submit(intent('opening-recall', 0, action: PlayerAction.opening()));
    for (var i = 1; i <= 9; i++) {
      gateway.scripts.add(_reply('The hall remains quiet.'));
      await engine.submit(TurnIntent(requestId: 'recall-filler-$i', sourceId: 'root',
        expectedHead: i, action: PlayerAction.roleplay('*I wait quietly.*'), profile: profile,
        simulationRulesVersion: narrativeSimulationRulesVersion));
    }
    gateway.scripts.add(_reply('Behind the bookshelf.'));
    final answer = await engine.submit(TurnIntent(requestId: 'recall-question', sourceId: 'root',
      expectedHead: 10, action: PlayerAction.roleplay('Where is the sapphire compass?'),
      profile: profile, simulationRulesVersion: narrativeSimulationRulesVersion));
    expect(answer.turn.narration, 'Behind the bookshelf.');
    expect(gateway.calls, hasLength(11));
    final data = decodeObject(gateway.calls.last.messages.last.text);
    expect(canonicalJson(data['recalledTranscript']), contains('behind the bookshelf'));
    expect((await repo.history('root')), hasLength(11));
  });

  test('narrative travel reconciles only an explicit allowed arrival in one request', () async {
    gateway.scripts.add(_reply('The hall is quiet.'));
    await engine.submit(intent('opening', 0, action: PlayerAction.opening()));
    TurnIntent travel(String id, int revision, String input) => TurnIntent(
      requestId: id, sourceId: 'root', expectedHead: revision,
      action: PlayerAction.roleplay(input), profile: profile,
      simulationRulesVersion: narrativeSimulationRulesVersion);
    gateway.scripts.add(_reply('You reach the garden.\n[[SCENE_MOVE:ARRIVED]]'));
    final moved = await engine.submit(travel('walk', 1, '*I walk to the Garden.*'));
    expect(moved.state.actorLocations['player'], 'location:garden');
    expect(moved.turn.narration, 'You reach the garden.');
    expect(gateway.calls, hasLength(2));
    expect(gateway.calls.last.messages.last.text, contains('narrativeTravel'));
    gateway.scripts.add(_reply('The door to the hall is locked.\n[[SCENE_MOVE:STAY]]'));
    final stayed = await engine.submit(travel('blocked', 2, '*I enter the Hall.*'));
    expect(stayed.state.actorLocations['player'], 'location:garden');
    expect(stayed.turn.narration, isNot(contains('SCENE_MOVE')));
    await reopen();
    expect((await repo.head('root')).state.actorLocations['player'], 'location:garden');
    expect((await repo.history('root')).last.narration, stayed.turn.narration);
  });

  test('malformed movement outcome never commits or silently changes location', () async {
    gateway.scripts.add(_reply('A quiet hall.'));
    await engine.submit(intent('opening', 0, action: PlayerAction.opening()));
    final action = TurnIntent(requestId: 'bad-travel', sourceId: 'root', expectedHead: 1,
      action: PlayerAction.roleplay('*I walk to the Garden.*'), profile: profile,
      simulationRulesVersion: narrativeSimulationRulesVersion);
    final before = canonicalJson((await repo.head('root')).state.toJson());
    gateway.scripts.add(_reply('You arrive somewhere. No outcome marker.'));
    await expectLater(engine.submit(action), throwsFormatException);
    expect(canonicalJson((await repo.head('root')).state.toJson()), before);
    expect(await repo.history('root'), hasLength(1));
  });

  test('versioned plans preserve old intents and round trip through journal and backups', () async {
    final legacy = intent('legacy-open', 0, action: PlayerAction.opening());
    expect(legacy.toJson().containsKey('simulationRulesVersion'), isFalse);
    expect(TurnIntent.fromJson(legacy.toJson()).simulationRulesVersion,
      legacySimulationRulesVersion);
    gateway.scripts.add(_reply('An ordinary opening.'));
    final first = await engine.submit(legacy);
    expect(first.turn.toJson().containsKey('simulationRulesVersion'), isFalse);
    final modern = TurnIntent(requestId: 'modern-wait', sourceId: 'root',
      expectedHead: 1, action: PlayerAction.wait(15), profile: profile,
      simulationRulesVersion: currentSimulationRulesVersion);
    expect(TurnIntent.fromJson(modern.toJson()).simulationRulesVersion,
      currentSimulationRulesVersion);
    expect(() => TurnIntent.fromJson({...modern.toJson(), 'simulationRulesVersion': 999}),
      throwsFormatException);
    gateway.scripts.add(_reply('The hall grows quiet.'));
    final second = await engine.submit(modern);
    expect(second.turn.simulationRulesVersion, currentSimulationRulesVersion);
    expect(TurnCommit.fromJson(second.turn.toJson()).simulationRulesVersion,
      currentSimulationRulesVersion);
    expect((await repo.lookup(modern.requestId))!.intent.simulationRulesVersion,
      currentSimulationRulesVersion);
    final saved = canonicalJson(second.state.toJson());
    await reopen();
    final history = await repo.history('root');
    expect(history.map((turn) => turn.simulationRulesVersion),
      [legacySimulationRulesVersion, currentSimulationRulesVersion]);
    expect(canonicalJson((await repo.head('root')).state.toJson()), saved);
    final exported = await repo.backups.exportAdventure('root');
    expect(exported.timelines.single.turns.map((turn) => turn.simulationRulesVersion),
      [legacySimulationRulesVersion, currentSimulationRulesVersion]);
    final restored = await repo.backups.restore(exported, newAdventureId: 'version-copy');
    expect(canonicalJson((await repo.head(restored.selectedTimelineId)).state.toJson()), saved);
    expect((await repo.history(restored.selectedTimelineId)).last.simulationRulesVersion,
      currentSimulationRulesVersion);
    final rewrite = await engine.regeneration(requestId: 'version-rewrite', sourceId: 'root',
      expectedHead: 2, replaceRevision: 1, branchId: 'version-branch', profile: profile);
    expect(rewrite.simulationRulesVersion, legacySimulationRulesVersion);
    expect(gateway.calls, isEmpty);
  });

  test('opening, speech, action, explicit wait and move commit local chronology', () async {
    final actions = [PlayerAction.opening(), PlayerAction.say('Hello'),
      PlayerAction.act('Look around'), PlayerAction.continueStory(),
      PlayerAction.wait(30), PlayerAction.move('location:hall')];
    final minutes = [0, 1, 6, 11, 41, 46];
    for (var i = 0; i < actions.length; i++) {
      gateway.scripts.add(_reply('Scene $i.'));
      final result = await engine.submit(intent('r$i', i, action: actions[i]));
      expect(result.revision, i + 1);
      expect(result.state.minute, minutes[i]);
      expect(result.turn.playerAction?.kind, actions[i].kind);
      expect(result.narrationUsage?.totalTokens, 10);
      expect((await repo.lookup('r$i'))?.status, TurnStatus.committed);
    }
    expect(gateway.calls, hasLength(6));
    expect((await repo.head('root')).state.actorLocations['player'], 'location:hall');
    expect((await repo.history('root')).last.playerAction?.destinationId, 'location:hall');
  });

  test('draft streaming is not committed before completion', () async {
    final observed = Completer<void>();
    final release = Completer<void>();
    gateway.scripts.add((_, _) async* {
      yield const AiDelta('A door');
      await release.future;
      yield const AiDelta(' opens.');
      yield _completed('A door opens.');
    });
    final drafts = <String>[];
    final task = engine.submit(intent('draft', 0), onDraft: (text) {
      drafts.add(text);
      if (!observed.isCompleted) observed.complete();
    });
    await observed.future;
    expect((await repo.lookup('draft'))?.status, TurnStatus.pending);
    expect(await repo.history('root'), isEmpty);
    expect((await repo.head('root')).state.minute, 0);
    release.complete();
    final result = await task;
    expect(drafts.join(), result.turn.narration);
    expect((await repo.head('root')).revision, 1);
  });

  test('same committed intent is idempotent even after another turn', () async {
    gateway.scripts.addAll([_reply('First.'), _reply('Second.')]);
    final first = intent('same', 0);
    await engine.submit(first);
    await engine.submit(intent('next', 1));
    final retry = await engine.submit(first);
    expect(retry.alreadyCommitted, isTrue);
    expect(retry.revision, 1);
    expect(retry.state.minute, 1);
    expect(gateway.calls, hasLength(2));
    await expectLater(engine.submit(intent('same', 0, action: PlayerAction.say('Different'))),
      throwsA(isA<RequestConflict>()));
    expect((await repo.head('root')).revision, 2);
  });

  test('failed stream preserves state and requires explicit retry', () async {
    gateway.scripts.add((_, _) async* {
      yield const AiDelta('Partial');
      throw const AiFailure(AiFailureKind.network);
    });
    final request = intent('failure', 0);
    await expectLater(engine.submit(request), throwsA(_failure(AiFailureKind.network)));
    expect(await repo.history('root'), isEmpty);
    expect((await repo.lookup('failure'))?.status, TurnStatus.failed);
    await expectLater(engine.submit(request), throwsA(isA<TurnNotRetryable>()));
    expect(gateway.calls, hasLength(1));
    gateway.scripts.add(_reply('Recovered.'));
    expect((await engine.submit(request, retry: true)).revision, 1);
    expect((await repo.lookup('failure'))?.attempt, 2);
  });

  test('cancellation after draft leaves no turn and no elapsed time', () async {
    gateway.scripts.add((_, token) async* {
      yield const AiDelta('Draft');
      token.check();
      yield _completed('Draft');
    });
    await expectLater(engine.submit(intent('cancel', 0),
      onDraft: (_) { engine.cancel('cancel'); }),
      throwsA(_failure(AiFailureKind.cancelled)));
    expect((await repo.lookup('cancel'))?.status, TurnStatus.cancelled);
    expect(await repo.history('root'), isEmpty);
    expect((await repo.head('root')).state.minute, 0);
    expect(engine.cancel('cancel'), isFalse);
  });

  test('missing completion and mismatched final text never commit', () async {
    gateway.scripts.addAll([
      (_, _) async* { yield const AiDelta('Draft only'); },
      (_, _) async* {
        yield const AiDelta('One');
        yield _completed('Two');
      },
    ]);
    for (final id in ['missing', 'mismatch']) {
      await expectLater(engine.submit(intent(id, 0)), throwsA(_failure(AiFailureKind.protocol)));
      expect((await repo.lookup(id))?.status, TurnStatus.failed);
    }
    expect(await repo.history('root'), isEmpty);
  });

  test('stale head, invalid move and tiny budget are rejected before AI', () async {
    await expectLater(engine.submit(intent('stale', 1)), throwsA(isA<RevisionConflict>()));
    await expectLater(engine.submit(intent('move', 0, action: PlayerAction.move('missing'))),
      throwsFormatException);
    await expectLater(engine.submit(intent('budget', 0, budget: 1)),
      throwsA(_failure(AiFailureKind.budget)));
    expect(gateway.calls, isEmpty);
    expect(await repo.lookup('stale'), isNull);
    expect((await repo.lookup('move'))?.status, TurnStatus.failed);
    expect(await repo.history('root'), isEmpty);
  });

  test('persistent ownership prevents concurrent generation and direct writes', () async {
    final entered = Completer<void>();
    final release = Completer<void>();
    gateway.scripts.add((_, _) async* {
      entered.complete();
      await release.future;
      yield _completed('Only one.');
    });
    final first = engine.submit(intent('first', 0));
    await entered.future;
    final otherEngine = TurnOrchestrator(timelines: repo, journal: repo, gateway: gateway);
    await expectLater(otherEngine.submit(intent('second', 0)), throwsA(isA<TurnBusy>()));
    await expectLater(repo.commit(TurnCommit(timelineId: 'root', requestId: 'raw',
      expectedRevision: 0, action: 'x', narration: 'y', events: [])),
      throwsA(isA<TurnBusy>()));
    release.complete();
    await first;
    expect(gateway.calls, hasLength(1));
  });

  test('crash recovery marks interrupted and does not auto-submit', () async {
    final request = intent('interrupted', 0, action: PlayerAction.wait(12));
    final old = await repo.stage(request);
    await reopen();
    expect(await repo.recoverInterrupted(), 1);
    final saved = (await repo.lookup('interrupted'))!;
    expect(saved.status, TurnStatus.interrupted);
    expect(canonicalJson(saved.intent.toJson()), canonicalJson(request.toJson()));
    expect(gateway.calls, isEmpty);
    expect(await repo.pending(), isEmpty);
    expect(await repo.history('root'), isEmpty);
    final newAttempt = await repo.stage(saved.intent, retry: true);
    expect(newAttempt.attempt, old.attempt + 1);
    final turn = TurnCommit(timelineId: 'root', requestId: old.intent.requestId,
      expectedRevision: 0, action: request.action.text, playerAction: request.action,
      narration: 'Old process.', events: [WorldEvent.advanceTime(12)]);
    await expectLater(repo.finalize(old, turn, checkCancellation: () {}),
      throwsA(isA<TurnBusy>()));
    await repo.finishFailure('interrupted', newAttempt.attempt, TurnStatus.failed, 'test');
    gateway.scripts.add(_reply('Recovered safely.'));
    expect((await engine.submit(saved.intent, retry: true)).state.minute, 12);
  });

  test('regeneration creates an alternative only after successful completion', () async {
    gateway.scripts.addAll([_reply('Original A.'), _reply('Original B.')]);
    await engine.submit(intent('a', 0, action: PlayerAction.wait(10)));
    await engine.submit(intent('b', 1, action: PlayerAction.act('Leave')));
    final before = canonicalJson((await repo.head('root')).state.toJson());
    final rewrite = await engine.regeneration(requestId: 'rewrite', sourceId: 'root',
      expectedHead: 2, replaceRevision: 1, branchId: 'alternative', profile: profile);
    expect(rewrite.action.kind, PlayerActionKind.wait);
    expect(rewrite.action.minutes, 10);
    gateway.scripts.add((_, _) async* {
      throw const AiFailure(AiFailureKind.policy);
    });
    await expectLater(engine.submit(rewrite), throwsA(_failure(AiFailureKind.policy)));
    expect(await repo.list(), hasLength(1));
    gateway.scripts.add(_reply('Alternative A.'));
    final outcome = await engine.submit(rewrite, retry: true);
    expect(outcome.timelineId, 'alternative');
    expect(outcome.state.minute, 10);
    expect((await repo.history('alternative')).single.narration, 'Alternative A.');
    expect((await repo.history('root')).map((t) => t.narration), ['Original A.', 'Original B.']);
    expect(canonicalJson((await repo.head('root')).state.toJson()), before);
    final count = gateway.calls.length;
    expect((await engine.submit(rewrite)).alreadyCommitted, isTrue);
    expect(gateway.calls, hasLength(count));
  });

  test('editing a historical action preserves inherited prefix and future original', () async {
    gateway.scripts.addAll([_reply('A.'), _reply('B.'), _reply('C.')]);
    await engine.submit(intent('a', 0));
    await engine.submit(intent('b', 1));
    await engine.submit(intent('c', 2));
    final edit = await engine.regeneration(requestId: 'edit', sourceId: 'root',
      expectedHead: 3, replaceRevision: 2, branchId: 'edited', profile: profile,
      editedAction: PlayerAction.wait(20));
    gateway.scripts.add(_reply('Edited B.'));
    final result = await engine.submit(edit);
    expect(result.state.minute, 21);
    expect((await repo.history('edited')).map((t) => t.narration), ['A.', 'Edited B.']);
    expect((await repo.history('root')).map((t) => t.narration), ['A.', 'B.', 'C.']);
  });

  test('cancellation at last transaction guard rolls back fork and ledger', () async {
    gateway.scripts.add(_reply('Original.'));
    await engine.submit(intent('original', 0));
    final request = intent('fork-cancel', 1, branchId: 'cancelled-branch', branchRevision: 0);
    final entry = await repo.stage(request);
    final turn = TurnCommit(timelineId: request.targetId, requestId: request.requestId,
      expectedRevision: 0, action: request.action.text, playerAction: request.action,
      narration: 'Replacement.', events: const LocalTurnPlanner().plan(
        scenario: scenario, before: await repo.loadAt('root', 0),
        action: request.action, revision: 1, requestId: request.requestId).events);
    var checks = 0;
    await expectLater(repo.finalize(entry, turn, checkCancellation: () {
      if (++checks == 3) throw const AiFailure(AiFailureKind.cancelled);
    }), throwsA(_failure(AiFailureKind.cancelled)));
    expect(checks, 3);
    expect(await repo.list(), hasLength(1));
    expect((await repo.lookup('fork-cancel'))?.status, TurnStatus.pending);
    expect((await repo.history('root')).single.narration, 'Original.');
    await repo.finishFailure('fork-cancel', entry.attempt, TurnStatus.cancelled, 'cancelled');
  });

  test('SQLite failure after branch creation rolls back all changes', () async {
    gateway.scripts.add(_reply('Original.'));
    await engine.submit(intent('original', 0));
    final db = await factory.openDatabase(path);
    await db.execute('''
CREATE TRIGGER fail_journal BEFORE UPDATE OF status ON turn_requests
WHEN NEW.status = 'committed'
BEGIN SELECT RAISE(ABORT, 'injected failure'); END
''');
    final request = intent('rollback', 1, branchId: 'failed-branch', branchRevision: 0);
    gateway.scripts.add(_reply('Should not commit.'));
    await expectLater(engine.submit(request), throwsA(isA<DatabaseException>()));
    expect(await repo.list(), hasLength(1));
    expect((await repo.lookup('rollback'))?.status, TurnStatus.failed);
    expect((await repo.history('root')).single.narration, 'Original.');
    await db.execute('DROP TRIGGER fail_journal');
    gateway.scripts.add(_reply('Committed after retry.'));
    expect((await engine.submit(request, retry: true)).timelineId, 'failed-branch');
  });

  test('optional extraction accepts only evidenced player observations', () async {
    gateway.scripts.addAll([
      _reply('A bell rings. The door opens.'),
      _reply('{"observations":[{"quote":"A bell rings."}]}'),
    ]);
    final result = await engine.submit(intent('extract', 0, extract: true));
    expect(gateway.calls.map((r) => r.task), [AiTask.narration, AiTask.extraction]);
    expect(result.state.knowledge.values.single.holderId, 'player');
    expect(result.state.knowledge.values.single.claim, 'A bell rings.');
    expect(result.state.facts, isEmpty);
    expect(result.extractionUsage?.totalTokens, 10);
  });

  test('invalid extracted evidence or unknown schema rejects entire turn', () async {
    gateway.scripts.addAll([
      _reply('A bell rings.'), _reply('{"observations":[{"quote":"Invented."}]}'),
      _reply('A bell rings.'), _reply('{"observations":[],"moveActor":"npc:a"}'),
    ]);
    for (final id in ['invented', 'unknown']) {
      await expectLater(engine.submit(intent(id, 0, extract: true)), throwsFormatException);
      expect((await repo.lookup(id))?.status, TurnStatus.failed);
    }
    expect(await repo.history('root'), isEmpty);
    expect((await repo.head('root')).state.knowledge, isEmpty);
  });

  test('context excludes private persisted NPC knowledge and memories', () async {
    await repo.commit(TurnCommit(timelineId: 'root', requestId: 'seed',
      expectedRevision: 0, action: 'seed', narration: 'Public event.', events: [
        WorldEvent.recordKnowledge(KnowledgeRecord(id: 'private', holderId: 'npc:a',
          claim: 'NPC_SECRET_123', source: 'private', confidence: 80)),
        WorldEvent.recordMemory(MemoryRecord(id: 'private-memory', ownerId: 'npc:b',
          kind: MemoryKind.episodic, text: 'NPC_MEMORY_456', importance: 90, evidenceId: 'seed')),
        WorldEvent.recordKnowledge(KnowledgeRecord(id: 'public', holderId: 'player',
          claim: 'PLAYER_OBSERVATION', source: 'seed', confidence: 60)),
      ]));
    gateway.scripts.add(_reply('Next.'));
    await engine.submit(intent('context', 1));
    final prompt = gateway.calls.single.messages.map((m) => m.text).join();
    expect(prompt, contains('PLAYER_OBSERVATION'));
    expect(prompt, isNot(contains('NPC_SECRET_123')));
    expect(prompt, isNot(contains('NPC_MEMORY_456')));
  });

  test('shutdown cancels active generation and settles journal before close', () async {
    final entered = Completer<void>();
    gateway.scripts.add((_, token) async* {
      final stopped = Completer<void>();
      final remove = token.onCancel(stopped.complete);
      try {
        entered.complete();
        await stopped.future;
        token.check();
        yield _completed('Not committed.');
      } finally {
        remove();
      }
    });
    final task = engine.submit(intent('shutdown', 0));
    final failure = expectLater(task, throwsA(_failure(AiFailureKind.cancelled)));
    await entered.future;
    await engine.shutdown();
    await failure;
    expect((await repo.lookup('shutdown'))?.status, TurnStatus.cancelled);
    expect(await repo.history('root'), isEmpty);
    await expectLater(engine.submit(intent('new', 0)), throwsStateError);
  });

  test('memory capture commits once, persists on restart and follows alternate history', () async {
    gateway.scripts.addAll([_reply('Ari accepts the promise.'), _reply('The hallway is quiet.')]);
    final promise = intent('promise', 0, action: PlayerAction.say('I promise Ari a sapphire compass.'));
    await engine.submit(promise);
    await engine.submit(intent('later', 1, action: PlayerAction.act('Explore the hall')));
    final parent = (await repo.head('root')).state;
    expect(parent.memories['promise:promise']?.isActive, isTrue);
    expect(parent.memories['episode:later']?.revision, 2);
    await reopen();
    final retry = await engine.submit(promise);
    expect(retry.alreadyCommitted, isTrue);
    expect(gateway.calls, isEmpty);
    expect((await repo.head('root')).state.memories, hasLength(parent.memories.length));
    final alternate = await repo.fork(parentId: 'root', revision: 1, newTimelineId: 'alt');
    expect(alternate.state.memories.containsKey('promise:promise'), isTrue);
    expect(alternate.state.memories.containsKey('episode:later'), isFalse);
    gateway.scripts.add(_reply('A different path.'));
    await engine.submit(intent('alt-turn', 1, timeline: 'alt'));
    expect((await repo.head('root')).state.memories.containsKey('episode:alt-turn'), isFalse);
    expect((await repo.head('alt')).state.memories.containsKey('episode:alt-turn'), isTrue);
    final replay = await repo.loadAt('alt', 2);
    expect(canonicalJson(replay.toJson()), canonicalJson((await repo.head('alt')).state.toJson()));
    expect((await repo.history('alt', limit: 2)).map((t) => t.requestId), ['promise', 'alt-turn']);
    expect((await repo.history('alt', limit: 1)).single.requestId, 'alt-turn');
    expect((await repo.history('alt', throughRevision: 1, limit: 1)).single.requestId, 'promise');
  });

  test('failed or cancelled draft leaves no episode or promise in the timeline', () async {
    gateway.scripts.add((_, _) async* {
      yield const AiDelta('Unfinished.');
      throw const AiFailure(AiFailureKind.network);
    });
    final request = intent('failed-memory', 0, action: PlayerAction.say('I promise Ari a book.'));
    await expectLater(engine.submit(request), throwsA(_failure(AiFailureKind.network)));
    expect((await repo.head('root')).state.memories, isEmpty);
    gateway.scripts.add(_reply('Draft only.'));
    await expectLater(engine.submit(intent('cancelled-memory', 0),
      onDraft: (_) { engine.cancel('cancelled-memory'); }),
      throwsA(_failure(AiFailureKind.cancelled)));
    expect((await repo.head('root')).state.memories, isEmpty);
    expect(await repo.history('root'), isEmpty);
  });

  test('curation events survive replay and explicit corrections stay branch-local', () async {
    const curator = MemoryEngine();
    var head = await repo.head('root');
    final first = curator.curate(state: head.state, id: 'claim-1', ownerId: 'player',
      text: 'The gate is north.', subject: 'gate direction', value: 'north',
      evidenceId: 'curator:first', revision: 1, pinned: true);
    await repo.commit(TurnCommit(timelineId: 'root', requestId: 'curation-first',
      expectedRevision: 0, action: 'Curated memory', narration: 'Recorded.',
      events: [first]));
    await repo.fork(parentId: 'root', revision: 1, newTimelineId: 'correction');
    head = await repo.head('correction');
    final corrected = curator.curate(state: head.state, id: 'claim-2', ownerId: 'player',
      text: 'The corrected gate is east.', subject: 'gate direction', value: 'east',
      evidenceId: 'curator:corrected', revision: 2, correctsId: 'claim-1');
    await repo.commit(TurnCommit(timelineId: 'correction', requestId: 'curation-corrected',
      expectedRevision: 1, action: 'Curated correction', narration: 'Recorded.',
      events: [corrected]));
    await reopen();
    final original = (await repo.head('root')).state;
    final alternative = await repo.loadAt('correction', 2);
    expect(original.memories['claim-1']?.status, MemoryStatus.active);
    expect(original.memories.containsKey('claim-2'), isFalse);
    expect(alternative.memories['claim-1']?.status, MemoryStatus.superseded);
    expect(alternative.memories['claim-2']?.pinned, isTrue);
    final invalid = curator.curate(state: alternative, id: 'wrong-revision', ownerId: 'player',
      text: 'Another claim', subject: 'other', value: 'value',
      evidenceId: 'curator:wrong', revision: 99);
    await expectLater(repo.commit(TurnCommit(timelineId: 'correction',
      requestId: 'wrong-revision', expectedRevision: 2, action: 'Edit', narration: 'Recorded.',
      events: [invalid])), throwsFormatException);
    expect((await repo.head('correction')).revision, 2);
  });

  test('character initialization and directed dialogue commit once and replay independently', () async {
    final authored = ScenarioDefinition(id: 'character-revision', revision: 1,
      title: 'Character scenario', rating: AudienceRating.general, rpgEnabled: false,
      actors: [
        ScenarioEntity(id: 'npc:ari', name: 'Ari', source: {
          'character': {'ageYears': 25, 'initialLocationId': 'location:hall',
            'public': {'personality': 'Patient.'},
            'knowledge': ['Ari knows the road.'], 'secrets': ['ARI_SECRET_123'],
            'goals': [{'id': 'study', 'objective': 'Study the archive', 'priority': 80}]},
        }),
        ScenarioEntity(id: 'npc:bo', name: 'Bo', source: {
          'character': {'ageYears': 27, 'initialLocationId': 'location:garden',
            'public': {'personality': 'Curious.'}, 'secrets': ['BO_SECRET_456']},
        }),
      ],
      locations: [
        ScenarioEntity(id: 'location:hall', name: 'Hall', source: {}),
        ScenarioEntity(id: 'location:garden', name: 'Garden', source: {}),
      ], source: {'rules': 'Respect the player.'});
    await repo.create(timelineId: 'cast', scenario: authored, mode: ExperienceMode.livingWorld,
      playerName: 'Player', randomSeed: 8);
    gateway.scripts.addAll([_reply('You arrive at the hall.'), _reply('Ari nods.')]);
    final move = await engine.submit(intent('cast-move', 0, timeline: 'cast',
      action: PlayerAction.move('location:hall')));
    expect(move.state.characters, hasLength(2));
    expect(move.state.characters['npc:ari']?.activeGoalId, 'study');
    expect(move.state.knowledge.values.where((k) => k.isSecret), hasLength(2));
    expect(move.state.knowledge.values.where((k) => k.holderId == 'player'), isEmpty);
    final speech = intent('cast-talk', 1, timeline: 'cast',
      action: PlayerAction.sayTo('npc:ari', 'The amber door is locked.'));
    final heard = await engine.submit(speech);
    expect(heard.state.characters['npc:ari']?.activity, CharacterActivity.converse);
    expect(heard.state.knowledge['speech:cast-talk:npc:ari']?.claim, 'The amber door is locked.');
    expect(heard.state.knowledge.containsKey('speech:cast-talk:npc:bo'), isFalse);
    expect(heard.state.memories['heard:cast-talk:npc:ari']?.ownerId, 'npc:ari');
    final prompt = gateway.calls.last.messages.map((m) => m.text).join();
    expect(prompt, contains('Patient.'));
    expect(prompt, isNot(contains('ARI_SECRET_123')));
    expect(prompt, isNot(contains('BO_SECRET_456')));
    expect(gateway.calls, hasLength(2));
    await reopen();
    final duplicate = await engine.submit(speech);
    expect(duplicate.alreadyCommitted, isTrue);
    expect(gateway.calls, isEmpty);
    expect(canonicalJson(duplicate.state.toJson()), canonicalJson(heard.state.toJson()));
    final alternate = await repo.fork(parentId: 'cast', revision: 1, newTimelineId: 'cast-alt');
    expect(alternate.state.knowledge.containsKey('speech:cast-talk:npc:ari'), isFalse);
    expect(alternate.state.characters['npc:ari']?.activity, CharacterActivity.idle);
    final original = await repo.loadAt('cast', 2);
    expect(original.knowledge['speech:cast-talk:npc:ari']?.claim, 'The amber door is locked.');
    final view = const CharacterEngine().perspective(authored, original, 'npc:ari',
      query: 'amber door', revision: 2);
    expect(view.beliefs.map((k) => k.claim), contains('ARI_SECRET_123'));
    expect(view.beliefs.map((k) => k.claim), isNot(contains('BO_SECRET_456')));
    expect(view.memories.map((m) => m.record.id), contains('heard:cast-talk:npc:ari'));
    await expectLater(engine.submit(intent('cast-remote', 2, timeline: 'cast',
      action: PlayerAction.sayTo('npc:bo', 'Hello.'))), throwsFormatException);
    expect(gateway.calls, isEmpty);
    expect((await repo.head('cast')).revision, 2);
  });

  test('failed first generation does not persist seeded characters or secrets', () async {
    gateway.scripts.add((_, _) async* {
      yield const AiDelta('Unfinished.');
      throw const AiFailure(AiFailureKind.network);
    });
    await expectLater(engine.submit(intent('first-failed', 0)), throwsA(_failure(AiFailureKind.network)));
    final before = (await repo.head('root')).state;
    expect(before.characters, isEmpty);
    expect(before.knowledge, isEmpty);
    expect(await repo.history('root'), isEmpty);
    gateway.scripts.add(_reply('A completed opening.'));
    await engine.submit(intent('first-failed', 0), retry: true);
    expect((await repo.head('root')).state.characters, hasLength(scenario.actors.length));
  });

  test('repository rejects forged character initialization and incorrect event revision', () async {
    final head = await repo.head('root');
    final authored = scenarioCharacters(scenario).first;
    final valid = CharacterState.initial(authored, 1, head.state.minute,
      'scenario:${scenario.id}:${scenario.revision}:${authored.id}');
    final forged = CharacterState(actorId: authored.id, activity: CharacterActivity.idle,
      mood: 0, tension: 0, energy: 100, goals: {
        'fake-goal': CharacterGoalState(id: 'fake-goal', status: GoalStatus.available, progress: 0),
      }, lastRevision: 1, lastMinute: 0, evidenceId: valid.evidenceId);
    await expectLater(repo.commit(TurnCommit(timelineId: 'root', requestId: 'forged',
      expectedRevision: 0, action: 'x', narration: 'y', events: [
        WorldEvent.initializeCharacter(forged),
      ])), throwsFormatException);
    expect((await repo.head('root')).state.characters, isEmpty);
    gateway.scripts.add(_reply('Ready.'));
    await engine.submit(intent('initialize', 0));
    await expectLater(repo.commit(TurnCommit(timelineId: 'root', requestId: 'bad-revision',
      expectedRevision: 1, action: 'x', narration: 'y', events: [
        WorldEvent.characterSignal(authored.id, CharacterSignal.achievement, 99, 'bad'),
      ])), throwsFormatException);
    expect((await repo.head('root')).state.characters[authored.id]?.mood, 0);
    expect((await repo.head('root')).revision, 1);
  });

  ScenarioDefinition socialFixture() => ScenarioDefinition(
    id: 'social-integration', revision: 1, title: 'Social fixture',
    rating: AudienceRating.general, rpgEnabled: false,
    actors: [
      ScenarioEntity(id: 'npc:ari', name: 'Ari', source: {'character': {
        'ageYears': 25, 'initialLocationId': 'hall', 'public': {'personality': 'Patient.'},
      }}),
      ScenarioEntity(id: 'npc:bo', name: 'Bo', source: {'character': {
        'ageYears': 26, 'initialLocationId': 'hall', 'public': {'personality': 'Curious.'},
      }}),
    ],
    locations: [ScenarioEntity(id: 'hall', name: 'Hall', source: {})],
    source: {'playerSocial': {'ageYears': 25}},
  );

  Future<void> createSocialTimeline() async {
    await repo.create(timelineId: 'social', scenario: socialFixture(),
      mode: ExperienceMode.livingWorld, playerName: 'Player', randomSeed: 9);
    gateway.scripts.add(_reply('You arrive in the hall.'));
    await engine.submit(intent('social-start', 0, timeline: 'social',
      action: PlayerAction.move('hall')));
  }

  test('social state commits atomically and survives idempotent retries, restart and forks', () async {
    const relationships = RelationshipEngine();
    await createSocialTimeline();
    final action = intent('social-thanks', 1, timeline: 'social',
      action: PlayerAction.socialTo('npc:ari', SocialGesture.thank));
    gateway.scripts.add(_reply('Ari acknowledges your thanks.'));
    final result = await engine.submit(action);
    final listener = relationships.edge(result.state, 'npc:ari', 'player')!;
    expect(listener.dimensions['trust'], 26);
    expect(relationships.edge(result.state, 'player', 'npc:ari')?.dimensions['trust'], 25);
    expect(result.state.memories['social-gesture:social-thanks:npc:ari']?.kind,
      MemoryKind.relationship);
    expect(gateway.calls, hasLength(2));
    expect(gateway.calls.last.messages.map((m) => m.text).join(), contains('relationshipGuidance'));
    await reopen();
    final duplicate = await engine.submit(action);
    expect(duplicate.alreadyCommitted, isTrue);
    expect(gateway.calls, isEmpty);
    expect(canonicalJson(duplicate.state.toJson()), canonicalJson(result.state.toJson()));
    final fork = await repo.fork(parentId: 'social', revision: 1, newTimelineId: 'social-alt');
    expect(fork.state.relationships, isEmpty);
    final restored = await repo.loadAt('social', 2);
    expect(canonicalJson(restored.toJson()), canonicalJson(result.state.toJson()));
  });

  test('optional extraction persists a witnessed NPC encounter but rejects invented romance', () async {
    const relationships = RelationshipEngine();
    await createSocialTimeline();
    gateway.scripts.addAll([
      _reply('Bo helped Ari carry the box.'),
      _reply('{"observations":[],"socialEvents":[{"from":"npc:ari","to":"npc:bo","signal":"help","quote":"Bo helped Ari carry the box."}]}'),
    ]);
    final result = await engine.submit(intent('social-witness', 1, timeline: 'social',
      action: PlayerAction.continueStory(), extract: true));
    expect(relationships.edge(result.state, 'npc:ari', 'npc:bo')?.social?.positiveExperiences, 1);
    expect(relationships.edge(result.state, 'npc:bo', 'npc:ari'), isNull);
    expect(result.state.memories['social-witness:social-witness:0']?.ownerId, 'npc:ari');
    expect(gateway.calls, hasLength(3));
    gateway.scripts.addAll([
      _reply('Ari and Bo talk.'),
      _reply('{"observations":[],"socialEvents":[{"from":"npc:ari","to":"npc:bo","signal":"expressInterest","quote":"Ari and Bo talk."}]}'),
    ]);
    await expectLater(engine.submit(intent('social-invalid', 2, timeline: 'social',
      action: PlayerAction.continueStory(), extract: true)), throwsFormatException);
    final restored = await repo.loadAt('social', 2);
    expect(canonicalJson(restored.toJson()), canonicalJson(result.state.toJson()));
    expect((await repo.head('social')).revision, 2);
  });

  test('forged social policy and player stance cannot bypass repository validation', () async {
    await createSocialTimeline();
    final wrong = WorldEvent.socialInteraction(SocialInteraction(
      from: 'npc:ari', to: 'player', signal: SocialSignal.help,
      revision: 2, evidenceId: 'turn:forged-policy',
      policy: SocialPolicy(traits: SocialTraits(openness: 100),
        compatibility: 100, romanceEligible: true),
    ));
    await expectLater(repo.commit(TurnCommit(timelineId: 'social', requestId: 'forged-policy',
      expectedRevision: 1, action: 'x', narration: 'y', events: [wrong])), throwsFormatException);
    final head = await repo.head('social');
    final decline = const RelationshipEngine().interaction(socialFixture(), head.state,
      from: 'player', to: 'npc:ari', signal: SocialSignal.declineInterest,
      revision: 2, evidenceId: 'turn:forged-stance');
    await expectLater(repo.commit(TurnCommit(timelineId: 'social', requestId: 'forged-stance',
      expectedRevision: 1, action: 'x', narration: 'y', events: [decline])), throwsFormatException);
    expect((await repo.head('social')).state.relationships, isEmpty);
  });

  ScenarioDefinition directorFixture() => ScenarioDefinition(
    id: 'director-integration', revision: 1, title: 'Director fixture',
    rating: AudienceRating.general, rpgEnabled: false,
    actors: [ScenarioEntity(id: 'npc:ari', name: 'Ari', source: {})],
    locations: [ScenarioEntity(id: 'hall', name: 'Hall', source: {})],
    source: {'narrativeArcs': [
      {'id': 'festival', 'kind': 'personal', 'publicTitle': 'Festival',
        'failWhen': [{'kind': 'minuteAtLeast', 'key': 'clock', 'minute': 60}],
        'steps': [{'id': 'prepare', 'publicHint': 'Festival preparations are open.',
          'completeWhen': [{'kind': 'factEquals', 'key': 'prepared', 'value': 'yes'}]}]},
    ]},
  );

  Future<void> createDirectorTimeline() async {
    await repo.create(timelineId: 'director', scenario: directorFixture(),
      mode: ExperienceMode.story, playerName: 'Player', randomSeed: 12);
  }

  test('narrative progression commits with the turn; failed or cancelled drafts leave it intact', () async {
    await createDirectorTimeline();
    gateway.scripts.add((_, _) async* {
      yield const AiDelta('Draft opening.');
      throw const AiFailure(AiFailureKind.network);
    });
    final opening = intent('director-opening', 0, timeline: 'director',
      action: PlayerAction.opening());
    await expectLater(engine.submit(opening), throwsA(_failure(AiFailureKind.network)));
    expect((await repo.head('director')).state.narrative, isNull);
    gateway.scripts.add(_reply('Ari opens the window.'));
    final accepted = await engine.submit(opening, retry: true);
    expect(accepted.state.narrative?.arcs['festival']?.status, ArcStatus.active);
    final wait = intent('director-wait', 1, timeline: 'director', action: PlayerAction.wait(60));
    gateway.scripts.add(_reply('The festival ends.'));
    await expectLater(engine.submit(wait, onDraft: (_) { engine.cancel('director-wait'); }),
      throwsA(_failure(AiFailureKind.cancelled)));
    expect((await repo.head('director')).state.narrative?.arcs['festival']?.status, ArcStatus.active);
    expect((await repo.head('director')).state.minute, 0);
    gateway.scripts.add(_reply('The festival ends.'));
    final expired = await engine.submit(wait, retry: true);
    expect(expired.state.narrative?.arcs['festival']?.status, ArcStatus.failed);
    expect(expired.state.minute, 60);
    await reopen();
    final restored = await repo.loadAt('director', 2);
    expect(canonicalJson(restored.toJson()), canonicalJson(expired.state.toJson()));
    final branch = await repo.fork(parentId: 'director', revision: 1, newTimelineId: 'director-alt');
    expect(branch.state.narrative?.arcs['festival']?.status, ArcStatus.active);
    expect(branch.state.minute, 0);
  });

  test('deferral and resume are idempotent local metadata turns with zero AI calls', () async {
    await createDirectorTimeline();
    gateway.scripts.add(_reply('A quiet morning.'));
    final first = await engine.submit(intent('director-start', 0, timeline: 'director',
      action: PlayerAction.opening()));
    final defer = intent('director-defer', 1, timeline: 'director',
      action: PlayerAction.chooseArc('festival', ArcChoice.defer), extract: true);
    final deferred = await engine.submit(defer);
    expect(deferred.state.narrative?.arcs['festival']?.deferred, isTrue);
    expect(deferred.state.minute, first.state.minute);
    expect(deferred.state.memories, hasLength(first.state.memories.length));
    expect(deferred.turn.events.single.kind, WorldEventKind.setNarrative);
    expect(gateway.calls, hasLength(1));
    expect((await engine.submit(defer)).alreadyCommitted, isTrue);
    expect(gateway.calls, hasLength(1));
    final resumed = await engine.submit(intent('director-resume', 2, timeline: 'director',
      action: PlayerAction.chooseArc('festival', ArcChoice.resume)));
    expect(resumed.state.narrative?.arcs['festival']?.deferred, isFalse);
    expect(resumed.state.minute, 0);
    expect(gateway.calls, hasLength(1));
  });

  test('repository rejects fabricated resolution and non-narrative effects in a preference turn', () async {
    await createDirectorTimeline();
    gateway.scripts.add(_reply('Opening.'));
    await engine.submit(intent('director-start', 0, timeline: 'director',
      action: PlayerAction.opening()));
    final forged = NarrativeState(revision: 2, minute: 0, pace: NarrativePace.aftermath,
      arcs: {'festival': ArcProgress(status: ArcStatus.resolved, step: 0, changedRevision: 2)},
      lastBeatRevision: 2, evidenceId: 'turn:forged-arc');
    final act = PlayerAction.continueStory();
    await expectLater(repo.commit(TurnCommit(timelineId: 'director', requestId: 'forged-arc',
      expectedRevision: 1, action: act.text, playerAction: act,
      narration: 'Fake result.', events: [WorldEvent.setNarrative(forged)])), throwsFormatException);
    final preference = PlayerAction.chooseArc('festival', ArcChoice.defer);
    await expectLater(repo.commit(TurnCommit(timelineId: 'director', requestId: 'forged-preference',
      expectedRevision: 1, action: preference.text, playerAction: preference,
      narration: 'Fake result.', events: [WorldEvent.advanceTime(5)])), throwsFormatException);
    expect((await repo.head('director')).revision, 1);
    expect((await repo.head('director')).state.narrative?.arcs['festival']?.status, ArcStatus.active);
  });

  test('schema 1 v2 database upgrades without changing existing committed turns', () async {
    await repo.commit(TurnCommit(timelineId: 'root', requestId: 'm1',
      expectedRevision: 0, action: 'old', narration: 'Old turn.', events: [
        WorldEvent.advanceTime(4),
      ]));
    final db = await factory.openDatabase(path);
    await db.execute('DROP TABLE turn_requests');
    await db.execute('PRAGMA user_version = 1');
    await reopen();
    expect((await repo.head('root')).state.minute, 4);
    expect((await repo.history('root')).single.narration, 'Old turn.');
    expect(await repo.pending(), isEmpty);
    gateway.scripts.add(_reply('New turn.'));
    expect((await engine.submit(intent('m3', 1))).revision, 2);
    expect((await repo.history('root')).first.playerAction, isNull);
  });
}
