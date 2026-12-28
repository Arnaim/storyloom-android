import 'json_value.dart';

String? optionalText(Object? value, String field) =>
    value == null ? null : requireText(value, field);

int percent(Object? value, String field) {
  final result = requireInt(value, field);
  if (result > 100) throw FormatException('$field exceeds 100');
  return result;
}

/// Directional social state. The relationship engine will decide changes
/// from evidence in M6; this layer only validates and persists the values.
final class RelationshipState {
  RelationshipState({
    required String from,
    required String to,
    required Map<String, int> dimensions,
  }) : from = requireText(from, 'relationship source'),
       to = requireText(to, 'relationship target'),
       dimensions = Map.unmodifiable(dimensions) {
    if (from == to || dimensions.isEmpty) {
      throw const FormatException('Invalid relationship edge');
    }
    for (final entry in dimensions.entries) {
      requireText(entry.key, 'relationship dimension');
      percent(entry.value, 'relationship dimension');
    }
  }

  final String from;
  final String to;
  final Map<String, int> dimensions;
  String get key => canonicalJson([from, to]);

  Map<String, Object?> toJson() => {
    'from': from, 'to': to, 'dimensions': dimensions,
  };

  factory RelationshipState.fromJson(Object? value) {
    final json = jsonObject(value);
    return RelationshipState(
      from: requireText(json['from'], 'relationship source'),
      to: requireText(json['to'], 'relationship target'),
      dimensions: jsonObject(json['dimensions']).map(
        (key, value) => MapEntry(key, percent(value, key)),
      ),
    );
  }
}

/// A belief is scoped to its holder; it is NOT an objective world fact.
final class KnowledgeRecord {
  KnowledgeRecord({
    required String id,
    required String holderId,
    required String claim,
    required String source,
    required int confidence,
  }) : id = requireText(id, 'knowledge ID'),
       holderId = requireText(holderId, 'knowledge holder'),
       claim = requireText(claim, 'knowledge claim'),
       source = requireText(source, 'knowledge source'),
       confidence = percent(confidence, 'knowledge confidence');

  final String id;
  final String holderId;
  final String claim;
  final String source;
  final int confidence;

  Map<String, Object?> toJson() => {
    'id': id, 'holderId': holderId, 'claim': claim,
    'source': source, 'confidence': confidence,
  };

  factory KnowledgeRecord.fromJson(Object? value) {
    final json = jsonObject(value);
    return KnowledgeRecord(
      id: requireText(json['id'], 'knowledge ID'),
      holderId: requireText(json['holderId'], 'knowledge holder'),
      claim: requireText(json['claim'], 'knowledge claim'),
      source: requireText(json['source'], 'knowledge source'),
      confidence: percent(json['confidence'], 'confidence'),
    );
  }
}

enum MemoryKind { episodic, semantic, promise, relationship, summary }

final class MemoryRecord {
  MemoryRecord({
    required String id,
    required this.kind,
    required String ownerId,
    required String text,
    required int importance,
    required String evidenceId,
  }) : id = requireText(id, 'memory ID'),
       ownerId = requireText(ownerId, 'memory owner'),
       text = requireText(text, 'memory text'),
       importance = percent(importance, 'memory importance'),
       evidenceId = requireText(evidenceId, 'memory evidence');

  final String id;
  final MemoryKind kind;
  final String ownerId;
  final String text;
  final int importance;
  final String evidenceId;

  Map<String, Object?> toJson() => {
    'id': id, 'kind': kind.name, 'ownerId': ownerId, 'text': text,
    'importance': importance, 'evidenceId': evidenceId,
  };

  factory MemoryRecord.fromJson(Object? value) {
    final json = jsonObject(value);
    return MemoryRecord(
      id: requireText(json['id'], 'memory ID'),
      kind: MemoryKind.values.byName(requireText(json['kind'], 'memory kind')),
      ownerId: requireText(json['ownerId'], 'memory owner'),
      text: requireText(json['text'], 'memory text'),
      importance: percent(json['importance'], 'memory importance'),
      evidenceId: requireText(json['evidenceId'], 'memory evidence'),
    );
  }
}

final class ScheduledWorldEvent {
  ScheduledWorldEvent({
    required String id,
    required int dueMinute,
    required String kind,
    required Map<String, Object?> payload,
  }) : id = requireText(id, 'scheduled event ID'),
       dueMinute = requireInt(dueMinute, 'due minute'),
       kind = requireText(kind, 'scheduled kind'),
       payload = jsonObject(payload);

  final String id;
  final int dueMinute;
  final String kind;
  final Map<String, Object?> payload;

  Map<String, Object?> toJson() => {
    'id': id, 'dueMinute': dueMinute, 'kind': kind, 'payload': payload,
  };

  factory ScheduledWorldEvent.fromJson(Object? value) {
    final json = jsonObject(value);
    return ScheduledWorldEvent(
      id: requireText(json['id'], 'scheduled event ID'),
      dueMinute: requireInt(json['dueMinute'], 'due minute'),
      kind: requireText(json['kind'], 'scheduled kind'),
      payload: jsonObject(json['payload']),
    );
  }
}
