import 'dart:async';

import '../domain/narrative_director.dart';
import '../domain/narrative_models.dart';
import '../domain/narrative_travel.dart';
import '../domain/player_action.dart';
import '../domain/rpg_engine.dart';
import '../domain/simulation_models.dart';
import '../domain/world_event.dart';
import '../domain/world_simulation.dart';
import 'ai_gateway.dart';
import 'character_engine.dart';
import 'local_turn_planner.dart';
import 'memory_engine.dart';
import 'narration_validator.dart';
import 'relationship_engine.dart';
import 'story_continuity.dart';
import 'timeline_repository.dart';
import 'transcript_recall.dart';
import 'turn_context.dart';
import 'turn_journal.dart';

/// Owns the entire turn lifecycle. The journal and timeline ports must share
/// one database/transaction boundary. All network I/O occurs outside SQLite.
final class TurnOrchestrator {
  TurnOrchestrator({
    required this.timelines,
    required this.journal,
    required this.gateway,
    this.context = const TurnContextBuilder(),
    this.memory = const MemoryEngine(),
    this.characters = const CharacterEngine(),
    this.relationships = const RelationshipEngine(),
    this.director = const NarrativeDirector(),
    this.simulation = const WorldSimulation(),
    this.rpg = const RpgEngine(),
  });

  final TimelineRepository timelines;
  final TurnJournal journal;
  final AiGateway gateway;
  final TurnContextBuilder context;
  final MemoryEngine memory;
  final CharacterEngine characters;
  final RelationshipEngine relationships;
  final NarrativeDirector director;
  final WorldSimulation simulation;
  final RpgEngine rpg;
  final Map<String, AiCancellation> _active = {};
  final Map<String, Completer<void>> _settled = {};
  bool _closing = false;

  bool cancel(String requestId) {
    final token = _active[requestId];
    if (token == null) return false;
    token.cancel();
    return true;
  }

  void cancelAll() {
    for (final token in _active.values.toList()) {
      token.cancel();
    }
  }

  /// Stop accepting work, cancel all drafts and wait for journal settlement
  /// before the owner closes the database. Requires a cooperative gateway.
  Future<void> shutdown() async {
    _closing = true;
    final outstanding = _settled.values.map((done) => done.future).toList();
    cancelAll();
    await Future.wait(outstanding);
  }

  /// No automatic resubmission after crash. UI may inspect/retry the exact
  /// durable intent with retry:true, or explicitly start a new request.
  Future<TurnOutcome> submit(TurnIntent intent, {
    bool retry = false,
    void Function(String delta)? onDraft,
  }) async {
    if (_closing) throw StateError('Orchestrator is shutting down');
    if (_active.containsKey(intent.requestId)) throw const TurnBusy();
    final token = AiCancellation();
    _active[intent.requestId] = token;
    final settled = Completer<void>();
    _settled[intent.requestId] = settled;
    JournalEntry? staged;
    try {
      final entry = await journal.stage(intent, retry: retry);
      if (entry.status == TurnStatus.committed) {
        return await journal.committedOutcome(entry);
      }
      staged = entry;
      token.check();
      final scenario = await timelines.scenarioFor(intent.sourceId);
      final head = await timelines.head(intent.sourceId);
      if (head.revision != intent.expectedHead) {
        throw RevisionConflict(intent.expectedHead, head.revision);
      }
      // Stage holds source ownership. Normal turns use the canonical
      // materialized head; historical rewrites still verify full replay.
      final before = intent.branchId == null
          ? head.state : await timelines.loadAt(intent.sourceId, intent.baseRevision);
      final history = await timelines.history(intent.sourceId,
        throughRevision: intent.baseRevision, limit: 8);
      final recallIndex = timelines;
      final recallThrough = history.isEmpty ? intent.baseRevision : history.first.expectedRevision;
      final recall = usesNarrativeFirst(intent.action, intent.simulationRulesVersion) &&
              recallIndex is TranscriptRecallIndex && recallThrough > 0
          ? await (recallIndex as TranscriptRecallIndex).recallTranscript(
              intent.sourceId, throughRevision: recallThrough,
              terms: transcriptRecallTerms(intent.action.text))
          : const <TranscriptRecallHit>[];
      token.check();
      final planner = LocalTurnPlanner(characters: characters,
        relationships: relationships, simulation: simulation, director: director, rpg: rpg);
      LocalTurnPlan plan({bool arrived = false}) => planner.plan(
        scenario: scenario, before: before, action: intent.action,
        revision: intent.baseRevision + 1, requestId: intent.requestId,
        simulationRulesVersion: intent.simulationRulesVersion, narrativeArrival: arrived);
      final local = plan();
      final travel = NarrativeTravel.candidate(scenario, local.state, intent.action,
        intent.simulationRulesVersion);
      var acceptedPlan = local;
      final choice = intent.action.arcChoice;
      var narration = choice == null
          ? await _generate(context.narration(intent: intent, scenario: scenario,
              before: before, planned: local.state, history: history,
               transcriptRecall: recall), token,
                onDraft: travel == null ? onDraft : null)
          : AiCompleted(text: choice == ArcChoice.defer
              ? 'Storyline set aside. World consequences may still unfold.'
              : 'Storyline available again when appropriate.',
              usage: const AiUsage(), attempts: 0, estimatedInputTokens: 0);
      if (travel != null) {
        // Buffer travel replies so internal outcome metadata never reaches UI.
        final outcome = NarrativeTravel.decode(narration.text);
        token.check();
        if (outcome.arrived) acceptedPlan = plan(arrived: true);
        narration = AiCompleted(text: outcome.narration, usage: narration.usage,
          attempts: narration.attempts, estimatedInputTokens: narration.estimatedInputTokens);
        onDraft?.call(narration.text);
      } else if (narration.text.contains('[[SCENE_MOVE:')) {
        throw const FormatException('Unexpected travel outcome');
      }
      final events = acceptedPlan.events.toList();
      final planned = acceptedPlan.state;
      if (choice == null && (intent.simulationRulesVersion == adaptiveSimulationRulesVersion ||
          usesNarrativeFirst(intent.action, intent.simulationRulesVersion) ||
          intent.rewriteDirection != null)) {
        const NarrationValidator().validate(scenario: scenario, before: before,
          after: planned, action: intent.action, narration: narration.text, history: history);
      }
      AiCompleted? extraction;
      final observationEvents = <WorldEvent>[];
      if (intent.extractObservations && choice == null) {
        // Optional second call only. No implicit escalation or retry.
        final analysisRequest = context.extraction(intent, narration.text,
          socialActors: relationships.observableActors(scenario, planned),
          plannedSocialDirections: [
            for (final edge in planned.relationships.values)
              if (edge.from != 'player' && edge.to != 'player' &&
                  edge.social?.lastRevision == intent.baseRevision + 1 &&
                  planned.actorLocations['player'] != null &&
                  planned.actorLocations[edge.from] == planned.actorLocations['player'] &&
                  planned.actorLocations[edge.to] == planned.actorLocations['player'])
                {'from': edge.from, 'to': edge.to},
          ]);
        final result = await _generate(analysisRequest, token);
        extraction = result;
        observationEvents.addAll(context.validateObservations(result.text, narration.text, intent.requestId));
        events.addAll(observationEvents);
        events.addAll(relationships.validateProposals(
          scenario: scenario, state: planned, intent: intent, narration: narration.text,
          raw: context.socialProposals(result.text)));
      }
      // Capture only completed, validated draft evidence. The periodic
      // narrative summary is a separate, best-effort continuity record.
      if (choice == null) {
        final memoryEvents = memory.capture(intent: intent, scenario: scenario,
          before: before, after: planned, narration: narration.text, observations: observationEvents);
        events.addAll(memoryEvents);
        if (intent.simulationRulesVersion == adaptiveSimulationRulesVersion &&
            (intent.baseRevision + 1) % storySummaryInterval == 0) {
          // The legacy engine summarized periodically. Never make a valid
          // reply fail solely because a maintenance call ran out of free
          // quota, was unavailable, or returned malformed summary text.
          try {
            final previous = latestStorySummary(before);
            final summaryHistory = await timelines.history(intent.sourceId,
              throughRevision: intent.baseRevision, limit: 18);
            token.check();
            final sourceState = reduceWorld(before, events);
            final draft = buildStorySummaryRequest(intent: intent, scenario: scenario,
              previous: previous, history: summaryHistory, narration: narration.text,
              evidenceState: sourceState);
            final response = await _generate(draft.request, token);
            token.check();
            events.add(draft.accept(response.text));
          } on AiFailure catch (failure) {
            if (failure.kind == AiFailureKind.cancelled) rethrow;
            token.check();
          } on FormatException {
            token.check();
          }
        }
      }
      reduceWorld(before, events);
      token.check();
      final turn = TurnCommit(
        timelineId: intent.targetId, requestId: intent.requestId,
        expectedRevision: intent.baseRevision, action: intent.action.text,
        playerAction: intent.action, narration: narration.text, events: events,
        simulationRulesVersion: intent.simulationRulesVersion,
      );
      final committed = await journal.finalize(entry, turn, checkCancellation: token.check);
      // A committed transaction wins over a cancellation arriving afterward.
      return TurnOutcome(turn: committed.turn, state: committed.state,
        alreadyCommitted: committed.alreadyCommitted,
        narrationUsage: narration.usage, extractionUsage: extraction?.usage);
    } catch (error) {
      final entry = staged;
      if (entry != null) {
        final cancelled = token.isCancelled ||
            error is AiFailure && error.kind == AiFailureKind.cancelled;
        final code = cancelled ? 'cancelled' : _code(error);
        // If SQLite reports an ambiguous failure, consult the durable journal.
        // If failure recording itself fails, leave the request recoverable
        // rather than pretending it was safely closed.
        final terminal = await journal.finishFailure(intent.requestId, entry.attempt,
          cancelled ? TurnStatus.cancelled : TurnStatus.failed, code);
        if (terminal.status == TurnStatus.committed) {
          return await journal.committedOutcome(terminal);
        }
        if (cancelled) throw const AiFailure(AiFailureKind.cancelled);
      }
      rethrow;
    } finally {
      token.cancel();
      _active.remove(intent.requestId);
      _settled.remove(intent.requestId);
      settled.complete();
    }
  }

  String _code(Object error) {
    if (error is AiFailure) return 'ai.${error.kind.name}';
    if (error is NarrationRejected) return 'narration.${error.reason.name}';
    if (error is RevisionConflict) return 'revisionConflict';
    if (error is RequestConflict) return 'requestConflict';
    if (error is FormatException || error is ArgumentError || error is TypeError) {
      return 'validation';
    }
    if (error is TurnBusy) return 'ownershipConflict';
    return 'turnFailure';
  }

  Future<AiCompleted> _generate(AiRequest request, AiCancellation token,
      {void Function(String delta)? onDraft}) async {
    token.check();
    if (request.estimatedInputTokens > request.inputTokenBudget) {
      throw const AiFailure(AiFailureKind.budget);
    }
    final buffer = StringBuffer();
    AiCompleted? completed;
    await for (final event in gateway.generate(request, token)) {
      token.check();
      if (completed != null) throw const AiFailure(AiFailureKind.protocol);
      switch (event) {
        case AiDelta(:final text):
          buffer.write(text);
          if (buffer.length > 1024 * 1024) throw const AiFailure(AiFailureKind.protocol);
          onDraft?.call(text);
        case AiCompleted():
          completed = event;
      }
    }
    token.check();
    final result = completed;
    if (result == null || result.text.trim().isEmpty ||
        result.text.length > 1024 * 1024 ||
        (buffer.isNotEmpty && buffer.toString() != result.text)) {
      throw const AiFailure(AiFailureKind.protocol);
    }
    return result;
  }

  /// Prepare a non-destructive rewrite of any committed M3 turn. Existing
  /// action metadata is reused exactly; no guessed interpretation of old data.
  Future<TurnIntent> regeneration({
    required String requestId,
    required String sourceId,
    required int expectedHead,
    required int replaceRevision,
    required String branchId,
    required AiProfile profile,
    PlayerAction? editedAction,
    String? rewriteDirection,
    String? storyNote,
    bool useAdaptiveNarration = false,
    bool extractObservations = false,
    int inputTokenBudget = 8000,
    int maxOutputTokens = 1024,
    double temperature = 0.8,
  }) async {
    if (replaceRevision < 1 || replaceRevision > expectedHead) {
      throw const FormatException('Invalid revision to replace');
    }
    final history = await timelines.history(sourceId, throughRevision: replaceRevision, limit: 1);
    final previous = history.last;
    final action = editedAction ?? previous.playerAction;
    if (action == null) throw const FormatException('Turn has no structured player action');
    return TurnIntent(requestId: requestId, sourceId: sourceId,
      expectedHead: expectedHead, branchId: branchId,
      branchRevision: replaceRevision - 1, action: action, profile: profile,
      extractObservations: extractObservations, inputTokenBudget: inputTokenBudget,
      maxOutputTokens: maxOutputTokens, temperature: temperature,
      storyNote: storyNote, rewriteDirection: rewriteDirection,
      simulationRulesVersion: useAdaptiveNarration ? adaptiveSimulationRulesVersion
          : editedAction?.isRoleplay == true
              ? narrativeSimulationRulesVersion : previous.simulationRulesVersion);
  }
}
