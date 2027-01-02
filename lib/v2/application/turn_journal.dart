import '../domain/json_value.dart';
import '../domain/player_action.dart';
import '../domain/simulation_models.dart';
import '../domain/story_guidance.dart';
import '../domain/world_state.dart';
import 'ai_gateway.dart';
import 'timeline_repository.dart';

enum TurnStatus { pending, committed, failed, cancelled, interrupted }

/// An intent is a stable, durable operation. Rewrites target a new timeline
/// and read the source at the exact revision preceding the replaced turn.
final class TurnIntent {
  TurnIntent({
    required String requestId,
    required String sourceId,
    required int expectedHead,
    required this.action,
    required this.profile,
    String? branchId,
    this.branchRevision,
    this.extractObservations = false,
    this.inputTokenBudget = 8000,
    this.maxOutputTokens = 1024,
    this.temperature = 0.8,
    int simulationRulesVersion = legacySimulationRulesVersion,
    String? storyNote,
    String? rewriteDirection,
  }) : storyNote = normalizeStoryGuidance(storyNote),
       rewriteDirection = normalizeStoryGuidance(rewriteDirection),
       simulationRulesVersion = requireSimulationRulesVersion(simulationRulesVersion),
       requestId = requireText(requestId, 'request ID'),
       sourceId = requireText(sourceId, 'source timeline ID'),
       expectedHead = requireInt(expectedHead, 'expected head'),
       branchId = branchId == null ? null : requireText(branchId, 'branch ID') {
    final forkRevision = branchRevision;
    if (requestId.length > 128 || sourceId.length > 128 ||
        (this.branchId?.length ?? 0) > 128 ||
        (this.branchId == null) != (forkRevision == null) ||
        this.branchId == sourceId ||
        (this.rewriteDirection != null && (this.branchId == null || action.arcChoice != null)) ||
        (forkRevision != null && (forkRevision < 0 || forkRevision >= expectedHead)) ||
        inputTokenBudget < 1 || inputTokenBudget > 1000000 ||
        maxOutputTokens < 1 || maxOutputTokens > 32768 ||
        !temperature.isFinite || temperature < 0 || temperature > 2) {
      throw const FormatException('Invalid turn intent');
    }
  }

  static const schemaVersion = 1;
  final String requestId;
  final String sourceId;
  final int expectedHead;
  final PlayerAction action;
  final AiProfile profile;
  final String? branchId;
  final int? branchRevision;
  final bool extractObservations;
  final int inputTokenBudget;
  final int maxOutputTokens;
  final double temperature;
  final int simulationRulesVersion;
  final String? storyNote;
  final String? rewriteDirection;
  String get targetId => branchId ?? sourceId;
  int get baseRevision => branchRevision ?? expectedHead;

  Map<String, Object?> toJson() => {
    'schema': schemaVersion, 'requestId': requestId, 'sourceId': sourceId,
    'expectedHead': expectedHead, 'action': action.toJson(),
    'profile': profile.toJson(), 'branchId': branchId, 'branchRevision': branchRevision,
    'extractObservations': extractObservations, 'inputTokenBudget': inputTokenBudget,
    'maxOutputTokens': maxOutputTokens, 'temperature': temperature,
    if (storyNote != null) 'storyNote': storyNote,
    if (rewriteDirection != null) 'rewriteDirection': rewriteDirection,
    if (simulationRulesVersion != legacySimulationRulesVersion)
      'simulationRulesVersion': simulationRulesVersion,
  };

  factory TurnIntent.fromJson(Object? value) {
    final json = jsonObject(value);
    if (json['schema'] != schemaVersion) throw const FormatException('Invalid intent schema');
    return TurnIntent(
      requestId: requireText(json['requestId'], 'request ID'),
      sourceId: requireText(json['sourceId'], 'source ID'),
      expectedHead: requireInt(json['expectedHead'], 'expected head'),
      action: PlayerAction.fromJson(json['action']),
      profile: AiProfile.fromJson(json['profile']),
      branchId: json['branchId'] as String?,
      branchRevision: json['branchRevision'] as int?,
      extractObservations: json['extractObservations'] as bool,
      inputTokenBudget: requireInt(json['inputTokenBudget'], 'input budget', min: 1),
      maxOutputTokens: requireInt(json['maxOutputTokens'], 'output budget', min: 1),
      temperature: (json['temperature'] as num).toDouble(),
      storyNote: json['storyNote'] as String?,
      rewriteDirection: json['rewriteDirection'] as String?,
      simulationRulesVersion: requireSimulationRulesVersion(
        json['simulationRulesVersion'] ?? legacySimulationRulesVersion),
    );
  }
}

final class JournalEntry {
  const JournalEntry({
    required this.intent, required this.status, required this.attempt,
    this.failureCode, this.committedRevision,
  });
  final TurnIntent intent;
  final TurnStatus status;
  final int attempt;
  final String? failureCode;
  final int? committedRevision;
}

final class TurnOutcome {
  const TurnOutcome({
    required this.turn, required this.state, required this.alreadyCommitted,
    this.narrationUsage, this.extractionUsage,
  });
  final TurnCommit turn;
  final WorldState state;
  final bool alreadyCommitted;
  final AiUsage? narrationUsage;
  final AiUsage? extractionUsage;
  int get revision => turn.expectedRevision + 1;
  String get timelineId => turn.timelineId;
}

final class TurnBusy implements Exception {
  const TurnBusy();
  @override
  String toString() => 'A turn is already in progress';
}

final class TurnNotRetryable implements Exception {
  const TurnNotRetryable(this.status);
  final TurnStatus status;
  @override
  String toString() => 'Request is ${status.name}; explicit retry required';
}

/// Persistent request ownership. Implementations MUST share the same
/// transaction as the turn ledger when finalizing a request.
abstract interface class TurnJournal {
  Future<JournalEntry> stage(TurnIntent intent, {bool retry = false});
  Future<JournalEntry?> lookup(String requestId);
  Future<List<JournalEntry>> pending();

  /// Newest durable intents for one source, including interrupted/failed work.
  /// Reading them never stages a retry or changes request ownership.
  Future<List<JournalEntry>> recentRequests(String sourceId, {int limit = 20});
  Future<JournalEntry> finishFailure(String requestId, int attempt,
    TurnStatus status, String failureCode);
  Future<TurnOutcome> finalize(JournalEntry entry, TurnCommit turn,
    {required void Function() checkCancellation});
  Future<TurnOutcome> committedOutcome(JournalEntry entry);

  /// Invoke only at exclusive process startup, before creating an orchestrator.
  /// Old pending work is marked interrupted, never auto-resubmitted.
  Future<int> recoverInterrupted();
}
