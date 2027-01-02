import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/character_engine.dart';
import 'package:storyyou/v2/application/narration_validator.dart';
import 'package:storyyou/v2/application/story_continuity.dart';
import 'package:storyyou/v2/application/turn_journal.dart';
import 'package:storyyou/v2/application/turn_orchestrator.dart';
import 'package:storyyou/v2/domain/experience_policy.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/narrative_travel.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/simulation_models.dart';
import 'package:storyyou/v2/infrastructure/built_in_scenario_catalog.dart';
import 'package:storyyou/v2/infrastructure/sqlite_timeline_repository.dart';
import 'package:storyyou/v2/presentation/reader_controller.dart';

/// Offline, deterministic integration test. The generated text below is a
/// deliberately synthetic test fixture, not a story rewrite or live AI sample.
final class _ScriptedGateway implements AiGateway {
  String? next;
  String? nextSummary;
  final calls = <AiRequest>[];

  @override
  Stream<AiStreamEvent> generate(AiRequest request, AiCancellation token) async* {
    calls.add(request);
    token.check();
    final text = request.task == AiTask.summary ? nextSummary : next;
    if (text == null) throw StateError('Unexpected AI call');
    if (request.task == AiTask.summary) {
      nextSummary = null;
    } else {
      next = null;
    }
    yield AiDelta(text);
    token.check();
    yield AiCompleted(text: text, usage: const AiUsage(totalTokens: 30),
      attempts: 1, estimatedInputTokens: request.estimatedInputTokens);
  }

  @override
  Future<List<AiModel>> discover(AiProfile profile, AiCancellation token) async => [];
}

const _pilotIds = {
  'legacy:unhurried-road',
  'legacy:summoned-together',
  'legacy:only-human-beyond-border',
};

final _profile = AiProfile(id: 'catalog-regression-free',
  provider: AiProvider.openRouter, model: 'openrouter/free', freeOnly: true);

void main() {
  sqfliteFfiInit();
  final catalog = BuiltInScenarioCatalog.load().where((definition) =>
    !BuiltInScenarioCatalog.isRetired(definition.id)).toList();

  test('the exact current fourteen scenarios remain discoverable', () {
    expect(catalog, hasLength(14));
    expect(catalog.every((definition) => definition.revision == 2), isTrue);
    expect(catalog.map((definition) => definition.id).toSet().containsAll(_pilotIds), isTrue);
  });

  for (final scenario in catalog) {
    test('v3 accepted conversation: ${scenario.title}', () async {
      await _exercise(scenario, ExperienceMode.story, 12);
    });
    test('v4 adaptive continuity: ${scenario.title}', () async {
      await _exerciseAdaptive(scenario);
    });
    if (_pilotIds.contains(scenario.id)) {
      test('v3 thirty-turn living-world pilot: ${scenario.title}', () async {
        await _exercise(scenario, ExperienceMode.livingWorld, 30);
      });
    }
  }
}

Future<void> _exercise(ScenarioDefinition scenario, ExperienceMode mode,
    int turnsBeforeTravel) async {
  final directory = await Directory.systemTemp.createTemp('storyyou-v3-catalog-');
  final path = p.join(directory.path, SqliteTimelineRepository.databaseName);
  final repo = await SqliteTimelineRepository.open(factory: databaseFactoryFfi, path: path);
  SqliteTimelineRepository? reopened;
  ReaderController? reader;
  try {
    final gateway = _ScriptedGateway();
    final engine = TurnOrchestrator(timelines: repo, journal: repo, gateway: gateway);
    const root = 'catalog-chat';
    const note = 'Keep the immediate conversation unhurried.';
    final policy = ExperiencePolicy.fromScenario(scenario);
    final canonical = canonicalJson(scenario.toJson());
    var current = await repo.create(timelineId: root, scenario: scenario, mode: mode,
      playerName: 'Test protagonist', randomSeed: 71,
      adultOptIn: scenario.rating == AudienceRating.mature);
    await repo.saveStoryNote(root, note);
    expect(gateway.calls, isEmpty);
    expect(current.revision, 0);

    Future<TurnOutcome> send(PlayerAction action, String reply) async {
      final before = current;
      final requestId = 'catalog-turn-${before.revision + 1}';
      final count = gateway.calls.length;
      gateway.next = reply;
      final result = await engine.submit(TurnIntent(
        requestId: requestId, sourceId: current.id, expectedHead: current.revision,
        action: action, profile: _profile, storyNote: await repo.readStoryNote(current.id),
        simulationRulesVersion: action.isRoleplay
          ? narrativeSimulationRulesVersion : currentSimulationRulesVersion,
      ));
      expect(gateway.calls.length, count + 1);
      final request = gateway.calls.last;
      expect(request.estimatedInputTokens, lessThanOrEqualTo(request.inputTokenBudget));
      final data = decodeObject(request.messages.last.text);
      expect(jsonObject(data['action']), action.toJson());
      expect(data['storyNote'], note);
      if (action.kind == PlayerActionKind.opening) {
        expect(data['openingGuide'], scenario.source['opening_scene']);
        if (scenario.source['player_role'] is String) {
          expect(data['playerRole'], isNotEmpty);
        }
      } else {
        final recent = requireList(data['recentTurns'], 'recent turns');
        expect(jsonObject(recent.last)['turn'], before.revision);
      }
      if (action.isRoleplay) {
        expect(data['roleplaySegments'], isNotEmpty);
        expect(canonicalJson(result.state.rpg?.toJson()),
          canonicalJson(before.state.rpg?.toJson()));
        expect(canonicalJson(result.state.scheduled.map(
          (key, value) => MapEntry(key, value.toJson()))),
          canonicalJson(before.state.scheduled.map(
            (key, value) => MapEntry(key, value.toJson()))));
      }
      expect(result.turn.action, action.text);
      expect(result.turn.narration, isNot(contains('[[SCENE_MOVE:')));
      current = await repo.head(result.timelineId);
      expect(current.revision, before.revision + 1);
      return result;
    }

    // Place a distinctive fixture fact in the middle of an accepted reply,
    // outside the normal recent-turn window after the following exchanges.
    final padding = List.filled(1050, 'x').join();
    await send(PlayerAction.opening(),
      'Opening beat. $padding The quartz astrolabe rests inside the blue cabinet. $padding End.');
    final entry = current.state.actorLocations['player'];
    expect(entry, policy.entryLocationId);
    expect(current.state.characters.keys.toSet(), scenario.actors.map((a) => a.id).toSet());
    final local = scenario.actors.where((actor) => const CharacterEngine()
        .canConverse(current.state, 'player', actor.id)).firstOrNull;

    const spoken = 'No, I do not agree yet.';
    const privateThought = 'PRIVATE_CATALOG_THOUGHT';
    final mixed = PlayerAction.roleplay('*I privately think $privateThought.* $spoken',
      targetActorId: local?.id);
    final mixedReply = await send(mixed, 'The refusal is acknowledged. The offer remains open.');
    final turnEvidence = 'turn:${mixedReply.turn.requestId}';
    final heard = mixedReply.state.knowledge.values.where((record) =>
      record.source == turnEvidence && record.holderId != 'player').toList();
    if (local != null) {
      expect(heard.single.holderId, local.id);
      expect(heard.single.claim, spoken);
    }
    expect(heard.every((record) => !record.claim.contains(privateThought)), isTrue);
    expect(mixedReply.state.memories.values.where((record) => record.ownerId != 'player')
      .any((record) => record.text.contains(privateThought)), isFalse);
    expect(current.state.actorLocations['player'], entry);

    while (current.revision < turnsBeforeTravel - 1) {
      final next = current.revision + 1;
      await send(PlayerAction.roleplay('*I listen quietly.*'),
        'The immediate scene continues, exchange $next.');
      expect(current.state.actorLocations['player'], entry);
    }
    const question = 'Where is the quartz astrolabe?';
    const recallReply = 'The quartz astrolabe rests inside the blue cabinet.';
    await send(PlayerAction.roleplay(question), recallReply);
    final recallPayload = decodeObject(gateway.calls.last.messages.last.text);
    expect(canonicalJson(recallPayload['recalledTranscript']), contains('inside the blue cabinet'));
    expect(current.state.memories.values.any((record) => record.sourceMemoryIds.length >= 12), isTrue);

    // A syntactically identifiable agency violation must leave the accepted
    // conversation, world and active chat entry exactly as they were.
    final snapshot = canonicalJson(current.state.toJson());
    final acceptedHead = current;
    final calls = gateway.calls.length;
    gateway.next = 'Test protagonist: "I agree to everything."';
    final invalid = TurnIntent(requestId: 'catalog-rejected', sourceId: current.id,
      expectedHead: current.revision, action: PlayerAction.roleplay('No, thank you.'),
      profile: _profile, simulationRulesVersion: narrativeSimulationRulesVersion);
    await expectLater(engine.submit(invalid), throwsA(isA<NarrationRejected>()));
    expect(gateway.calls.length, calls + 1);
    expect(canonicalJson((await repo.head(root)).state.toJson()), snapshot);
    expect((await repo.history(root)).length, acceptedHead.revision);
    expect((await repo.listChats()).single.id, root);

    // Replace the latest response without exposing another saved chat.
    final rewrite = await engine.regeneration(requestId: 'catalog-rewrite',
      sourceId: root, expectedHead: current.revision, replaceRevision: current.revision,
      branchId: 'corrected-chat', profile: _profile, storyNote: note,
      rewriteDirection: 'Answer the question directly without changing scenes.');
    const corrected = 'It is inside the blue cabinet.';
    gateway.next = corrected;
    await engine.submit(rewrite);
    current = await repo.head('corrected-chat');
    final correctedPayload = decodeObject(gateway.calls.last.messages.last.text);
    expect(correctedPayload['rewriteDirection'], rewrite.rewriteDirection);
    expect(jsonObject(correctedPayload['action'])['text'], question);
    expect((await repo.history(current.id)).last.narration, corrected);
    expect((await repo.history(root)).last.narration, recallReply);
    expect((await repo.listChats()).single.id, current.id);
    expect(await repo.readStoryNote(current.id), note);

    // Use an actual authored reachable destination, not an invented map.
    final possible = scenario.locations.map((location) =>
      PlayerAction.roleplay('*I walk to ${location.name}.*')).where((action) =>
      NarrativeTravel.candidate(scenario, current.state, action,
        narrativeSimulationRulesVersion) != null).firstOrNull;
    expect(possible, isNotNull, reason: 'Every current story has an opening travel link');
    final movement = possible!;
    final destination = NarrativeTravel.candidate(scenario, current.state, movement,
      narrativeSimulationRulesVersion)!.destination;
    await send(movement, 'The way is temporarily blocked.\n[[SCENE_MOVE:STAY]]');
    expect(current.state.actorLocations['player'], entry);
    await send(movement, 'You reach ${destination.name}.\n[[SCENE_MOVE:ARRIVED]]');
    expect(current.state.actorLocations['player'], destination.id);

    // Close the actual SQLite database. Open a fresh reader without a model
    // profile or network request and verify the current chat and paging.
    final finalState = canonicalJson(current.state.toJson());
    final finalHistory = (await repo.history(current.id)).map((turn) => turn.toJson()).toList();
    final finalId = current.id;
    await repo.close();
    reopened = await SqliteTimelineRepository.open(factory: databaseFactoryFfi, path: path);
    final offlineGateway = _ScriptedGateway();
    final offlineEngine = TurnOrchestrator(timelines: reopened, journal: reopened,
      gateway: offlineGateway);
    reader = ReaderController(timelines: reopened, journal: reopened,
      engine: offlineEngine, timelineId: finalId,
      options: () => const ReaderRequestOptions(profile: null),
      newId: (prefix) => '$prefix-offline', errorMessage: (error) => error.toString());
    expect(await reader.load(), isTrue, reason: reader.problem);
    expect(reader.timelineId, finalId);
    expect(canonicalJson(reader.head!.state.toJson()), finalState);
    expect(reader.storyNote, note);
    expect(reader.acceptedNarration, 'You reach ${destination.name}.');
    while (reader.hasEarlierChat) {
      expect(await reader.loadEarlierChat(), isTrue, reason: reader.historyProblem);
    }
    expect(canonicalJson(reader.chatHistory.map((turn) => turn.toJson()).toList()),
      canonicalJson(finalHistory));
    expect((await reopened.listChats()).single.lastReplyPreview, reader.acceptedNarration);
    expect(canonicalJson((await reopened.scenarioFor(finalId)).toJson()), canonical);
    expect(offlineGateway.calls, isEmpty);
  } finally {
    reader?.dispose();
    if (reopened != null) {
      await reopened.close();
    } else {
      await repo.close();
    }
    await directory.delete(recursive: true);
  }
}


Future<void> _exerciseAdaptive(ScenarioDefinition scenario) async {
  final directory = await Directory.systemTemp.createTemp('storyyou-adaptive-');
  final repo = await SqliteTimelineRepository.open(factory: databaseFactoryFfi,
    path: p.join(directory.path, SqliteTimelineRepository.databaseName));
  try {
    final gateway = _ScriptedGateway();
    final engine = TurnOrchestrator(timelines: repo, journal: repo, gateway: gateway);
    const id = 'adaptive-catalog';
    final original = canonicalJson(scenario.toJson());
    var head = await repo.create(timelineId: id, scenario: scenario,
      mode: ExperienceMode.story, playerName: 'Test protagonist', randomSeed: 17,
      adultOptIn: scenario.rating == AudienceRating.mature);
    const summary = 'The protagonist remains in the opening scene. An offer is unresolved.';
    for (var revision = 1; revision <= 8; revision++) {
      final action = revision == 1 ? PlayerAction.opening() :
          PlayerAction.roleplay(revision == 2 ? 'I need to understand the offer.' : '*I listen.*');
      final calls = gateway.calls.length;
      gateway.next = 'The scene develops naturally. Exchange $revision.';
      if (revision % storySummaryInterval == 0) gateway.nextSummary = summary;
      final result = await engine.submit(TurnIntent(
        requestId: 'adaptive-$revision', sourceId: id, expectedHead: head.revision,
        action: action, profile: _profile, simulationRulesVersion: adaptiveSimulationRulesVersion));
      final request = gateway.calls[calls];
      final data = decodeObject(request.messages.last.text);
      expect(request.estimatedInputTokens, lessThanOrEqualTo(request.inputTokenBudget));
      expect(data['narrativeDirection'], isNotNull);
      expect(data['action'], action.toJson());
      if (revision > 6) expect(data['storySoFar'], summary);
      expect(result.state.actorLocations['player'], ExperiencePolicy.fromScenario(scenario).entryLocationId);
      head = await repo.head(id);
    }
    expect(latestStorySummary(head.state)?.text, summary);
    expect(gateway.calls.where((request) => request.task == AiTask.summary), hasLength(1));
    expect(await repo.history(id), hasLength(8));
    expect(canonicalJson((await repo.loadAt(id, 8)).toJson()), canonicalJson(head.state.toJson()));
    expect(canonicalJson((await repo.scenarioFor(id)).toJson()), original);
  } finally {
    await repo.close();
    await directory.delete(recursive: true);
  }
}
