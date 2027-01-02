import 'character_profile.dart';
import 'json_value.dart';
import 'scenario_definition.dart';

const _maxWorldMinute = 0x7fffffff;

/// Persisted turn policy, separate from database and scenario versions.
/// The absent wire field always means the original scheduler rules.
const legacySimulationRulesVersion = 1;
const currentSimulationRulesVersion = 2;
/// Version 3 is the free-form, narrative-first policy.
const narrativeSimulationRulesVersion = 3;
/// Version 4 restores adaptive story direction and bounded autonomous activity.
const adaptiveSimulationRulesVersion = 4;

int requireSimulationRulesVersion(Object? raw) {
  if (raw is! int ||
      (raw != legacySimulationRulesVersion && raw != currentSimulationRulesVersion &&
         raw != narrativeSimulationRulesVersion && raw != adaptiveSimulationRulesVersion)) {
    throw const FormatException('Unsupported simulation rules version');
  }
  return raw;
}

String _text(Object? value, String field, [int limit = 128]) {
  final text = requireText(value, field);
  if (text.length > limit) throw FormatException('$field is too long');
  return text;
}

void _fields(Map<String, Object?> data, Set<String> fields) {
  if (data.keys.any((key) => !fields.contains(key))) {
    throw const FormatException('Unexpected simulation definition field');
  }
}

List<Object?> _list(Object? value, String field, int limit) {
  final values = requireList(value ?? const [], field);
  if (values.length > limit) throw FormatException('Too many $field');
  return values;
}

Map<String, String> _facts(Object? value) {
  final values = jsonObject(value ?? const {});
  if (values.length > 8) {
    throw const FormatException('Too many simulation facts');
  }
  final result = <String, String>{};
  for (final key in values.keys.toList()..sort()) {
    result[_text(key, 'fact key')] = _text(values[key], 'fact value', 512);
  }
  return Map.unmodifiable(result);
}

Map<String, int> _minutes(Map<String, int> source, int minute, int limit) {
  if (source.length > limit) {
    throw const FormatException('Too many simulation clocks');
  }
  final values = <String, int>{};
  for (final key in source.keys.toList()..sort()) {
    _text(key, 'simulation clock ID', 512);
    final value = requireInt(source[key], 'simulation clock minute');
    if (value > minute) {
      throw const FormatException('Simulation clock is in the future');
    }
    values[key] = value;
  }
  return Map.unmodifiable(values);
}

/// Persisted scheduler cursors and work clocks. Presence means that authored
/// one-shot events have already been seeded. No wall-clock or mutable RNG.
final class SimulationState {
  SimulationState({
    required int revision,
    required int minute,
    int nextActorIndex = 0,
    int nextEncounterIndex = 0,
    Map<String, int> actorMinutes = const {},
    Map<String, int> taskMinutes = const {},
  }) : revision = requireInt(revision, 'simulation revision', min: 1),
       minute = requireInt(minute, 'simulation minute'),
       nextActorIndex = requireInt(nextActorIndex, 'actor cursor'),
       nextEncounterIndex = requireInt(nextEncounterIndex, 'encounter cursor'),
       actorMinutes = _minutes(actorMinutes, minute, 256),
       taskMinutes = _minutes(taskMinutes, minute, 32) {
    if (revision > _maxWorldMinute ||
        minute > _maxWorldMinute ||
        nextActorIndex > 256 ||
        nextEncounterIndex > 32640) {
      throw const FormatException('Simulation state exceeds portable limits');
    }
  }

  final int revision;
  final int minute;
  final int nextActorIndex;
  final int nextEncounterIndex;
  final Map<String, int> actorMinutes;
  final Map<String, int> taskMinutes;

  Map<String, Object?> toJson() => {
    'revision': revision,
    'minute': minute,
    'nextActorIndex': nextActorIndex,
    'nextEncounterIndex': nextEncounterIndex,
    'actorMinutes': actorMinutes,
    'taskMinutes': taskMinutes,
  };

  factory SimulationState.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {
      'revision',
      'minute',
      'nextActorIndex',
      'nextEncounterIndex',
      'actorMinutes',
      'taskMinutes',
    });
    return SimulationState(
      revision: requireInt(data['revision'], 'simulation revision', min: 1),
      minute: requireInt(data['minute'], 'simulation minute'),
      nextActorIndex: requireInt(data['nextActorIndex'], 'actor cursor'),
      nextEncounterIndex: requireInt(
        data['nextEncounterIndex'],
        'encounter cursor',
      ),
      actorMinutes: jsonObject(
        data['actorMinutes'],
      ).map((key, value) => MapEntry(key, requireInt(value, 'actor minute'))),
      taskMinutes: jsonObject(data['taskMinutes'])
          .map((key, value) => MapEntry(key, requireInt(value, 'task minute'))),
    );
  }
}

final class TimedWorldEvent {
  TimedWorldEvent._({
    required this.id,
    required this.dueMinute,
    required this.facts,
    required this.moves,
    required this.activities,
    required this.publicNotice,
    required this.witnessLocationId,
  });
  final String id;
  final int dueMinute;
  final Map<String, String> facts;
  final Map<String, String> moves;
  final Map<String, CharacterActivity> activities;
  final String? publicNotice;
  final String? witnessLocationId;

  String get scheduledId => 'world:timed:$id';

  factory TimedWorldEvent.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {
      'id',
      'dueMinute',
      'facts',
      'moves',
      'activities',
      'publicNotice',
      'witnessLocationId',
    });
    final moves = <String, String>{};
    for (final rawMove in _list(data['moves'], 'timed moves', 8)) {
      final move = jsonObject(rawMove);
      _fields(move, {'actorId', 'locationId'});
      final actor = _text(move['actorId'], 'moving actor', 512);
      if (moves.containsKey(actor)) {
        throw const FormatException('Duplicate timed move');
      }
      moves[actor] = _text(move['locationId'], 'destination', 512);
    }
    final activities = <String, CharacterActivity>{};
    for (final rawActivity in _list(
      data['activities'],
      'timed activities',
      8,
    )) {
      final activity = jsonObject(rawActivity);
      _fields(activity, {'actorId', 'activity'});
      final actor = _text(activity['actorId'], 'active actor', 512);
      if (activities.containsKey(actor)) {
        throw const FormatException('Duplicate timed activity');
      }
      activities[actor] = CharacterActivity.values.byName(
        _text(activity['activity'], 'activity'),
      );
    }
    final due = requireInt(data['dueMinute'], 'scheduled minute');
    final facts = _facts(data['facts']);
    final notice = data['publicNotice'] == null
        ? null
        : _text(data['publicNotice'], 'public notice', 600);
    final witness = data['witnessLocationId'] == null
        ? null
        : _text(data['witnessLocationId'], 'witness location', 512);
    if (due > _maxWorldMinute ||
        facts.length + moves.length + activities.length > 8 ||
        (facts.isEmpty &&
            moves.isEmpty &&
            activities.isEmpty &&
            notice == null) ||
        witness != null && notice == null) {
      throw const FormatException('Invalid timed world event');
    }
    return TimedWorldEvent._(
      id: _text(data['id'], 'timed event ID'),
      dueMinute: due,
      facts: facts,
      moves: Map.unmodifiable(moves),
      activities: Map.unmodifiable(activities),
      publicNotice: notice,
      witnessLocationId: witness,
    );
  }
}

final class RoutineSegment {
  RoutineSegment._({
    required this.minuteOfDay,
    required this.locationId,
    required this.activity,
  });
  final int minuteOfDay;
  final String locationId;
  final CharacterActivity activity;

  factory RoutineSegment.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {'minuteOfDay', 'locationId', 'activity'});
    final minute = requireInt(data['minuteOfDay'], 'routine minute');
    if (minute >= 1440) {
      throw const FormatException('Invalid daily routine minute');
    }
    return RoutineSegment._(
      minuteOfDay: minute,
      locationId: _text(data['locationId'], 'routine location', 512),
      activity: CharacterActivity.values.byName(
        _text(data['activity'], 'routine activity'),
      ),
    );
  }
}

final class WorldRoutine {
  WorldRoutine._({required this.actorId, required this.segments});
  final String actorId;
  final List<RoutineSegment> segments;

  RoutineSegment at(int minute) {
    final daily = minute % 1440;
    return segments
            .where((segment) => segment.minuteOfDay <= daily)
            .lastOrNull ??
        segments.last;
  }

  factory WorldRoutine.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {'actorId', 'segments'});
    final segments =
        _list(
            data['segments'],
            'routine segments',
            8,
          ).map(RoutineSegment.fromJson).toList()
          ..sort((a, b) => a.minuteOfDay.compareTo(b.minuteOfDay));
    if (segments.isEmpty ||
        segments.map((s) => s.minuteOfDay).toSet().length != segments.length) {
      throw const FormatException('Invalid or duplicate routine segment');
    }
    return WorldRoutine._(
      actorId: _text(data['actorId'], 'routine actor', 512),
      segments: List.unmodifiable(segments),
    );
  }
}

final class WorldTask {
  WorldTask._({
    required this.id,
    required this.actorId,
    required this.goalId,
    required this.locationId,
    required this.durationMinutes,
    required this.progress,
    required this.requiresFacts,
    required this.requiresKnowledge,
    required this.completionFacts,
    required this.publicNotice,
  });
  final String id;
  final String actorId;
  final String goalId;
  final String locationId;
  final int durationMinutes;
  final int progress;
  final Map<String, String> requiresFacts;
  final List<String> requiresKnowledge;
  final Map<String, String> completionFacts;
  final String? publicNotice;

  factory WorldTask.fromJson(Object? raw) {
    final data = jsonObject(raw);
    _fields(data, {
      'id',
      'actorId',
      'goalId',
      'locationId',
      'durationMinutes',
      'progress',
      'requiresFacts',
      'requiresKnowledge',
      'completionFacts',
      'publicNotice',
    });
    final duration = requireInt(
      data['durationMinutes'],
      'task duration',
      min: 1,
    );
    final progress = requireInt(
      data['progress'] ?? 25,
      'task progress',
      min: 1,
    );
    if (duration > 10080 || progress > 25) {
      throw const FormatException('Invalid task duration or progress');
    }
    return WorldTask._(
      id: _text(data['id'], 'task ID'),
      actorId: _text(data['actorId'], 'task actor', 512),
      goalId: _text(data['goalId'], 'task goal'),
      locationId: _text(data['locationId'], 'task location', 512),
      durationMinutes: duration,
      progress: progress,
      requiresFacts: _facts(data['requiresFacts']),
      requiresKnowledge: List.unmodifiable(
        _list(
          data['requiresKnowledge'],
          'task beliefs',
          8,
        ).map((claim) => _text(claim, 'task belief', 512)),
      ),
      completionFacts: _facts(data['completionFacts']),
      publicNotice: data['publicNotice'] == null
          ? null
          : _text(data['publicNotice'], 'task public notice', 600),
    );
  }
}

/// Only these authored rules can create canonical autonomous outcomes.
/// Unstructured legacy prose is never interpreted as executable instructions.
final class WorldSimulationDefinition {
  WorldSimulationDefinition._({
    required this.timedEvents,
    required this.routines,
    required this.tasks,
  });
  final List<TimedWorldEvent> timedEvents;
  final List<WorldRoutine> routines;
  final List<WorldTask> tasks;

  factory WorldSimulationDefinition.fromScenario(ScenarioDefinition scenario) {
    final data = jsonObject(scenario.source['worldSimulation'] ?? const {});
    _fields(data, {'timedEvents', 'routines', 'tasks'});
    final timed =
        _list(
            data['timedEvents'],
            'timed events',
            64,
          ).map(TimedWorldEvent.fromJson).toList()
          ..sort((a, b) => a.id.compareTo(b.id));
    final routines =
        _list(
            data['routines'],
            'routines',
            32,
          ).map(WorldRoutine.fromJson).toList()
          ..sort((a, b) => a.actorId.compareTo(b.actorId));
    final tasks = _list(
      data['tasks'],
      'tasks',
      32,
    ).map(WorldTask.fromJson).toList()..sort((a, b) => a.id.compareTo(b.id));
    if (timed.map((e) => e.id).toSet().length != timed.length ||
        routines.map((e) => e.actorId).toSet().length != routines.length ||
        tasks.map((e) => e.id).toSet().length != tasks.length ||
        tasks.map((e) => canonicalJson([e.actorId, e.goalId])).toSet().length !=
            tasks.length ||
        scenario.actors.length > 256) {
      throw const FormatException(
        'Duplicate or oversized world simulation definition',
      );
    }
    final profiles = {
      for (final profile in scenarioCharacters(scenario)) profile.id: profile,
    };
    final locations = scenario.locations.map((l) => l.id).toSet();
    void actor(String id) {
      if (id == 'player' || !profiles.containsKey(id)) {
        throw const FormatException('World simulation requires a known NPC');
      }
    }

    void location(String id) {
      if (!locations.contains(id)) {
        throw const FormatException('Unknown simulation location');
      }
    }

    for (final event in timed) {
      for (final move in event.moves.entries) {
        actor(move.key);
        location(move.value);
      }
      for (final id in event.activities.keys) {
        actor(id);
      }
      final witness = event.witnessLocationId;
      if (witness != null) location(witness);
    }
    for (final routine in routines) {
      actor(routine.actorId);
      for (final segment in routine.segments) {
        location(segment.locationId);
      }
    }
    for (final task in tasks) {
      actor(task.actorId);
      location(task.locationId);
      if (!profiles[task.actorId]!.goals.any((g) => g.id == task.goalId)) {
        throw const FormatException('Unknown simulation goal');
      }
      final goal = profiles[task.actorId]!.goals.firstWhere(
        (g) => g.id == task.goalId,
      );
      if (!const {
        CharacterActivity.pursueGoal,
        CharacterActivity.work,
        CharacterActivity.investigate,
      }.contains(goal.activity)) {
        throw const FormatException(
          'Task requires an authored working goal activity',
        );
      }
    }
    return WorldSimulationDefinition._(
      timedEvents: List.unmodifiable(timed),
      routines: List.unmodifiable(routines),
      tasks: List.unmodifiable(tasks),
    );
  }
}
