import 'character_profile.dart';
import 'json_value.dart';

enum CharacterSignal { reassurance, setback, achievement, threat, rest, exertion }

final class CharacterGoalState {
  CharacterGoalState({required String id, required this.status, required int progress})
      : id = requireText(id, 'goal ID'), progress = requireInt(progress, 'goal progress') {
    if (progress > 100 || (status == GoalStatus.completed) != (progress == 100)) {
      throw const FormatException('Invalid goal progress');
    }
  }
  final String id;
  final GoalStatus status;
  final int progress;

  Map<String, Object?> toJson() => {'id': id, 'status': status.name, 'progress': progress};

  factory CharacterGoalState.fromJson(Object? raw) {
    final data = jsonObject(raw);
    return CharacterGoalState(id: requireText(data['id'], 'goal ID'),
      status: GoalStatus.values.byName(requireText(data['status'], 'goal status')),
      progress: requireInt(data['progress'], 'progress'));
  }
}

/// Dynamic values are separate from the scenario profile. No mutation by AI.
/// Evidence-backed events change these records; the engine never advances
/// goals or emotions just because the player failed to mention an NPC.
final class CharacterState {
  CharacterState({
    required String actorId,
    required this.activity,
    required int mood,
    required int tension,
    required int energy,
    required Map<String, CharacterGoalState> goals,
    required int lastRevision,
    required int lastMinute,
    required String evidenceId,
    this.activeGoalId,
  }) : actorId = requireText(actorId, 'character actor'),
       mood = mood, tension = tension, energy = energy,
       goals = Map.unmodifiable(goals),
       lastRevision = requireInt(lastRevision, 'character revision'),
       lastMinute = requireInt(lastMinute, 'character minute'),
       evidenceId = requireText(evidenceId, 'character evidence') {
    if (actorId == 'player' || mood < -100 || mood > 100 ||
        tension < 0 || tension > 100 || energy < 0 || energy > 100) {
      throw const FormatException('Invalid character state');
    }
    final active = this.goals.values.where((g) => g.status == GoalStatus.active).toList();
    if (this.goals.entries.any((e) => e.key != e.value.id) ||
        active.length > 1 ||
        (activeGoalId == null ? active.isNotEmpty
            : active.length != 1 || active.single.id != activeGoalId)) {
      throw const FormatException('Invalid active character goal');
    }
  }

  final String actorId;
  final CharacterActivity activity;
  final int mood;
  final int tension;
  final int energy;
  final Map<String, CharacterGoalState> goals;
  final int lastRevision;
  final int lastMinute;
  final String evidenceId;
  final String? activeGoalId;

  factory CharacterState.initial(CharacterProfile profile, int revision, int minute,
      String evidenceId) => CharacterState(
    actorId: profile.id, activity: CharacterActivity.idle,
    mood: 0, tension: 0, energy: 100,
    goals: {for (final goal in profile.goals)
      goal.id: CharacterGoalState(id: goal.id, status: GoalStatus.available, progress: 0)},
    lastRevision: revision, lastMinute: minute, evidenceId: evidenceId,
  );

  Map<String, Object?> toJson() => {
    'actorId': actorId, 'activity': activity.name, 'mood': mood,
    'tension': tension, 'energy': energy, 'lastRevision': lastRevision,
    'lastMinute': lastMinute, 'evidenceId': evidenceId,
    'goals': goals.map((id, g) => MapEntry(id, g.toJson())),
    if (activeGoalId != null) 'activeGoalId': activeGoalId,
  };

  factory CharacterState.fromJson(Object? raw) {
    final data = jsonObject(raw);
    if (data['mood'] is! int) throw const FormatException('Invalid character mood');
    return CharacterState(
      actorId: requireText(data['actorId'], 'actor'),
      activity: CharacterActivity.values.byName(requireText(data['activity'], 'activity')),
      mood: data['mood'] as int, tension: requireInt(data['tension'], 'tension'),
      energy: requireInt(data['energy'], 'energy'),
      goals: jsonObject(data['goals']).map((id, g) => MapEntry(id, CharacterGoalState.fromJson(g))),
      lastRevision: requireInt(data['lastRevision'], 'revision'),
      lastMinute: requireInt(data['lastMinute'], 'minute'),
      evidenceId: requireText(data['evidenceId'], 'evidence'),
      activeGoalId: data['activeGoalId'] as String?,
    );
  }

  CharacterState _copy({
    required int revision, required int minute, required String evidence,
    CharacterActivity? activity, int? mood, int? tension, int? energy,
    Map<String, CharacterGoalState>? goals, String? activeGoalId,
  }) {
    if (revision < lastRevision || minute < lastMinute) {
      throw const FormatException('Character event predates current state');
    }
    return CharacterState(
      actorId: actorId, activity: activity ?? this.activity,
      mood: mood ?? this.mood, tension: tension ?? this.tension,
      energy: energy ?? this.energy, goals: goals ?? this.goals,
      activeGoalId: goals == null ? this.activeGoalId : activeGoalId,
      lastRevision: revision, lastMinute: minute, evidenceId: evidence,
    );
  }

  CharacterState withActivity(CharacterActivity activity, int revision, int minute, String evidence) =>
      _copy(revision: revision, minute: minute, evidence: evidence, activity: activity);

  CharacterState applySignal(CharacterSignal signal, int revision, int minute, String evidence) {
    final (dm, dt, de) = switch (signal) {
      CharacterSignal.reassurance => (6, -8, 0),
      CharacterSignal.setback => (-8, 8, -3),
      CharacterSignal.achievement => (10, -4, -2),
      CharacterSignal.threat => (-5, 14, -4),
      CharacterSignal.rest => (2, -5, 15),
      CharacterSignal.exertion => (0, 3, -10),
    };
    return _copy(revision: revision, minute: minute, evidence: evidence,
      mood: (mood + dm).clamp(-100, 100), tension: (tension + dt).clamp(0, 100),
      energy: (energy + de).clamp(0, 100));
  }

  CharacterState updateGoal(String goalId, GoalStatus status, int progress,
      int revision, int minute, String evidence) {
    final old = goals[goalId];
    if (old == null || old.status == GoalStatus.completed || old.status == GoalStatus.abandoned ||
        progress < old.progress || progress - old.progress > 25 ||
        status == GoalStatus.available ||
        (status == GoalStatus.completed && old.status != GoalStatus.active) ||
        (status == GoalStatus.active && activeGoalId != null && activeGoalId != goalId) ||
        (progress > old.progress && old.status != GoalStatus.active)) {
      throw const FormatException('Invalid goal transition');
    }
    final next = CharacterGoalState(id: goalId, status: status, progress: progress);
    final records = {...goals, goalId: next};
    final active = status == GoalStatus.active ? goalId
        : activeGoalId == goalId ? null : activeGoalId;
    return _copy(revision: revision, minute: minute, evidence: evidence,
      goals: records, activeGoalId: active);
  }
}
