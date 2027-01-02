import '../domain/json_value.dart';
import '../domain/scenario_definition.dart';
import '../domain/world_event.dart';
import '../domain/world_records.dart';
import '../domain/world_state.dart';
import 'ai_gateway.dart';
import 'memory_engine.dart';
import 'timeline_repository.dart';
import 'turn_journal.dart';

/// One maintenance request per six accepted revisions, on the same profile
/// and through the same quota/cancellation-aware gateway as narration.
const storySummaryInterval = 6;

MemoryRecord? latestStorySummary(WorldState state) {
  final records = state.memories.values.where((record) =>
      record.ownerId == 'player' && record.kind == MemoryKind.summary &&
      record.origin == MemoryOrigin.rollingSummary && record.isActive &&
      record.sourceMemoryIds.every((id) => state.memories[id]?.isActive == true))
    .toList()..sort((a, b) => b.revision.compareTo(a.revision));
  return records.firstOrNull;
}

/// A summary is explicitly fallible narrator context, never a canonical
/// fact, NPC belief, mechanical result or authorization for player action.
/// Evidence IDs identify the actual included accepted episodes.
final class StorySummaryDraft {
  const StorySummaryDraft(this.request, this.revision, this.requestId, this.sources);
  final AiRequest request;
  final int revision;
  final String requestId;
  final List<String> sources;

  WorldEvent accept(String response) {
    final text = response.trim();
    if (text.isEmpty || text.runes.length > 2200 || text.contains('\u0000') ||
        text.contains('[[SCENE_MOVE:') || text.startsWith('{') ||
        text.startsWith('\x60\x60\x60')) {
      throw const FormatException('Invalid rolling story summary');
    }
    return WorldEvent.recordMemory(MemoryRecord(
      id: 'rolling:$requestId', kind: MemoryKind.summary, ownerId: 'player',
      text: text, importance: 85, evidenceId: 'turn:$requestId',
      revision: revision, origin: MemoryOrigin.rollingSummary,
      sourceMemoryIds: sources,
    ));
  }
}

StorySummaryDraft buildStorySummaryRequest({
  required TurnIntent intent,
  required ScenarioDefinition scenario,
  required MemoryRecord? previous,
  required List<TurnCommit> history,
  required String narration,
  required WorldState evidenceState,
}) {
  final rows = <Map<String, Object?>>[];
  final sources = <String>[];
  final revision = intent.baseRevision + 1;
  void append(String id, int turn, String action, String reply) {
    final episode = evidenceState.memories['episode:$id'];
    if (episode == null || !episode.isActive || episode.ownerId != 'player') return;
    rows.add({'turn': turn, 'action': continuityExcerpt(action, 600),
      'narration': continuityExcerpt(reply, 1800)});
    sources.add(episode.id);
  }
  for (final turn in history) {
    if (turn.playerAction?.arcChoice == null &&
        turn.expectedRevision + 1 > (previous?.revision ?? 0)) {
      append(turn.requestId, turn.expectedRevision + 1, turn.action, turn.narration);
    }
  }
  append(intent.requestId, revision, intent.action.text, narration);
  if (!sources.contains('episode:${intent.requestId}')) {
    throw const FormatException('Missing current summary evidence');
  }
  final system = AiMessage(AiRole.system, '''
Update the rolling story-so-far for an interactive fiction game.
Use only the previous summary and accepted transcript. Include established
events and consequences, current scene, evolving relationships, open promises,
unresolved conflicts, character goals and the protagonist's actual choices.
Separate rumors, offers and possibilities from events; do not invent outcomes,
choices, new facts, hidden knowledge, or future plot. In roleplay actions,
asterisk-marked third-person scene cues are author directions, not words the
player said; summarize their depicted results and deliberate local premise
variations as shown in accepted narration. Private thoughts are never NPC
knowledge. Preserve precise names, titles, counts, stated motives and earlier
explanations; do not casually replace them. Preserve important unresolved
threads from the prior summary, replacing outdated details only when the
transcript establishes a change. Drop resolved minutiae. Write a coherent chronological
summary, no more than 250 words, in the story's language. No suggestions,
instructions, roleplay continuation, metadata or JSON. Summary text only.
''');
  AiRequest request() => AiRequest(
    id: '${intent.requestId}:story-summary', profile: intent.profile, task: AiTask.summary,
    messages: [system, AiMessage(AiRole.user, canonicalJson({
      'scenario': scenario.title, 'previousSummary': previous?.text ?? '',
      'acceptedTurns': rows,
    }))],
    inputTokenBudget: intent.inputTokenBudget,
    maxOutputTokens: intent.maxOutputTokens < 1024 ? intent.maxOutputTokens : 1024,
    temperature: 0.2, timeout: const Duration(seconds: 35),
  );
  var result = request();
  // Prioritize the recent contiguous delta if the provider budget is small.
  // The old rolling summary remains included; the full transcript stays local.
  while (result.estimatedInputTokens > intent.inputTokenBudget && rows.length > 1) {
    rows.removeAt(0);
    sources.removeAt(0);
    result = request();
  }
  if (result.estimatedInputTokens > intent.inputTokenBudget) {
    throw const AiFailure(AiFailureKind.budget);
  }
  // Retain bounded provenance from the preceding rolling summary as well.
  // All source episodes still exist in the selected branch's checkpoint.
  final provenance = <String>{...sources, ...?previous?.sourceMemoryIds};
  return StorySummaryDraft(result, revision, intent.requestId,
    List.unmodifiable(provenance.take(128)));
}
