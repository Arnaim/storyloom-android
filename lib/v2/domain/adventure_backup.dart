import 'adventure_backup_validation.dart';
import 'json_value.dart';
import 'player_action.dart';
import 'scenario_package.dart';
import 'simulation_models.dart';
import 'story_guidance.dart';
import 'world_event.dart';
import 'world_state.dart';

export 'adventure_backup_codec.dart';

/// A bounded, immutable historical ledger. This format has no provider,
/// credential, request-intent, provider preference or draft fields. An optional
/// chat-scoped narrator note is included. Hidden story
/// material is deliberately preserved, so the file should be treated as
/// private player data.
final class AdventureBackup {
  factory AdventureBackup({
    required ScenarioPackage scenario,
    required String adventureId,
    required String selectedTimelineId,
    required Iterable<AdventureBackupTimeline> timelines,
    String? storyNote,
  }) {
    final copy = backupBoundedList(
      timelines,
      AdventureBackupLimits.maxTimelines,
    )..sort((left, right) => left.id.compareTo(right.id));
    final result = AdventureBackup._(
      scenario,
      backupId(adventureId),
      backupId(selectedTimelineId),
      List.unmodifiable(copy),
      normalizeStoryGuidance(storyNote),
    );
    const AdventureBackupValidator().validate(result);
    return result;
  }

  const AdventureBackup._(
    this.scenario,
    this.adventureId,
    this.selectedTimelineId,
    this.timelines,
    this.storyNote,
  );

  static const format = 'storyloom.adventure';
  static const formatVersion = 1;
  final ScenarioPackage scenario;
  final String adventureId;
  final String selectedTimelineId;
  final List<AdventureBackupTimeline> timelines;
  final String? storyNote;

  int get turnCount => timelines.fold(0, (sum, branch) => sum + branch.turns.length);

  Map<String, Object?> toJson() => {
    'format': format,
    'version': formatVersion,
    'scenario': scenario.toJson(),
    'adventureId': adventureId,
    'selectedTimelineId': selectedTimelineId,
    if (storyNote != null) 'storyNote': storyNote,
    'timelines': timelines.map((branch) => branch.toJson()).toList(),
  };

  factory AdventureBackup.fromJson(Object? raw) {
    checkBoundedJson(
      raw,
      maxBytes: AdventureBackupLimits.maxBytes,
      maxDepth: AdventureBackupLimits.maxDepth,
      maxNodes: AdventureBackupLimits.maxNodes,
    );
    final data = backupObject(raw, {
      'format', 'version', 'scenario', 'adventureId',
      'selectedTimelineId', 'timelines',
    }, optional: const {'storyNote'});
    if (data['format'] != format || data['version'] is! int ||
        data['version'] != formatVersion) {
      throw const FormatException('Unsupported adventure backup format or version.');
    }
    final branches = requireList(data['timelines'], 'backup timelines');
    if (branches.isEmpty || branches.length > AdventureBackupLimits.maxTimelines) {
      throw const FormatException('Invalid adventure timeline count.');
    }
    // Bound provenance walks before WorldState constructors inspect them.
    final rawBudget = BackupReplayBudget();
    var turns = 0;
    var events = 0;
    for (final branch in branches) {
      final object = backupObject(branch, AdventureBackupTimeline.jsonFields);
      rawBudget.checkRawWorld(object['base']);
      rawBudget.checkRawWorld(object['head']);
      final local = requireList(object['turns'], 'backup turns');
      turns += local.length;
      if (turns > AdventureBackupLimits.maxTurns) {
        throw const FormatException('Adventure backup has too many turns.');
      }
      for (final turn in local) {
        final object = backupObject(turn, AdventureBackupTurn.requiredFields,
          optional: AdventureBackupTurn.optionalFields);
        final count = requireList(object['events'], 'backup events').length;
        events += count;
        if (count > AdventureBackupLimits.maxEventsPerTurn ||
            events > AdventureBackupLimits.maxEvents) {
          throw const FormatException('Adventure backup has too many events.');
        }
      }
    }
    final result = AdventureBackup(
      scenario: ScenarioPackage.fromJson(data['scenario']),
      adventureId: backupId(data['adventureId']),
      selectedTimelineId: backupId(data['selectedTimelineId']),
      timelines: branches.map(AdventureBackupTimeline.fromJson),
      storyNote: data['storyNote'] == null ? null : requireText(data['storyNote'], 'story note'),
    );
    if (canonicalJson(result.toJson()) != canonicalJson(raw)) {
      throw const FormatException('Adventure backup contains unsupported or noncanonical fields.');
    }
    return result;
  }
}

final class AdventureBackupTimeline {
  AdventureBackupTimeline({
    required String id,
    required String? parentId,
    required int forkRevision,
    required int headRevision,
    required this.base,
    required this.head,
    required Iterable<AdventureBackupTurn> turns,
  }) : id = backupId(id),
       parentId = parentId == null ? null : backupId(parentId),
       forkRevision = backupRevision(forkRevision),
       headRevision = backupRevision(headRevision),
       turns = List.unmodifiable(backupBoundedList(turns, AdventureBackupLimits.maxTurns)) {
    if (this.parentId == this.id || headRevision < forkRevision ||
        this.turns.length != headRevision - forkRevision) {
      throw const FormatException('Invalid adventure branch revisions.');
    }
  }

  static const jsonFields = {
    'id', 'parentId', 'forkRevision', 'headRevision', 'base', 'head', 'turns',
  };
  final String id;
  final String? parentId;
  final int forkRevision, headRevision;
  final WorldState base, head;
  final List<AdventureBackupTurn> turns;

  Map<String, Object?> toJson() => {
    'id': id,
    'parentId': parentId,
    'forkRevision': forkRevision,
    'headRevision': headRevision,
    'base': base.toJson(),
    'head': head.toJson(),
    'turns': turns.map((turn) => turn.toJson()).toList(),
  };

  factory AdventureBackupTimeline.fromJson(Object? raw) {
    final data = backupObject(raw, jsonFields);
    return AdventureBackupTimeline(
      id: backupId(data['id']),
      parentId: data['parentId'] == null ? null : backupId(data['parentId']),
      forkRevision: backupRevision(data['forkRevision']),
      headRevision: backupRevision(data['headRevision']),
      base: WorldState.fromJson(data['base']),
      head: WorldState.fromJson(data['head']),
      turns: requireList(data['turns'], 'backup turns').map(AdventureBackupTurn.fromJson),
    );
  }
}

/// Pure-domain representation of the version-one accepted TurnCommit wire
/// envelope. No pending operation or provider configuration can enter it.
final class AdventureBackupTurn {
  AdventureBackupTurn({
    required String timelineId,
    required String requestId,
    required int expectedRevision,
    required String action,
    required String narration,
    required Iterable<WorldEvent> events,
    this.playerAction,
    int simulationRulesVersion = legacySimulationRulesVersion,
  }) : simulationRulesVersion = requireSimulationRulesVersion(simulationRulesVersion),
       timelineId = backupId(timelineId),
       requestId = backupId(requestId),
       expectedRevision = backupRevision(expectedRevision),
       action = requireText(action, 'backup action'),
       narration = requireText(narration, 'backup narration'),
       events = List.unmodifiable(backupBoundedList(events, AdventureBackupLimits.maxEventsPerTurn)) {
    if (action.length > 64 * 1024 || narration.length > 256 * 1024 ||
        (simulationRulesVersion != legacySimulationRulesVersion && playerAction == null) ||
        (playerAction != null && playerAction!.text != action)) {
      throw const FormatException('Invalid adventure turn text.');
    }
  }

  static const requiredFields = {
    'schema', 'timelineId', 'requestId', 'expectedRevision',
    'action', 'narration', 'events',
  };
  static const optionalFields = {'playerAction', 'simulationRulesVersion'};
  final String timelineId, requestId, action, narration;
  final int expectedRevision;
  final List<WorldEvent> events;
  final PlayerAction? playerAction;
  final int simulationRulesVersion;

  Map<String, Object?> toJson() => {
    'schema': 1,
    'timelineId': timelineId,
    'requestId': requestId,
    'expectedRevision': expectedRevision,
    'action': action,
    'narration': narration,
    'events': events.map((event) => event.toJson()).toList(),
    if (playerAction != null) 'playerAction': playerAction!.toJson(),
    if (simulationRulesVersion != legacySimulationRulesVersion)
      'simulationRulesVersion': simulationRulesVersion,
  };

  factory AdventureBackupTurn.fromJson(Object? raw) {
    final data = backupObject(raw, requiredFields, optional: optionalFields);
    if (data['schema'] is! int || data['schema'] != 1) {
      throw const FormatException('Unsupported historical turn schema.');
    }
    return AdventureBackupTurn(
      timelineId: backupId(data['timelineId']),
      requestId: backupId(data['requestId']),
      expectedRevision: backupRevision(data['expectedRevision']),
      action: requireText(data['action'], 'backup action'),
      narration: requireText(data['narration'], 'backup narration'),
      events: requireList(data['events'], 'backup events').map(WorldEvent.fromJson),
      playerAction: data['playerAction'] == null ? null : PlayerAction.fromJson(data['playerAction']),
      simulationRulesVersion: requireSimulationRulesVersion(
        data['simulationRulesVersion'] ?? legacySimulationRulesVersion),
    );
  }
}

/// Limits are part of the portable v1 contract. Reaching one is a clear error;
/// exports/imports never silently drop branches, records or accepted turns.
abstract final class AdventureBackupLimits {
  static const maxBytes = 32 * 1024 * 1024;
  static const maxDepth = 40;
  static const maxNodes = 1000000;
  static const maxTimelines = 256;
  static const maxTurns = 10000;
  static const maxEvents = 100000;
  static const maxEventsPerTurn = 4096;
  static const maxWorldRecords = 20000;
  static const maxKnowledgeDepth = 256;
  static const maxSummarySources = 1024;
  static const maxReplayWork = 25000000;
}

String backupId(Object? raw) {
  final value = requireText(raw, 'backup identity');
  if (value.length > 128) {
    throw const FormatException('Adventure backup identity exceeds its limit.');
  }
  return value;
}

int backupRevision(Object? raw) {
  final value = requireInt(raw, 'backup revision');
  if (value > AdventureBackupLimits.maxTurns) {
    throw const FormatException('Adventure backup revision exceeds its limit.');
  }
  return value;
}

List<T> backupBoundedList<T>(Iterable<T> values, int limit) {
  final result = <T>[];
  for (final value in values) {
    if (result.length == limit) {
      throw const FormatException('Adventure backup collection exceeds its limit.');
    }
    result.add(value);
  }
  return result;
}

Map<String, Object?> backupObject(Object? raw, Set<String> required,
    {Set<String> optional = const {}}) {
  if (raw is! Map || required.any((key) => !raw.containsKey(key)) ||
      raw.keys.any((key) => key is! String || (!required.contains(key) && !optional.contains(key)))) {
    throw const FormatException('Unexpected or missing adventure backup fields.');
  }
  return raw.cast<String, Object?>();
}
