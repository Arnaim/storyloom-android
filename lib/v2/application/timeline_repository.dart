import '../domain/json_value.dart';
import '../domain/player_action.dart';
import '../domain/scenario_definition.dart';
import '../domain/simulation_models.dart';
import '../domain/world_event.dart';
import '../domain/world_state.dart';

final class TimelineHead {
  TimelineHead({
    required this.id,
    required this.adventureId,
    required this.parentId,
    required this.forkRevision,
    required this.revision,
    required this.state,
    this.lastReplyPreview,
  });

  final String id;
  final String adventureId;
  final String? parentId;
  final int forkRevision;
  final int revision;
  final WorldState state;
  /// Bounded accepted narration for the chat list; never persisted as state.
  final String? lastReplyPreview;
}

/// Cheap branch navigation metadata. Loading a list of references never needs
/// to decode another timeline's world, memories or private knowledge.
final class TimelineReference {
  const TimelineReference({
    required this.id,
    required this.adventureId,
    required this.parentId,
    required this.scenarioId,
    required this.scenarioRevision,
    required this.forkRevision,
    required this.revision,
  });

  factory TimelineReference.fromHead(TimelineHead head) => TimelineReference(
    id: head.id,
    adventureId: head.adventureId,
    parentId: head.parentId,
    scenarioId: head.state.scenarioId,
    scenarioRevision: head.state.scenarioRevision,
    forkRevision: head.forkRevision,
    revision: head.revision,
  );

  final String id, adventureId, scenarioId;
  final String? parentId;
  final int scenarioRevision, forkRevision, revision;
}

/// Caller-supplied stable request ID and expected revision make retries safe.
/// Only validated/accepted narration and events enter the repository.
final class TurnCommit {
  TurnCommit({
    required String timelineId,
    required String requestId,
    required int expectedRevision,
    required String action,
    required String narration,
    required Iterable<WorldEvent> events,
    this.playerAction,
    int simulationRulesVersion = legacySimulationRulesVersion,
  }) : simulationRulesVersion = requireSimulationRulesVersion(simulationRulesVersion),
       timelineId = requireText(timelineId, 'timeline ID'),
       requestId = requireText(requestId, 'request ID'),
       expectedRevision = requireInt(expectedRevision, 'expected revision'),
       action = requireText(action, 'action'),
       narration = requireText(narration, 'narration'),
       events = List.unmodifiable(events) {
    final typedAction = playerAction;
    if (simulationRulesVersion != legacySimulationRulesVersion && typedAction == null) {
      throw const FormatException('Versioned planning requires a typed action');
    }
    if (typedAction != null && typedAction.text != this.action) {
      throw const FormatException('Action metadata differs from action text');
    }
  }

  static const schemaVersion = 1;
  final String timelineId;
  final String requestId;
  final int expectedRevision;
  final String action;
  final String narration;
  final List<WorldEvent> events;
  final PlayerAction? playerAction;
  final int simulationRulesVersion;

  Map<String, Object?> toJson() => {
    'schema': schemaVersion, 'timelineId': timelineId, 'requestId': requestId,
    'expectedRevision': expectedRevision, 'action': action, 'narration': narration,
    'events': events.map((event) => event.toJson()).toList(),
    if (playerAction != null) 'playerAction': playerAction!.toJson(),
    if (simulationRulesVersion != legacySimulationRulesVersion)
      'simulationRulesVersion': simulationRulesVersion,
  };

  factory TurnCommit.fromJson(Object? value) {
    final json = jsonObject(value);
    if (json['schema'] != schemaVersion) {
      throw const FormatException('Unsupported turn schema');
    }
    return TurnCommit(
      timelineId: requireText(json['timelineId'], 'timeline ID'),
      requestId: requireText(json['requestId'], 'request ID'),
      expectedRevision: requireInt(json['expectedRevision'], 'expected revision'),
      action: requireText(json['action'], 'action'),
      narration: requireText(json['narration'], 'narration'),
      events: requireList(json['events'], 'events').map(WorldEvent.fromJson),
      playerAction: json['playerAction'] == null ? null : PlayerAction.fromJson(json['playerAction']),
      simulationRulesVersion: requireSimulationRulesVersion(
        json['simulationRulesVersion'] ?? legacySimulationRulesVersion),
    );
  }
}

final class CommitReceipt {
  const CommitReceipt({
    required this.revision,
    required this.state,
    required this.alreadyCommitted,
  });

  final int revision;
  final WorldState state;
  final bool alreadyCommitted;
}

final class RevisionConflict implements Exception {
  const RevisionConflict(this.expected, this.actual);
  final int expected;
  final int actual;

  @override
  String toString() => 'Revision conflict: expected $expected, actual $actual';
}

final class RequestConflict implements Exception {
  const RequestConflict(this.requestId);
  final String requestId;

  @override
  String toString() => 'Request ID reused with different content: $requestId';
}

/// Presentation index: one active path per independent conversation.
/// Editable narrator preferences are scoped to one independent conversation.
/// They are not ledger turns or NPC knowledge.
abstract interface class ChatNotesStore {
  Future<String?> readStoryNote(String timelineId);
  Future<void> saveStoryNote(String timelineId, String? note);
}

abstract interface class ChatTimelineIndex {
  Future<List<TimelineHead>> listChats();
}

abstract interface class TimelineRepository {
  Future<TimelineHead> create({
    required String timelineId,
    required ScenarioDefinition scenario,
    required ExperienceMode mode,
    required String playerName,
    required int randomSeed,
    bool adultOptIn = false,
  });

  Future<TimelineHead> head(String timelineId);

  Future<ScenarioDefinition> scenarioFor(String timelineId);

  Future<List<TimelineHead>> list();

  /// Primary timeline and branches for one adventure, ordered by timeline ID.
  /// Returns metadata only; callers load state only for the selected timeline.
  Future<List<TimelineReference>> related(String adventureId);

  Future<TimelineHead> fork({
    required String parentId,
    required int revision,
    required String newTimelineId,
  });

  /// Reconstruct historical state using only stored events and snapshots.
  Future<WorldState> loadAt(String timelineId, int revision);

  /// Inherited prefix followed by branch-local commits, ordered by revision.
  /// With limit, returns only the newest requested turns, still ascending.
  /// Page backward using the first returned turn's expectedRevision as the
  /// next throughRevision. This does not replay or decode world snapshots.
  Future<List<TurnCommit>> history(String timelineId, {int? throughRevision, int? limit});

  Future<CommitReceipt> commit(TurnCommit turn);

  Future<void> close();
}
