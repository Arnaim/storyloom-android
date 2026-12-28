import 'json_value.dart';
import 'world_records.dart';
import 'world_state.dart';

enum WorldEventKind {
  advanceTime, moveActor, setFact, setRelationship, recordKnowledge,
  recordMemory, schedule, resolveScheduled, setRandomState, changeMemoryStatus,
}

/// Versioned, validated event envelope. AI responses must never write this
/// directly; later orchestration will convert accepted proposals to events.
final class WorldEvent {
  WorldEvent._(this.kind, Map<String, Object?> data) : data = jsonObject(data);

  static const schemaVersion = 1;
  final WorldEventKind kind;
  final Map<String, Object?> data;

  factory WorldEvent.advanceTime(int minutes) => WorldEvent._(
    WorldEventKind.advanceTime, {'minutes': requireInt(minutes, 'minutes', min: 1)},
  );

  factory WorldEvent.moveActor(String actorId, String locationId) => WorldEvent._(
    WorldEventKind.moveActor, {
      'actorId': requireText(actorId, 'actor ID'),
      'locationId': requireText(locationId, 'location ID'),
    },
  );

  factory WorldEvent.setFact(String id, String text) => WorldEvent._(
    WorldEventKind.setFact, {
      'id': requireText(id, 'fact ID'), 'text': requireText(text, 'fact text'),
    },
  );

  factory WorldEvent.setRelationship(RelationshipState value) =>
      WorldEvent._(WorldEventKind.setRelationship, value.toJson());

  factory WorldEvent.recordKnowledge(KnowledgeRecord value) =>
      WorldEvent._(WorldEventKind.recordKnowledge, value.toJson());

  factory WorldEvent.recordMemory(MemoryRecord value) =>
      WorldEvent._(WorldEventKind.recordMemory, value.toJson());

  /// Explicit curator/lifecycle command. Supersession is handled only by
  /// inserting a replacement record with its own immutable evidence.
  factory WorldEvent.changeMemoryStatus(String id, MemoryStatus status, String evidenceId) {
    if (status != MemoryStatus.archived && status != MemoryStatus.resolved) {
      throw const FormatException('Unsupported memory status transition');
    }
    return WorldEvent._(WorldEventKind.changeMemoryStatus, {
      'id': requireText(id, 'memory ID'), 'status': status.name,
      'evidenceId': requireText(evidenceId, 'status evidence'),
    });
  }

  factory WorldEvent.schedule(ScheduledWorldEvent value) =>
      WorldEvent._(WorldEventKind.schedule, value.toJson());

  factory WorldEvent.resolveScheduled(String id) => WorldEvent._(
    WorldEventKind.resolveScheduled, {'id': requireText(id, 'scheduled ID')},
  );

  factory WorldEvent.setRandomState(int state) {
    if (state < 1 || state > 0x7fffffff) {
      throw const FormatException('Random state out of bounds');
    }
    return WorldEvent._(WorldEventKind.setRandomState, {'state': state});
  }

  Map<String, Object?> toJson() => {
    'schema': schemaVersion, 'kind': kind.name, 'data': data,
  };

  factory WorldEvent.fromJson(Object? value) {
    final json = jsonObject(value);
    if (json['schema'] != schemaVersion) {
      throw const FormatException('Unsupported event schema');
    }
    final data = jsonObject(json['data']);
    return switch (WorldEventKind.values.byName(requireText(json['kind'], 'kind'))) {
      WorldEventKind.advanceTime => WorldEvent.advanceTime(
        requireInt(data['minutes'], 'minutes', min: 1),
      ),
      WorldEventKind.moveActor => WorldEvent.moveActor(
        requireText(data['actorId'], 'actor ID'),
        requireText(data['locationId'], 'location ID'),
      ),
      WorldEventKind.setFact => WorldEvent.setFact(
        requireText(data['id'], 'fact ID'), requireText(data['text'], 'fact text'),
      ),
      WorldEventKind.setRelationship =>
          WorldEvent.setRelationship(RelationshipState.fromJson(data)),
      WorldEventKind.recordKnowledge =>
          WorldEvent.recordKnowledge(KnowledgeRecord.fromJson(data)),
      WorldEventKind.recordMemory => WorldEvent.recordMemory(MemoryRecord.fromJson(data)),
      WorldEventKind.changeMemoryStatus => WorldEvent.changeMemoryStatus(
        requireText(data['id'], 'memory ID'),
        MemoryStatus.values.byName(requireText(data['status'], 'status')),
        requireText(data['evidenceId'], 'status evidence'),
      ),
      WorldEventKind.schedule => WorldEvent.schedule(ScheduledWorldEvent.fromJson(data)),
      WorldEventKind.resolveScheduled =>
          WorldEvent.resolveScheduled(requireText(data['id'], 'scheduled ID')),
      WorldEventKind.setRandomState =>
          WorldEvent.setRandomState(requireInt(data['state'], 'random state', min: 1)),
    };
  }
}

/// Pure deterministic projection. Invalid commands cannot mutate the input.
/// No clock, network, Flutter, random generator or database access.
WorldState reduceWorld(WorldState previous, Iterable<WorldEvent> events) {
  var minute = previous.minute;
  var random = previous.randomState;
  final actors = Map<String, String?>.of(previous.actorLocations);
  final facts = Map<String, String>.of(previous.facts);
  final relationships = Map<String, RelationshipState>.of(previous.relationships);
  final knowledge = Map<String, KnowledgeRecord>.of(previous.knowledge);
  final memories = Map<String, MemoryRecord>.of(previous.memories);
  final scheduled = Map<String, ScheduledWorldEvent>.of(previous.scheduled);

  for (final event in events) {
    final data = event.data;
    switch (event.kind) {
      case WorldEventKind.advanceTime:
        final delta = data['minutes'] as int;
        // Bound to a portable safe integer range; prevent wrapping.
        if (minute > 0x7fffffff - delta) {
          throw const FormatException('World time overflow');
        }
        minute += delta;
      case WorldEventKind.moveActor:
        final actor = data['actorId'] as String;
        final location = data['locationId'] as String;
        if (!actors.containsKey(actor) || !previous.locationIds.contains(location)) {
          throw const FormatException('Unknown actor or location');
        }
        actors[actor] = location;
      case WorldEventKind.setFact:
        facts[data['id'] as String] = data['text'] as String;
      case WorldEventKind.setRelationship:
        final edge = RelationshipState.fromJson(data);
        relationships[edge.key] = edge;
      case WorldEventKind.recordKnowledge:
        final record = KnowledgeRecord.fromJson(data);
        if (knowledge.containsKey(record.id)) {
          throw const FormatException('Duplicate knowledge record');
        }
        knowledge[record.id] = record;
      case WorldEventKind.recordMemory:
        final record = MemoryRecord.fromJson(data);
        if (memories.containsKey(record.id)) {
          throw const FormatException('Duplicate memory record');
        }
        if (!record.isActive) throw const FormatException('New memory must be active');
        for (final sourceId in record.sourceMemoryIds) {
          final source = memories[sourceId];
          if (source == null || source.ownerId != record.ownerId ||
              source.kind == MemoryKind.summary || source.revision > record.revision) {
            throw const FormatException('Invalid summary evidence');
          }
        }
        final replacedId = record.supersedesId;
        if (replacedId != null) {
          final replaced = memories[replacedId];
          if (replaced == null || !replaced.isActive ||
              replaced.ownerId != record.ownerId || replaced.kind != record.kind ||
              replaced.subjectKey != record.subjectKey ||
              record.revision < replaced.revision || (replaced.pinned && !record.pinned)) {
            throw const FormatException('Invalid memory supersession');
          }
          memories[replacedId] = replaced.withStatus(MemoryStatus.superseded);
        }
        memories[record.id] = record;
      case WorldEventKind.changeMemoryStatus:
        final record = memories[data['id'] as String];
        if (record == null || !record.isActive) {
          throw const FormatException('Memory is missing or inactive');
        }
        final status = MemoryStatus.values.byName(data['status'] as String);
        memories[record.id] = record.withStatus(status);
      case WorldEventKind.schedule:
        final record = ScheduledWorldEvent.fromJson(data);
        if (record.dueMinute < minute || scheduled.containsKey(record.id)) {
          throw const FormatException('Invalid or duplicate scheduled event');
        }
        scheduled[record.id] = record;
      case WorldEventKind.resolveScheduled:
        final record = scheduled[data['id'] as String];
        if (record == null || record.dueMinute > minute) {
          throw const FormatException('Scheduled event not due or missing');
        }
        scheduled.remove(record.id);
      case WorldEventKind.setRandomState:
        random = data['state'] as int;
    }
  }

  return WorldState(
    scenarioId: previous.scenarioId,
    scenarioRevision: previous.scenarioRevision,
    mode: previous.mode, rating: previous.rating,
    adultOptIn: previous.adultOptIn, rpgEnabled: previous.rpgEnabled,
    playerName: previous.playerName, minute: minute, randomState: random,
    locationIds: previous.locationIds, actorLocations: actors,
    facts: facts, relationships: relationships, knowledge: knowledge,
    memories: memories, scheduled: scheduled,
  );
}
