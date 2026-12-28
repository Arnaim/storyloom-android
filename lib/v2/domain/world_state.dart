import 'character_state.dart';
import 'json_value.dart';
import 'narrative_models.dart';
import 'rpg_models.dart';
import 'scenario_definition.dart';
import 'simulation_models.dart';
import 'world_records.dart';

/// All mutable-in-story data belongs to a timeline projection. Immutable
/// scenario definitions are stored separately by ID + revision.
final class WorldState {
  WorldState({
    required String scenarioId,
    required int scenarioRevision,
    required this.mode,
    required this.rating,
    required this.adultOptIn,
    required this.rpgEnabled,
    required String playerName,
    required int minute,
    required int randomState,
    required Set<String> locationIds,
    required Map<String, String?> actorLocations,
    Map<String, CharacterState> characters = const {},
    Map<String, String> facts = const {},
    Map<String, RelationshipState> relationships = const {},
    Map<String, KnowledgeRecord> knowledge = const {},
    Map<String, MemoryRecord> memories = const {},
    Map<String, ScheduledWorldEvent> scheduled = const {},
    this.narrative,
    this.simulation,
    this.rpg,
  }) : scenarioId = requireText(scenarioId, 'scenario ID'),
       scenarioRevision = requireInt(scenarioRevision, 'scenario revision', min: 1),
       playerName = requireText(playerName, 'player name'),
       minute = requireInt(minute, 'world minute'),
       randomState = requireInt(randomState, 'random state', min: 1),
       locationIds = Set.unmodifiable(locationIds),
       actorLocations = Map.unmodifiable(actorLocations),
       characters = Map.unmodifiable(characters),
       facts = Map.unmodifiable(facts),
       relationships = Map.unmodifiable(relationships),
       knowledge = Map.unmodifiable(knowledge),
       memories = Map.unmodifiable(memories),
       scheduled = Map.unmodifiable(scheduled) {
    if (rating == AudienceRating.mature && !adultOptIn) {
      throw const FormatException('Mature scenario requires adult opt-in');
    }
    if (!this.actorLocations.containsKey('player')) {
      throw const FormatException('Missing player');
    }
    if ((narrative?.minute ?? 0) > minute) {
      throw const FormatException('Narrative state is ahead of world time');
    }
    if (rpg != null && (!rpgEnabled || rpg!.minute > minute)) {
      throw const FormatException('Invalid RPG checkpoint');
    }
    if ((simulation?.minute ?? 0) > minute ||
        (simulation?.actorMinutes.keys.any((id) =>
          id == 'player' || !this.actorLocations.containsKey(id)) ?? false)) {
      throw const FormatException('Invalid world simulation checkpoint');
    }
    if (randomState > 0x7fffffff) {
      throw const FormatException('Random state out of bounds');
    }
    for (final location in this.locationIds) {
      requireText(location, 'location ID');
    }
    for (final entry in this.actorLocations.entries) {
      requireText(entry.key, 'actor ID');
      if (entry.value != null && !this.locationIds.contains(entry.value)) {
        throw FormatException('Unknown location: ${entry.value}');
      }
    }
    for (final entry in this.characters.entries) {
      final character = entry.value;
      if (entry.key != character.actorId || !hasActor(entry.key) ||
          entry.key == 'player' || character.lastMinute > minute) {
        throw const FormatException('Invalid dynamic character reference');
      }
    }
    for (final entry in this.facts.entries) {
      requireText(entry.key, 'fact ID');
      requireText(entry.value, 'fact text');
    }
    for (final entry in this.relationships.entries) {
      final edge = entry.value;
      if (entry.key != edge.key || !hasActor(edge.from) || !hasActor(edge.to) ||
          (edge.social?.lastMinute ?? 0) > minute) {
        throw const FormatException('Invalid relationship reference');
      }
    }
    for (final entry in this.knowledge.entries) {
      if (entry.key != entry.value.id || !hasActor(entry.value.holderId)) {
        throw const FormatException('Invalid knowledge reference');
      }
      knowledgeRoot(entry.value, this.knowledge);
    }
    for (final entry in this.memories.entries) {
      final memory = entry.value;
      if (entry.key != memory.id || !hasActor(memory.ownerId) ||
          memory.entityIds.any((id) => !hasActor(id) && !this.locationIds.contains(id))) {
        throw const FormatException('Invalid memory reference');
      }
      for (final sourceId in memory.sourceMemoryIds) {
        final source = this.memories[sourceId];
        if (source == null || source.ownerId != memory.ownerId ||
            source.kind == MemoryKind.summary || source.revision > memory.revision) {
          throw const FormatException('Invalid summary provenance');
        }
      }
      final supersedesId = memory.supersedesId;
      if (supersedesId != null) {
        final previous = this.memories[supersedesId];
        if (previous == null || previous.status != MemoryStatus.superseded ||
            previous.ownerId != memory.ownerId || previous.kind != memory.kind ||
            previous.subjectKey != memory.subjectKey ||
            previous.revision > memory.revision || (previous.pinned && !memory.pinned)) {
          throw const FormatException('Invalid correction provenance');
        }
      }
    }
    for (final entry in this.scheduled.entries) {
      if (entry.key != entry.value.id) {
        throw const FormatException('Invalid scheduled event reference');
      }
    }
  }

  static const schemaVersion = 1;
  final String scenarioId;
  final int scenarioRevision;
  final ExperienceMode mode;
  final AudienceRating rating;
  final bool adultOptIn;
  final bool rpgEnabled;
  final String playerName;
  final int minute;
  final int randomState;
  final Set<String> locationIds;
  final Map<String, String?> actorLocations;
  final Map<String, CharacterState> characters;
  final Map<String, String> facts;
  final Map<String, RelationshipState> relationships;
  final Map<String, KnowledgeRecord> knowledge;
  final Map<String, MemoryRecord> memories;
  final Map<String, ScheduledWorldEvent> scheduled;
  final NarrativeState? narrative;
  final SimulationState? simulation;
  final RpgState? rpg;

  bool hasActor(String id) => actorLocations.containsKey(id);

  factory WorldState.initial(
    ScenarioDefinition scenario, {
    required ExperienceMode mode,
    required String playerName,
    required int randomSeed,
    bool adultOptIn = false,
  }) => WorldState(
    scenarioId: scenario.id,
    scenarioRevision: scenario.revision,
    mode: mode,
    rating: scenario.rating,
    adultOptIn: adultOptIn,
    rpgEnabled: scenario.rpgEnabled,
    playerName: playerName,
    minute: 0,
    randomState: randomSeed,
    locationIds: scenario.locations.map((e) => e.id).toSet(),
    actorLocations: {
      'player': null,
      for (final actor in scenario.actors) actor.id: null,
    },
  );

  Map<String, Object?> toJson() => {
    'schema': schemaVersion,
    'scenarioId': scenarioId, 'scenarioRevision': scenarioRevision,
    'mode': mode.name, 'rating': rating.name,
    'adultOptIn': adultOptIn, 'rpgEnabled': rpgEnabled,
    'playerName': playerName, 'minute': minute, 'randomState': randomState,
    'locationIds': locationIds.toList()..sort(),
    'actorLocations': actorLocations, 'facts': facts,
    if (characters.isNotEmpty)
      'characters': characters.map((key, value) => MapEntry(key, value.toJson())),
    'relationships': relationships.map((key, value) => MapEntry(key, value.toJson())),
    'knowledge': knowledge.map((key, value) => MapEntry(key, value.toJson())),
    'memories': memories.map((key, value) => MapEntry(key, value.toJson())),
    'scheduled': scheduled.map((key, value) => MapEntry(key, value.toJson())),
    if (narrative != null) 'narrative': narrative!.toJson(),
    if (simulation != null) 'simulation': simulation!.toJson(),
    if (rpg != null) 'rpg': rpg!.toJson(),
  };

  factory WorldState.fromJson(Object? value) {
    final json = jsonObject(value);
    if (json['schema'] != schemaVersion ||
        json['adultOptIn'] is! bool || json['rpgEnabled'] is! bool) {
      throw const FormatException('Invalid or unsupported world schema');
    }
    return WorldState(
      scenarioId: requireText(json['scenarioId'], 'scenario ID'),
      scenarioRevision: requireInt(json['scenarioRevision'], 'revision', min: 1),
      mode: ExperienceMode.values.byName(requireText(json['mode'], 'mode')),
      rating: AudienceRating.values.byName(requireText(json['rating'], 'rating')),
      adultOptIn: json['adultOptIn'] as bool,
      rpgEnabled: json['rpgEnabled'] as bool,
      playerName: requireText(json['playerName'], 'player name'),
      minute: requireInt(json['minute'], 'world minute'),
      randomState: requireInt(json['randomState'], 'random state', min: 1),
      locationIds: requireList(json['locationIds'], 'locations')
          .map((e) => requireText(e, 'location ID')).toSet(),
      actorLocations: jsonObject(json['actorLocations']).map(
        (key, value) => MapEntry(key, optionalText(value, 'actor location')),
      ),
      characters: jsonObject(json['characters'] ?? const {}).map(
        (key, value) => MapEntry(key, CharacterState.fromJson(value)),
      ),
      facts: jsonObject(json['facts']).map(
        (key, value) => MapEntry(key, requireText(value, 'fact')),
      ),
      relationships: jsonObject(json['relationships']).map(
        (key, value) => MapEntry(key, RelationshipState.fromJson(value)),
      ),
      knowledge: jsonObject(json['knowledge']).map(
        (key, value) => MapEntry(key, KnowledgeRecord.fromJson(value)),
      ),
      memories: jsonObject(json['memories']).map(
        (key, value) => MapEntry(key, MemoryRecord.fromJson(value)),
      ),
      narrative: json['narrative'] == null ? null : NarrativeState.fromJson(json['narrative']),
      simulation: json['simulation'] == null ? null : SimulationState.fromJson(json['simulation']),
      rpg: json['rpg'] == null ? null : RpgState.fromJson(json['rpg']),
      scheduled: jsonObject(json['scheduled']).map(
        (key, value) => MapEntry(key, ScheduledWorldEvent.fromJson(value)),
      ),
    );
  }
}
