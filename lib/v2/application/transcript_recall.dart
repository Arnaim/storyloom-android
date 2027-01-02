import '../domain/memory_index.dart';
import 'timeline_repository.dart';

/// Optional local search port. Only accepted turns on the selected
/// conversation ancestry at or before the checkpoint are eligible.
abstract interface class TranscriptRecallIndex {
  Future<List<TranscriptRecallHit>> recallTranscript(String timelineId, {
    required int throughRevision, required List<String> terms,
  });
}

final class TranscriptRecallHit {
  const TranscriptRecallHit({
    required this.requestId, required this.revision,
    required this.actionExcerpt, required this.narrationExcerpt,
    required this.score, this.actionKind, this.isRoleplay = false,
  });
  final String requestId;
  final int revision;
  final String actionExcerpt;
  final String narrationExcerpt;
  final int score;
  final String? actionKind;
  final bool isRoleplay;

  Map<String, Object?> toJson() => {
    'turn': revision, 'evidence': 'turn:$requestId',
    if (actionKind != null) 'actionKind': actionKind,
    if (isRoleplay) 'roleplay': true,
    if (actionExcerpt.isNotEmpty) 'playerInputExcerpt': actionExcerpt,
    if (narrationExcerpt.isNotEmpty) 'narrationExcerpt': narrationExcerpt,
  };
}

const _generic = {
  'what', 'when', 'where', 'which', 'who', 'why', 'how', 'could', 'would',
  'should', 'can', 'tell', 'please', 'know', 'remember', 'about', 'there',
  'here', 'look', 'think', 'want', 'need', 'just', 'more', 'some', 'have',
  'did', 'does', 'will', 'still', 'again', 'happened', 'like', 'say', 'said',
};

/// Bounded lexical query; no embeddings or additional AI requests.
List<String> transcriptRecallTerms(String query) {
  final terms = memoryTerms(query).where((term) =>
    term.runes.length >= 3 && !_generic.contains(term)).toList()
    ..sort((a, b) {
      final length = b.runes.length.compareTo(a.runes.length);
      return length != 0 ? length : a.compareTo(b);
    });
  return List.unmodifiable(terms.take(8));
}

RegExp _termPattern(String term) => RegExp(
  r'(^|[^\p{L}\p{N}\p{M}])' + RegExp.escape(term) +
      r'(?=$|[^\p{L}\p{N}\p{M}])',
  unicode: true, caseSensitive: false,
);

/// Return actual text surrounding a matched term, not a generated summary.
String _window(String text, List<RegExp> patterns, int limit) {
  if (text.isEmpty) return '';
  final points = text.runes.toList(growable: false);
  if (points.length <= limit) return text;
  for (final pattern in patterns) {
    final match = pattern.firstMatch(text);
    if (match == null) continue;
    final center = text.substring(0, match.start).runes.length;
    final start = (center - limit ~/ 3).clamp(0, points.length - limit).toInt();
    final end = start + limit;
    return '${start > 0 ? '[...] ' : ''}'
        '${String.fromCharCodes(points.skip(start).take(limit))}'
        '${end < points.length ? ' [...]' : ''}';
  }
  return '${String.fromCharCodes(points.take(limit))} [...]';
}

/// SQL is only a candidate filter. Match accepted text, not event JSON,
/// private state, request identifiers or metadata.
List<TranscriptRecallHit> rankTranscriptRecall(
    Iterable<TurnCommit> turns, List<String> terms, {int limit = 6}) {
  if (terms.isEmpty || limit < 1) return const [];
  final patterns = terms.map(_termPattern).toList();
  final result = <TranscriptRecallHit>[];
  final seen = <String>{};
  for (final turn in turns) {
    if (!seen.add(turn.requestId) || turn.playerAction?.arcChoice != null) continue;
    final matches = patterns.where((pattern) =>
      pattern.hasMatch(turn.action) || pattern.hasMatch(turn.narration)).toList();
    if (matches.isEmpty) continue;
    result.add(TranscriptRecallHit(
      requestId: turn.requestId, revision: turn.expectedRevision + 1,
      actionExcerpt: _window(turn.action, matches, 240),
      narrationExcerpt: _window(turn.narration, matches, 480),
      score: matches.length, actionKind: turn.playerAction?.kind.name,
      isRoleplay: turn.playerAction?.isRoleplay ?? false,
    ));
  }
  result.sort((a, b) {
    final relevance = b.score.compareTo(a.score);
    return relevance != 0 ? relevance : b.revision.compareTo(a.revision);
  });
  return List.unmodifiable(result.take(limit));
}
