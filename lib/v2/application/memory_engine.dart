import '../domain/json_value.dart';
import '../domain/memory_index.dart';
import '../domain/narrative_travel.dart';
import '../domain/player_action.dart';
import '../domain/roleplay_input.dart';
import '../domain/scenario_definition.dart';
import '../domain/world_event.dart';
import '../domain/world_records.dart';
import '../domain/world_state.dart';
import 'turn_journal.dart';

String memoryExcerpt(String text, int maxRunes) =>
    String.fromCharCodes(text.runes.take(maxRunes));

/// Bounded extractive continuity reference. Keep the opening and the ending
/// (where a question, offer, or unresolved decision often appears). The gap
/// is explicit and no new story text is invented.
String continuityExcerpt(String text, int maxRunes) {
  if (maxRunes < 1) throw RangeError.value(maxRunes, 'maxRunes');
  final points = text.runes.toList(growable: false);
  if (points.length <= maxRunes) return text;
  const gap = '\n[...]\n';
  if (maxRunes <= gap.length + 1) {
    return String.fromCharCodes(points.skip(points.length - maxRunes));
  }
  final remaining = maxRunes - gap.length;
  final head = remaining ~/ 3;
  final tail = remaining - head;
  return String.fromCharCodes(points.take(head)) + gap +
      String.fromCharCodes(points.skip(points.length - tail));
}

/// Match complete names rather than arbitrary substrings. Entity links aid
/// retrieval only; they do not prove presence, knowledge or participation.
List<String> mentionedMemoryEntities(ScenarioDefinition scenario, String text) {
  final normalized = text.toLowerCase();
  final result = <String>[];
  for (final entity in [...scenario.actors, ...scenario.locations]) {
    final pattern = RegExp(
      r'(^|[^\p{L}\p{N}\p{M}])' + RegExp.escape(entity.name.toLowerCase()) +
          r'(?=$|[^\p{L}\p{N}\p{M}])',
      unicode: true,
    );
    if (pattern.hasMatch(normalized)) result.add(entity.id);
  }
  return List.unmodifiable(result);
}

/// Local, deterministic memory capture. Exact excerpts reference the accepted
/// turn ledger; only explicit player speech beginning with a promise is
/// classified as an open promise. Do not infer NPC motives or hidden facts.
final class MemoryEngine {
  const MemoryEngine();
  static const consolidationInterval = 12;

  List<WorldEvent> capture({
    required TurnIntent intent,
    required ScenarioDefinition scenario,
    required WorldState before,
    WorldState? after,
    required String narration,
    required Iterable<WorldEvent> observations,
  }) {
    final revision = intent.baseRevision + 1;
    final evidence = 'turn:${intent.requestId}';
    final records = <MemoryRecord>[];
    final action = intent.action;
    final narrativeFirst = usesNarrativeFirst(action, intent.simulationRulesVersion);
    final speech = continuityExcerpt(action.text, 360);
    final scene = continuityExcerpt(narration, 700);
    final text = 'Action: $speech\nNarration excerpt: $scene';
    final entities = mentionedMemoryEntities(scenario, text);
    final location = before.actorLocations['player'];
    // Structured commands link their actual selected target/destination
    // even if neither name occurs in the bounded narration excerpt.
    final commandLinks = <String>{
      if (action.targetActorId != null && before.hasActor(action.targetActorId!))
        action.targetActorId!,
      if (action.destinationId != null && before.locationIds.contains(action.destinationId))
        action.destinationId!,
      if (narrativeFirst && after != null) ...[
        if (after.actorLocations['player'] != null) after.actorLocations['player']!,
        for (final record in after.knowledge.values)
          if (record.source == evidence && record.speakerId == 'player' &&
              record.id.startsWith('speech:')) record.holderId,
      ],
    };
    final entityIds = <String>{...entities, ...commandLinks, ?location};
    records.add(MemoryRecord(
      id: 'episode:${intent.requestId}', kind: MemoryKind.episodic,
      ownerId: 'player', text: text, importance: action.kind == PlayerActionKind.opening ? 75 : 45,
      evidenceId: evidence, revision: revision, origin: MemoryOrigin.narration,
      entityIds: entityIds,
    ));

    final promisePattern = RegExp(r'^i\s+(?:promise|vow)\b', caseSensitive: false);
    final promiseText = narrativeFirst
        ? parseRoleplay(action.text).where((part) =>
            part.channel == RoleplayChannel.speech &&
            promisePattern.hasMatch(part.text.trim())).firstOrNull?.text
        : action.kind == PlayerActionKind.say && promisePattern.hasMatch(action.text.trim())
            ? action.text : null;
    if (promiseText != null) {
      // Only actual spoken commitment, never private thought or narrator prose.
      final promise = memoryExcerpt(promiseText, 800);
      final duplicate = before.memories.values.any((m) =>
        m.ownerId == 'player' && m.kind == MemoryKind.promise && m.isActive &&
        normalizedClaim(m.text) == normalizedClaim(promise));
      if (!duplicate) {
        records.add(MemoryRecord(
          id: 'promise:${intent.requestId}', kind: MemoryKind.promise,
          ownerId: 'player', text: promise, importance: 95, evidenceId: evidence,
          revision: revision, origin: MemoryOrigin.playerAction,
          entityIds: {...mentionedMemoryEntities(scenario, promise), ...commandLinks},
        ));
      }
    }

    // Optional second-call extraction is already validated in M3; mirror only
    // player-scoped evidence, and never elevate it into canonical facts.
    final existing = before.memories.values.where((m) =>
      m.ownerId == 'player' && m.origin == MemoryOrigin.observation && m.isActive)
        .map((m) => normalizedClaim(m.text)).toSet();
    for (final event in observations) {
      if (event.kind != WorldEventKind.recordKnowledge) continue;
      final observation = KnowledgeRecord.fromJson(event.data);
      if (observation.holderId != 'player' || observation.source != evidence ||
          !narration.contains(observation.claim)) {
        throw const FormatException('Invalid memory observation evidence');
      }
      if (!existing.add(normalizedClaim(observation.claim))) continue;
      records.add(MemoryRecord(
        id: 'memory:${observation.id}', kind: MemoryKind.episodic,
        ownerId: 'player', text: observation.claim, importance: 70,
        evidenceId: evidence, revision: revision, origin: MemoryOrigin.observation,
        entityIds: mentionedMemoryEntities(scenario, observation.claim),
      ));
    }

    // Extractive consolidation every 12 committed revisions. Keep originals,
    // reference the exact sources, do not create AI-written invented facts.
    if (revision % consolidationInterval == 0) {
      final candidates = [...before.memories.values, ...records]
          .where((m) => m.ownerId == 'player' && m.isActive &&
              m.kind == MemoryKind.episodic &&
              (!narrativeFirst || m.id.startsWith('episode:')) &&
              m.revision > revision - consolidationInterval &&
              m.revision <= revision).toList()
        ..sort((a, b) {
          final salience = b.importance.compareTo(a.importance);
          if (salience != 0) return salience;
          final time = b.revision.compareTo(a.revision);
          return time != 0 ? time : a.id.compareTo(b.id);
        });
      // V3 chapters are a chronological internal digest, not save slots.
      // Keep each original and cover the whole available interval.
      final selected = candidates.take(narrativeFirst ? consolidationInterval : 4).toList()
        ..sort((a, b) {
          final time = a.revision.compareTo(b.revision);
          return time != 0 ? time : a.id.compareTo(b.id);
        });
      if (selected.isNotEmpty) {
        records.add(MemoryRecord(
          id: 'summary:${intent.requestId}', kind: MemoryKind.summary,
          ownerId: 'player', text: selected.map((m) =>
            '[Turn ${m.revision}] ${continuityExcerpt(m.text, narrativeFirst ? 120 : 240)}').join('\n'),
          importance: 55, evidenceId: evidence, revision: revision,
          origin: MemoryOrigin.extractiveSummary,
          entityIds: selected.expand((m) => m.entityIds),
          sourceMemoryIds: selected.map((m) => m.id),
        ));
      }
    }
    return List.unmodifiable(records.map(WorldEvent.recordMemory));
  }

  /// Trusted local curation. Not a model-callable API. Contradictory claims
  /// coexist unless the player explicitly identifies the record to correct.
  /// Events are validated again by the reducer before a transactional commit.
  WorldEvent curate({
    required WorldState state,
    required String id,
    required String ownerId,
    required String text,
    required String subject,
    required String value,
    required String evidenceId,
    required int revision,
    MemoryKind kind = MemoryKind.semantic,
    bool pinned = false,
    String? correctsId,
    Iterable<String> entityIds = const [],
  }) {
    if (kind != MemoryKind.semantic && kind != MemoryKind.relationship &&
        kind != MemoryKind.promise) {
      throw const FormatException('Unsupported curated memory kind');
    }
    final subjectKey = normalizedClaim(requireText(subject, 'subject'));
    if (text.length > 2000 || subjectKey.length > 200 || value.length > 500) {
      throw const FormatException('Curated memory exceeds limits');
    }
    final old = correctsId == null ? null : state.memories[correctsId];
    if (correctsId != null && (old == null || !old.isActive ||
        old.ownerId != ownerId || old.kind != kind || old.subjectKey != subjectKey)) {
      throw const FormatException('Correction target does not match');
    }
    final event = WorldEvent.recordMemory(MemoryRecord(
      id: id, kind: kind, ownerId: ownerId, text: text, importance: 95,
      evidenceId: evidenceId, revision: revision, origin: MemoryOrigin.curated,
      subjectKey: subjectKey, claimValue: value, pinned: pinned || (old?.pinned ?? false),
      supersedesId: correctsId, entityIds: entityIds,
    ));
    reduceWorld(state, [event]);
    return event;
  }

  WorldEvent changeStatus({
    required WorldState state,
    required String ownerId,
    required String memoryId,
    required MemoryStatus status,
    required String evidenceId,
  }) {
    if (state.memories[memoryId]?.ownerId != ownerId) {
      throw const FormatException('Memory does not belong to this owner');
    }
    final event = WorldEvent.changeMemoryStatus(memoryId, status, evidenceId);
    reduceWorld(state, [event]);
    return event;
  }
}
