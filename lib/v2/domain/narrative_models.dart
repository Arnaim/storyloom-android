import 'json_value.dart';

enum ArcKind { mystery, conflict, discovery, personal, relationship, custom }
enum ArcStatus { dormant, active, resolved, failed }
enum ArcChoice { defer, resume }
enum NarrativePace { opening, quiet, dialogue, exploration, tension, aftermath }
enum ArcConditionKind { factEquals, minuteAtLeast, playerAt, goalCompleted, playerKnows }

String arcChoiceText(ArcChoice choice) => switch (choice) {
  ArcChoice.defer => 'Set this storyline aside for now.',
  ArcChoice.resume => 'Return to this storyline when appropriate.',
};

/// Conditions read canonical state; never treat LLM prose as a fact or
/// unverified knowledge as an objective accomplishment.
final class ArcCondition {
  ArcCondition({required this.kind, required String key, this.value, this.minute})
      : key = requireText(key, 'condition key') {
    final conditionMinute = minute;
    final conditionValue = value;
    if (key.length > 512 || (value?.length ?? 0) > 2000 ||
        (kind == ArcConditionKind.minuteAtLeast
          ? conditionMinute == null || conditionMinute < 0 || conditionValue != null || key != 'clock'
          : conditionMinute != null ||
            ((kind == ArcConditionKind.factEquals || kind == ArcConditionKind.goalCompleted)
              ? conditionValue == null || conditionValue.trim().isEmpty : conditionValue != null))) {
      throw const FormatException('Invalid narrative condition');
    }
  }
  final ArcConditionKind kind;
  final String key;
  final String? value;
  final int? minute;
  factory ArcCondition.fromJson(Object? raw) {
    final data = jsonObject(raw);
    return ArcCondition(kind: ArcConditionKind.values.byName(requireText(data['kind'], 'condition')),
      key: requireText(data['key'], 'key'), value: data['value'] as String?,
      minute: data['minute'] as int?);
  }
}

List<ArcCondition> arcConditions(Object? raw) {
  final list = requireList(raw ?? const [], 'conditions');
  if (list.length > 8) throw const FormatException('Too many arc conditions');
  return List.unmodifiable(list.map(ArcCondition.fromJson));
}

/// Authored hint is deliberately public-facing, never a raw hidden objective.
/// A separate reveal predicate controls when the hint may enter narration.
final class ArcStep {
  ArcStep({required String id, required this.publicHint,
    required Iterable<ArcCondition> completeWhen, required Iterable<ArcCondition> revealWhen})
      : id = requireText(id, 'step ID'),
        completeWhen = List.unmodifiable(completeWhen),
        revealWhen = List.unmodifiable(revealWhen) {
    if (id.length > 128 || (publicHint?.length ?? 0) > 600 || this.completeWhen.isEmpty) {
      throw const FormatException('Invalid narrative step');
    }
  }
  final String id;
  final String? publicHint;
  final List<ArcCondition> completeWhen, revealWhen;
  factory ArcStep.fromJson(Object? raw) {
    final data = jsonObject(raw);
    return ArcStep(id: requireText(data['id'], 'step ID'),
      publicHint: data['publicHint'] as String?,
      completeWhen: arcConditions(data['completeWhen']), revealWhen: arcConditions(data['revealWhen']));
  }
}

final class NarrativeArc {
  NarrativeArc({required String id, required this.kind, required int priority,
    required this.publicTitle, this.publicResolution, this.publicFailure,
    required Iterable<ArcCondition> activateWhen, required Iterable<ArcCondition> failWhen,
    required Iterable<ArcStep> steps, Iterable<ArcCondition> outcomeRevealWhen = const []})
      : id = requireText(id, 'arc ID'), priority = requireInt(priority, 'arc priority'),
        activateWhen = List.unmodifiable(activateWhen), failWhen = List.unmodifiable(failWhen),
        steps = List.unmodifiable(steps), outcomeRevealWhen = List.unmodifiable(outcomeRevealWhen) {
    if (id.length > 128 || priority > 100 || (publicTitle?.length ?? 0) > 160 ||
        (publicResolution?.length ?? 0) > 400 || (publicFailure?.length ?? 0) > 400 ||
        this.steps.isEmpty || this.steps.length > 12 ||
        this.steps.map((s) => s.id).toSet().length != this.steps.length) {
      throw const FormatException('Invalid narrative arc');
    }
  }
  final String id;
  final ArcKind kind;
  final int priority;
  final String? publicTitle, publicResolution, publicFailure;
  final List<ArcCondition> activateWhen, failWhen, outcomeRevealWhen;
  final List<ArcStep> steps;
  factory NarrativeArc.fromJson(Object? raw) {
    final data = jsonObject(raw);
    return NarrativeArc(id: requireText(data['id'], 'arc ID'),
      kind: ArcKind.values.byName((data['kind'] ?? 'custom') as String),
      priority: requireInt(data['priority'] ?? 50, 'priority'),
      publicTitle: data['publicTitle'] as String?,
      publicResolution: data['publicResolution'] as String?,
      publicFailure: data['publicFailure'] as String?,
      outcomeRevealWhen: arcConditions(data['outcomeRevealWhen']),
      activateWhen: arcConditions(data['activateWhen']), failWhen: arcConditions(data['failWhen']),
      steps: requireList(data['steps'], 'steps').map(ArcStep.fromJson));
  }
}

/// All state is branch-local. Deferred means no offers, not frozen world
/// consequences. The ledger retains historical state and choices.
final class ArcProgress {
  ArcProgress({required this.status, required int step, required int changedRevision,
    this.deferred = false, this.lastOfferedRevision})
      : step = requireInt(step, 'arc step'), changedRevision = requireInt(changedRevision, 'arc revision', min: 1) {
    final offered = lastOfferedRevision;
    if (step > 11 || (status == ArcStatus.dormant && step != 0) ||
        (status != ArcStatus.active && deferred) ||
        (offered != null && offered < 1)) {
      throw const FormatException('Invalid arc progression');
    }
  }
  final ArcStatus status;
  final int step, changedRevision;
  final bool deferred;
  final int? lastOfferedRevision;
  Map<String, Object?> toJson() => {
    'status': status.name, 'step': step, 'changedRevision': changedRevision,
    if (deferred) 'deferred': true,
    'lastOfferedRevision': ?lastOfferedRevision,
  };
  factory ArcProgress.fromJson(Object? raw) {
    final data = jsonObject(raw);
    return ArcProgress(status: ArcStatus.values.byName(requireText(data['status'], 'status')),
      step: requireInt(data['step'], 'step'),
      changedRevision: requireInt(data['changedRevision'], 'changed revision', min: 1),
      deferred: data['deferred'] as bool? ?? false,
      lastOfferedRevision: data['lastOfferedRevision'] as int?);
  }
}

final class NarrativeState {
  NarrativeState({required int revision, required int minute, required this.pace,
    required Map<String, ArcProgress> arcs, required int lastBeatRevision,
    required String evidenceId, this.offeredArcId})
      : revision = requireInt(revision, 'narrative revision', min: 1),
        minute = requireInt(minute, 'narrative minute'),
        arcs = Map.unmodifiable(arcs),
        lastBeatRevision = requireInt(lastBeatRevision, 'last beat revision'),
        evidenceId = requireText(evidenceId, 'narrative evidence') {
    if (lastBeatRevision > revision || this.arcs.length > 32 ||
        this.arcs.values.any((a) => a.changedRevision > revision ||
            (a.lastOfferedRevision ?? 0) > revision) ||
        (offeredArcId != null && (this.arcs[offeredArcId]?.status != ArcStatus.active ||
            this.arcs[offeredArcId]?.deferred != false ||
            this.arcs[offeredArcId]?.lastOfferedRevision != revision))) {
      throw const FormatException('Invalid narrative state');
    }
  }
  final int revision, minute, lastBeatRevision;
  final NarrativePace pace;
  final Map<String, ArcProgress> arcs;
  final String evidenceId;
  final String? offeredArcId;
  Map<String, Object?> toJson() => {
    'revision': revision, 'minute': minute, 'pace': pace.name,
    'arcs': arcs.map((id, arc) => MapEntry(id, arc.toJson())),
    'lastBeatRevision': lastBeatRevision, 'evidenceId': evidenceId,
    'offeredArcId': ?offeredArcId,
  };
  factory NarrativeState.fromJson(Object? raw) {
    final data = jsonObject(raw);
    return NarrativeState(revision: requireInt(data['revision'], 'revision', min: 1),
      minute: requireInt(data['minute'], 'minute'),
      pace: NarrativePace.values.byName(requireText(data['pace'], 'pace')),
      arcs: jsonObject(data['arcs']).map((id, a) => MapEntry(id, ArcProgress.fromJson(a))),
      lastBeatRevision: requireInt(data['lastBeatRevision'], 'last beat'),
      evidenceId: requireText(data['evidenceId'], 'evidence'),
      offeredArcId: data['offeredArcId'] as String?);
  }
}
