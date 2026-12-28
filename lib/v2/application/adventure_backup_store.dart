import '../domain/adventure_backup.dart';

/// A fresh, independent restore. Only timeline identities change; historical
/// requests, scenario identities, evidence and world projections stay exact.
final class AdventureRestoreReceipt {
  AdventureRestoreReceipt({
    required this.adventureId,
    required this.selectedTimelineId,
    required Map<String, String> timelineIds,
    required this.turnCount,
  }) : timelineIds = Map.unmodifiable(timelineIds);

  final String adventureId;
  final String selectedTimelineId;
  final Map<String, String> timelineIds;
  final int turnCount;
  int get timelineCount => timelineIds.length;
}

enum AdventureBackupConflictKind { namespace, scenario, asset }

/// Fixed diagnostics never echo imported text, credentials or local paths.
final class AdventureBackupConflict implements Exception {
  const AdventureBackupConflict(this.kind);

  final AdventureBackupConflictKind kind;

  @override
  String toString() => switch (kind) {
    AdventureBackupConflictKind.namespace =>
      'The restore destination already exists or is reserved by an active turn.',
    AdventureBackupConflictKind.scenario =>
      'An existing scenario revision has different content. Nothing was restored.',
    AdventureBackupConflictKind.asset =>
      'Existing scenario artwork has different content. Nothing was restored.',
  };
}

abstract interface class AdventureBackupStore {
  /// The selected timeline identifies the adventure; every branch is included
  /// in one committed snapshot. Pending/failed requests are never exported.
  Future<AdventureBackup> exportAdventure(String timelineId);

  /// Validates and inserts the complete adventure in one transaction. This
  /// never overwrites existing adventures or re-executes a current planner.
  Future<AdventureRestoreReceipt> restore(
    AdventureBackup backup, {
    required String newAdventureId,
  });
}
