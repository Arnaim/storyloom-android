import '../domain/memory_index.dart';
import '../domain/scenario_definition.dart';
import '../domain/world_state.dart';
import 'memory_engine.dart';
import 'transcript_recall.dart';

/// Read only explicit authored public setting descriptions. Never serialize
/// a location's raw source, future events, private NPC lore or hidden state.
/// Entries are narrator constraints, not evidence that any actor knows them.
List<Map<String, Object?>> sceneLore(ScenarioDefinition scenario, WorldState state,
    String query, {String? requestedLocationId}) {
  final result = <Map<String, Object?>>[];
  final current = state.actorLocations['player'];
  for (final location in scenario.locations) {
    final here = location.id == current;
    final requested = location.id == requestedLocationId;
    if (!here && !requested) continue;
    final description = location.source['description'];
    if (description is! String || description.trim().isEmpty) continue;
    result.add({
      'kind': 'location', 'name': location.name, 'locationId': location.id,
      'scope': here ? 'currentScene' : 'requestedDestination',
      'text': continuityExcerpt(description, 360),
    });
  }
  final terms = transcriptRecallTerms(query).toSet();
  if (terms.isEmpty) return List.unmodifiable(result);
  final passages = <({String text, String section, int score, int order})>[];
  for (final section in ['world_description', 'premise']) {
    final source = scenario.source[section];
    if (source is! String) continue;
    var order = 0;
    for (final match in RegExp(r'[^.!?]+(?:[.!?]+|$)').allMatches(source)) {
      final passage = match.group(0)!.trim();
      final score = memoryTerms(passage).intersection(terms).length;
      if (score > 0) {
        passages.add((text: passage, section: section, score: score, order: order));
      }
      order++;
    }
  }
  passages.sort((a, b) {
    final rank = b.score.compareTo(a.score);
    if (rank != 0) return rank;
    final section = a.section.compareTo(b.section);
    return section != 0 ? section : a.order.compareTo(b.order);
  });
  final seen = <String>{};
  for (final passage in passages) {
    if (!seen.add(passage.text)) continue;
    result.add({'kind': 'setting', 'source': passage.section,
      'text': continuityExcerpt(passage.text, 320)});
    if (seen.length >= 2) break;
  }
  return List.unmodifiable(result);
}
