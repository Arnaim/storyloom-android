import 'world_records.dart';
import 'world_state.dart';

const _stopWords = {
  'a', 'an', 'the', 'and', 'or', 'to', 'of', 'in', 'is', 'it', 'on', 'at',
  'for', 'from', 'with', 'that', 'this', 'was', 'were', 'be', 'are', 'as',
  'i', 'you', 'he', 'she', 'we', 'they', 'my', 'your', 'their', 'me', 'his',
  'her', 'our', 'then', 'said', 'action', 'narration', 'excerpt',
};

final _wordPattern = RegExp(r'[\p{L}\p{N}\p{M}]+', unicode: true);
final _cjkPattern = RegExp(r'[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af]', unicode: true);

/// Unicode word retrieval, with small CJK bigrams for unspaced scripts.
/// This is lexical search, not an embedding model or semantic guarantee.
Set<String> memoryTerms(String text) {
  final result = <String>{};
  for (final match in _wordPattern.allMatches(text.toLowerCase())) {
    final word = match.group(0)!;
    if (!_stopWords.contains(word) && word.runes.take(97).length <= 96) {
      result.add(word);
      if (result.length >= 256) return result;
    }
    if (_cjkPattern.hasMatch(word)) {
      int? previous;
      for (final rune in word.runes) {
        if (previous != null) {
          result.add(String.fromCharCodes([previous, rune]));
          if (result.length >= 256) return result;
        }
        previous = rune;
      }
    }
  }
  return result;
}

String normalizedClaim(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

final class MemoryConflict {
  MemoryConflict({required this.subject, required Iterable<MemoryRecord> records})
      : records = List.unmodifiable(records);
  final String subject;
  final List<MemoryRecord> records;
}

final class MemoryHit {
  const MemoryHit(this.record, this.score, {required this.relevant, required this.conflicted});
  final MemoryRecord record;
  final int score;
  final bool relevant;
  final bool conflicted;
  bool get requiredInContext => record.pinned;
}

/// Immutable index derived exclusively from one selected timeline checkpoint
/// and one actor's visible records. Inverted term/entity postings are built
/// locally; no provider, vector API, shared cache or global database access.
/// The authoritative records are the event-sourced WorldState, not this index.
final class MemoryIndex {
  MemoryIndex(WorldState state, {required this.ownerId}) {
    if (!state.hasActor(ownerId)) throw const FormatException('Unknown memory owner');
    for (final record in state.memories.values) {
      if (record.ownerId != ownerId || !record.isActive) continue;
      // A summary never resurrects a corrected, resolved or archived source.
      if (record.sourceMemoryIds.any((id) {
        final source = state.memories[id];
        return source == null || source.ownerId != ownerId || !source.isActive;
      })) {
        continue;
      }
      _records[record.id] = record;
      for (final term in memoryTerms([
        record.text, record.subjectKey ?? '', record.claimValue ?? '',
      ].join(' '))) {
        (_terms[term] ??= {}).add(record.id);
      }
      for (final entity in record.entityIds) {
        (_entities[entity] ??= {}).add(record.id);
      }
      final subject = record.subjectKey;
      if (subject != null && record.claimValue != null) {
        (_claims[normalizedClaim(subject)] ??= []).add(record);
      }
    }
  }

  final String ownerId;
  final Map<String, MemoryRecord> _records = {};
  final Map<String, Set<String>> _terms = {};
  final Map<String, Set<String>> _entities = {};
  final Map<String, List<MemoryRecord>> _claims = {};

  List<MemoryConflict> conflicts() {
    final result = <MemoryConflict>[];
    final subjects = _claims.keys.toList()..sort();
    for (final subject in subjects) {
      final records = _claims[subject]!;
      if (records.map((r) => normalizedClaim(r.claimValue!)).toSet().length < 2) continue;
      final ordered = records.toList()..sort((a, b) => a.id.compareTo(b.id));
      result.add(MemoryConflict(subject: subject, records: ordered));
    }
    return List.unmodifiable(result);
  }

  /// Salience is intentionally weaker than a relevant rare-term/entity match.
  /// Old memories are never evicted merely because newer records exist.
  List<MemoryHit> rank({
    required String query,
    String priorityQuery = '',
    required int revision,
    Iterable<String> entities = const [],
    int recentEpisodeFloor = -1,
    int limit = 32,
  }) {
    if (revision < 0 || limit < 1) throw const FormatException('Invalid retrieval limits');
    final relevance = <String, int>{};
    // The current explicit action should not be drowned out by a long
    // recent narration. Count each term once, with greater weight for intent.
    final priorityTerms = memoryTerms(priorityQuery);
    for (final term in {...priorityTerms, ...memoryTerms(query)}) {
      final posting = _terms[term];
      if (posting == null) continue;
      final weight = (45 + (600 ~/ (posting.length + 1))) *
          (priorityTerms.contains(term) ? 4 : 1);
      for (final id in posting) {
        relevance.update(id, (score) => score + weight, ifAbsent: () => weight);
      }
    }
    for (final entity in entities.toSet()) {
      for (final id in _entities[entity] ?? const <String>{}) {
        relevance.update(id, (score) => score + 160, ifAbsent: () => 160);
      }
    }

    final conflictedIds = conflicts().expand((c) => c.records.map((r) => r.id)).toSet();
    final hits = <MemoryHit>[];
    for (final record in _records.values) {
      if (record.revision > revision) continue;
      if (!record.pinned && record.kind == MemoryKind.episodic &&
          record.revision >= recentEpisodeFloor && recentEpisodeFloor >= 0) {
        continue;
      }
      final match = relevance[record.id] ?? 0;
      final age = revision - record.revision;
      final recency = age < 24 ? 24 - age : 0;
      final obligation = record.kind == MemoryKind.promise ? 95 : 0;
      final score = match + record.importance + recency + obligation;
      // A weak, unrelated old episode should not crowd the prompt.
      if (!record.pinned && match == 0 && obligation == 0 &&
          record.importance < 65 && age > 8) {
        continue;
      }
      hits.add(MemoryHit(record, score, relevant: match > 0,
        conflicted: conflictedIds.contains(record.id)));
    }
    hits.sort((a, b) {
      if (a.requiredInContext != b.requiredInContext) return a.requiredInContext ? -1 : 1;
      final score = b.score.compareTo(a.score);
      if (score != 0) return score;
      final age = b.record.revision.compareTo(a.record.revision);
      return age != 0 ? age : a.record.id.compareTo(b.record.id);
    });
    // Never drop pinned records due to the candidate-count cap. Prompt
    // assembly must fit them or explicitly report an insufficient budget.
    final requiredCount = hits.where((h) => h.requiredInContext).length;
    return List.unmodifiable(hits.take(limit < requiredCount ? requiredCount : limit));
  }
}
