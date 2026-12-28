import 'character_profile.dart';
import 'character_state.dart';
import 'json_value.dart';
import 'narrative_models.dart';
import 'rpg_models.dart';
import 'scenario_definition.dart';
import 'simulation_models.dart';
import 'social_models.dart';
import 'social_rules.dart';
import 'world_records.dart';
import 'world_state.dart';

enum WorldEventKind {
  advanceTime, moveActor, setFact, setRelationship, recordKnowledge,
  recordMemory, schedule, resolveScheduled, setRandomState, changeMemoryStatus,
  initializeCharacter, setCharacterActivity, characterSignal, updateCharacterGoal, shareKnowledge,
  socialInteraction, setNarrative, setSimulation, setRpg,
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

  factory WorldEvent.setNarrative(NarrativeState value) =>
      WorldEvent._(WorldEventKind.setNarrative, value.toJson());

  factory WorldEvent.setSimulation(SimulationState value) =>
      WorldEvent._(WorldEventKind.setSimulation, value.toJson());

  factory WorldEvent.setRpg(RpgState value) =>
      WorldEvent._(WorldEventKind.setRpg, value.toJson());

  factory WorldEvent.socialInteraction(SocialInteraction value) =>
      WorldEvent._(WorldEventKind.socialInteraction, value.toJson());

  factory WorldEvent.recordKnowledge(KnowledgeRecord value) =>
      WorldEvent._(WorldEventKind.recordKnowledge, value.toJson());

  factory WorldEvent.initializeCharacter(CharacterState state) =>
      WorldEvent._(WorldEventKind.initializeCharacter, state.toJson());

  factory WorldEvent.setCharacterActivity(String actorId, CharacterActivity activity,
      int revision, String evidenceId) => WorldEvent._(WorldEventKind.setCharacterActivity, {
    'actorId': requireText(actorId, 'actor ID'), 'activity': activity.name,
    'revision': requireInt(revision, 'revision'), 'evidenceId': requireText(evidenceId, 'evidence'),
  });

  factory WorldEvent.characterSignal(String actorId, CharacterSignal signal,
      int revision, String evidenceId) => WorldEvent._(WorldEventKind.characterSignal, {
    'actorId': requireText(actorId, 'actor ID'), 'signal': signal.name,
    'revision': requireInt(revision, 'revision'), 'evidenceId': requireText(evidenceId, 'evidence'),
  });

  factory WorldEvent.updateCharacterGoal(String actorId, String goalId, GoalStatus status,
      int progress, int revision, String evidenceId) => WorldEvent._(WorldEventKind.updateCharacterGoal, {
    'actorId': requireText(actorId, 'actor ID'), 'goalId': requireText(goalId, 'goal ID'),
    'status': status.name, 'progress': requireInt(progress, 'progress'),
    'revision': requireInt(revision, 'revision'), 'evidenceId': requireText(evidenceId, 'evidence'),
  });

  /// Explicit trusted local disclosure, never an arbitrary model patch.
  factory WorldEvent.shareKnowledge({
    required String id, required String sourceId, required String speakerId,
    required String recipientId, required String evidenceId, bool discloseSecret = false,
  }) => WorldEvent._(WorldEventKind.shareKnowledge, {
    'id': requireText(id, 'knowledge ID'), 'sourceId': requireText(sourceId, 'source ID'),
    'speakerId': requireText(speakerId, 'speaker ID'),
    'recipientId': requireText(recipientId, 'recipient ID'),
    'evidenceId': requireText(evidenceId, 'evidence'),
    if (discloseSecret) 'discloseSecret': true,
  });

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
      WorldEventKind.setNarrative => WorldEvent.setNarrative(NarrativeState.fromJson(data)),
      WorldEventKind.setSimulation => WorldEvent.setSimulation(SimulationState.fromJson(data)),
      WorldEventKind.setRpg => WorldEvent.setRpg(RpgState.fromJson(data)),
      WorldEventKind.socialInteraction => WorldEvent.socialInteraction(SocialInteraction.fromJson(data)),
      WorldEventKind.recordKnowledge =>
          WorldEvent.recordKnowledge(KnowledgeRecord.fromJson(data)),
      WorldEventKind.initializeCharacter => WorldEvent.initializeCharacter(CharacterState.fromJson(data)),
      WorldEventKind.setCharacterActivity => WorldEvent.setCharacterActivity(
        requireText(data['actorId'], 'actor'),
        CharacterActivity.values.byName(requireText(data['activity'], 'activity')),
        requireInt(data['revision'], 'revision'), requireText(data['evidenceId'], 'evidence')),
      WorldEventKind.characterSignal => WorldEvent.characterSignal(
        requireText(data['actorId'], 'actor'),
        CharacterSignal.values.byName(requireText(data['signal'], 'signal')),
        requireInt(data['revision'], 'revision'), requireText(data['evidenceId'], 'evidence')),
      WorldEventKind.updateCharacterGoal => WorldEvent.updateCharacterGoal(
        requireText(data['actorId'], 'actor'), requireText(data['goalId'], 'goal'),
        GoalStatus.values.byName(requireText(data['status'], 'goal status')),
        requireInt(data['progress'], 'progress'), requireInt(data['revision'], 'revision'),
        requireText(data['evidenceId'], 'evidence')),
      WorldEventKind.shareKnowledge => WorldEvent.shareKnowledge(
        id: requireText(data['id'], 'ID'), sourceId: requireText(data['sourceId'], 'source'),
        speakerId: requireText(data['speakerId'], 'speaker'),
        recipientId: requireText(data['recipientId'], 'recipient'),
        evidenceId: requireText(data['evidenceId'], 'evidence'),
        discloseSecret: data['discloseSecret'] as bool? ?? false),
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
  final characters = Map<String, CharacterState>.of(previous.characters);
  final facts = Map<String, String>.of(previous.facts);
  final relationships = Map<String, RelationshipState>.of(previous.relationships);
  final knowledge = Map<String, KnowledgeRecord>.of(previous.knowledge);
  final memories = Map<String, MemoryRecord>.of(previous.memories);
  final scheduled = Map<String, ScheduledWorldEvent>.of(previous.scheduled);
  var narrative = previous.narrative;
  var simulation = previous.simulation;
  var rpg = previous.rpg;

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
        if (edge.social != null || relationships[edge.key]?.social != null) {
          throw const FormatException('Managed relationship requires a social event');
        }
        relationships[edge.key] = edge;
      case WorldEventKind.socialInteraction:
        final interaction = SocialInteraction.fromJson(data);
        final from = interaction.from;
        final to = interaction.to;
        final place = actors[from];
        final abstractPair = previous.mode == ExperienceMode.character &&
            actors.length == 2 && place == null && actors[to] == null;
        if (!actors.containsKey(from) || !actors.containsKey(to) ||
            !(place != null && place == actors[to] || abstractPair)) {
          throw const FormatException('Social interaction requires a valid encounter');
        }
        final reverseKey = canonicalJson([to, from]);
        relationships[interaction.key] = applySocialInteraction(
          event: interaction, minute: minute, previous: relationships[interaction.key],
          reverse: relationships[reverseKey]);
      case WorldEventKind.recordKnowledge:
        final record = KnowledgeRecord.fromJson(data);
        if (knowledge.containsKey(record.id)) {
          throw const FormatException('Duplicate knowledge record');
        }
        if (record.origin == KnowledgeOrigin.reported) {
          throw const FormatException('Reports must use an explicit sharing event');
        }
        knowledge[record.id] = record;
      case WorldEventKind.shareKnowledge:
        final source = knowledge[data['sourceId']];
        final speaker = data['speakerId'] as String;
        final recipient = data['recipientId'] as String;
        final id = data['id'] as String;
        final place = actors[speaker];
        final samePlace = place != null && actors[recipient] == place;
        // Character mode permits a single explicit conversational pair before
        // a physical location is assigned. Unknown locations in world/story
        // mode never imply co-presence.
        final abstractConversation = previous.mode == ExperienceMode.character &&
            actors.length == 2 && actors.containsKey(speaker) &&
            actors.containsKey(recipient) && place == null && actors[recipient] == null;
        if (source == null || source.holderId != speaker || speaker == recipient ||
            !actors.containsKey(recipient) || (!samePlace && !abstractConversation) ||
            knowledge.containsKey(id) ||
            (source.isSecret && data['discloseSecret'] != true)) {
          throw const FormatException('Invalid or unauthorized knowledge transfer');
        }
        final root = knowledgeRoot(source, knowledge);
        if (knowledge.values.any((k) => k.holderId == recipient &&
            knowledgeRoot(k, knowledge) == root)) {
          throw const FormatException('Recipient already holds this claim');
        }
        knowledge[id] = KnowledgeRecord(id: id, holderId: recipient,
          claim: source.claim, source: data['evidenceId'] as String,
          confidence: (source.confidence - 10).clamp(0, 100).toInt(),
          origin: KnowledgeOrigin.reported, isSecret: source.isSecret,
          sourceKnowledgeId: source.id, speakerId: speaker);
      case WorldEventKind.initializeCharacter:
        final state = CharacterState.fromJson(data);
        if (!actors.containsKey(state.actorId) || characters.containsKey(state.actorId) ||
            state.lastMinute != minute || state.activity != CharacterActivity.idle ||
            state.mood != 0 || state.tension != 0 || state.energy != 100 ||
            state.activeGoalId != null || state.goals.values.any((g) =>
              g.status != GoalStatus.available || g.progress != 0)) {
          throw const FormatException('Invalid character initialization');
        }
        characters[state.actorId] = state;
      case WorldEventKind.setCharacterActivity:
        final id = data['actorId'] as String;
        final state = characters[id];
        if (state == null) throw const FormatException('Unknown character state');
        characters[id] = state.withActivity(
          CharacterActivity.values.byName(data['activity'] as String),
          data['revision'] as int, minute, data['evidenceId'] as String);
      case WorldEventKind.characterSignal:
        final id = data['actorId'] as String;
        final state = characters[id];
        if (state == null) throw const FormatException('Unknown character state');
        characters[id] = state.applySignal(
          CharacterSignal.values.byName(data['signal'] as String),
          data['revision'] as int, minute, data['evidenceId'] as String);
      case WorldEventKind.updateCharacterGoal:
        final id = data['actorId'] as String;
        final state = characters[id];
        if (state == null) throw const FormatException('Unknown character state');
        characters[id] = state.updateGoal(data['goalId'] as String,
          GoalStatus.values.byName(data['status'] as String), data['progress'] as int,
          data['revision'] as int, minute, data['evidenceId'] as String);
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
      case WorldEventKind.setNarrative:
        final next = NarrativeState.fromJson(data);
        if (next.minute != minute || next.revision <= (narrative?.revision ?? 0)) {
          throw const FormatException('Invalid narrative event chronology');
        }
        narrative = next;
      case WorldEventKind.setSimulation:
        final next = SimulationState.fromJson(data);
        if (next.minute != minute || next.revision <= (simulation?.revision ?? 0) ||
            next.minute < (simulation?.minute ?? 0)) {
          throw const FormatException('Invalid simulation event chronology');
        }
        simulation = next;
      case WorldEventKind.setRandomState:
        random = data['state'] as int;
      case WorldEventKind.setRpg:
        final next = RpgState.fromJson(data);
        if (!previous.rpgEnabled || next.minute != minute ||
            (rpg != null && (next.revision <= rpg.revision || next.minute < rpg.minute))) {
          throw const FormatException('Invalid RPG event chronology');
        }
        rpg = next;
    }
  }

  return WorldState(
    scenarioId: previous.scenarioId,
    scenarioRevision: previous.scenarioRevision,
    mode: previous.mode, rating: previous.rating,
    adultOptIn: previous.adultOptIn, rpgEnabled: previous.rpgEnabled,
    playerName: previous.playerName, minute: minute, randomState: random,
    locationIds: previous.locationIds, actorLocations: actors,
    characters: characters, facts: facts, relationships: relationships, knowledge: knowledge,
    memories: memories, scheduled: scheduled, narrative: narrative, simulation: simulation, rpg: rpg,
  );
}
