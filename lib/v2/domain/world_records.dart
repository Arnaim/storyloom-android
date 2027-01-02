import 'json_value.dart';
import 'social_models.dart';

String? optionalText(Object? value, String field) =>
    value == null ? null : requireText(value, field);

int percent(Object? value, String field) {
  final result = requireInt(value, field);
  if (result > 100) throw FormatException('$field exceeds 100');
  return result;
}

/// Directional social state. Optional progression metadata preserves older
/// snapshots; managed edges change only through validated social events.
final class RelationshipState {
  RelationshipState({
    required String from,
    required String to,
    required Map<String, int> dimensions,
    this.social,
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
  final SocialProgress? social;
  String get key => canonicalJson([from, to]);

  Map<String, Object?> toJson() => {
    'from': from, 'to': to, 'dimensions': dimensions,
    if (social != null) 'social': social!.toJson(),
  };

  factory RelationshipState.fromJson(Object? value) {
    final json = jsonObject(value);
    return RelationshipState(
      from: requireText(json['from'], 'relationship source'),
      to: requireText(json['to'], 'relationship target'),
      dimensions: jsonObject(json['dimensions']).map(
        (key, value) => MapEntry(key, percent(value, key)),
      ),
      social: json['social'] == null ? null : SocialProgress.fromJson(json['social']),
    );
  }
}

enum KnowledgeOrigin { legacy, authored, witnessed, reported }

/// A belief is scoped to its holder; it is NOT an objective world fact.
/// Optional M5 fields preserve old snapshot bytes. A report must reference
/// the actual source record and speaker; the reducer validates transmission.
final class KnowledgeRecord {
  KnowledgeRecord({
    required String id,
    required String holderId,
    required String claim,
    required String source,
    required int confidence,
    this.origin = KnowledgeOrigin.legacy,
    this.isSecret = false,
    String? sourceKnowledgeId,
    String? speakerId,
  }) : id = requireText(id, 'knowledge ID'),
       holderId = requireText(holderId, 'knowledge holder'),
       claim = requireText(claim, 'knowledge claim'),
       source = requireText(source, 'knowledge source'),
       confidence = percent(confidence, 'knowledge confidence'),
       sourceKnowledgeId = optionalText(sourceKnowledgeId, 'source knowledge'),
       speakerId = optionalText(speakerId, 'speaker') {
    final reported = origin == KnowledgeOrigin.reported;
    if (reported != (this.sourceKnowledgeId != null && this.speakerId != null) ||
        (this.sourceKnowledgeId == null) != (this.speakerId == null) ||
        this.sourceKnowledgeId == this.id || this.speakerId == this.holderId) {
      throw const FormatException('Invalid knowledge provenance');
    }
  }

  final String id;
  final String holderId;
  final String claim;
  final String source;
  final int confidence;
  final KnowledgeOrigin origin;
  final bool isSecret;
  final String? sourceKnowledgeId;
  final String? speakerId;

  Map<String, Object?> toJson() => {
    'id': id, 'holderId': holderId, 'claim': claim,
    'source': source, 'confidence': confidence,
    if (origin != KnowledgeOrigin.legacy) 'origin': origin.name,
    if (isSecret) 'secret': true,
    if (sourceKnowledgeId != null) 'sourceKnowledgeId': sourceKnowledgeId,
    if (speakerId != null) 'speakerId': speakerId,
  };

  factory KnowledgeRecord.fromJson(Object? value) {
    final json = jsonObject(value);
    if (json.containsKey('secret') && json['secret'] is! bool) {
      throw const FormatException('Invalid knowledge visibility');
    }
    return KnowledgeRecord(
      id: requireText(json['id'], 'knowledge ID'),
      holderId: requireText(json['holderId'], 'knowledge holder'),
      claim: requireText(json['claim'], 'knowledge claim'),
      source: requireText(json['source'], 'knowledge source'),
      confidence: percent(json['confidence'], 'confidence'),
      origin: KnowledgeOrigin.values.byName((json['origin'] ?? 'legacy') as String),
      isSecret: json['secret'] as bool? ?? false,
      sourceKnowledgeId: optionalText(json['sourceKnowledgeId'], 'source knowledge'),
      speakerId: optionalText(json['speakerId'], 'speaker'),
    );
  }
}

/// The root identifies a particular claim's propagation chain, not its truth.
/// Two independent witnesses may disagree without rewriting one another.
String knowledgeRoot(KnowledgeRecord record, Map<String, KnowledgeRecord> records) {
  var current = record;
  final visited = <String>{};
  while (current.sourceKnowledgeId != null) {
    if (!visited.add(current.id)) throw const FormatException('Knowledge provenance cycle');
    final parent = records[current.sourceKnowledgeId];
    if (parent == null || parent.holderId != current.speakerId ||
        parent.claim != current.claim || current.confidence > parent.confidence ||
        parent.isSecret != current.isSecret) {
      throw const FormatException('Invalid knowledge report source');
    }
    current = parent;
  }
  return current.id;
}

enum MemoryKind { episodic, semantic, promise, relationship, summary }
enum MemoryStatus { active, archived, resolved, superseded }
enum MemoryOrigin { legacy, playerAction, narration, observation, curated, extractiveSummary, rollingSummary }

/// Memory is evidence with an owner, not global knowledge. Metadata added in
/// M4 is optional in the wire format so M1-M3 snapshots replay byte-for-byte.
/// A subject/value pair is a scoped claim, never an objective world fact.
final class MemoryRecord {
  MemoryRecord({
    required String id,
    required this.kind,
    required String ownerId,
    required String text,
    required int importance,
    required String evidenceId,
    this.revision = 0,
    this.origin = MemoryOrigin.legacy,
    this.status = MemoryStatus.active,
    this.pinned = false,
    Iterable<String> entityIds = const [],
    Iterable<String> sourceMemoryIds = const [],
    String? subjectKey,
    String? claimValue,
    String? supersedesId,
  }) : id = requireText(id, 'memory ID'),
       ownerId = requireText(ownerId, 'memory owner'),
       text = requireText(text, 'memory text'),
       importance = percent(importance, 'memory importance'),
       evidenceId = requireText(evidenceId, 'memory evidence'),
       entityIds = List.unmodifiable(entityIds.toSet().toList()..sort()),
       sourceMemoryIds = List.unmodifiable(sourceMemoryIds.toSet().toList()..sort()),
       subjectKey = optionalText(subjectKey, 'memory subject'),
       claimValue = optionalText(claimValue, 'memory claim'),
       supersedesId = optionalText(supersedesId, 'superseded memory') {
    if (revision < 0 || (subjectKey == null) != (claimValue == null) ||
        this.sourceMemoryIds.contains(this.id) || this.supersedesId == this.id ||
        (this.supersedesId != null &&
          (this.subjectKey == null || origin != MemoryOrigin.curated)) ||
        (kind == MemoryKind.summary && origin == MemoryOrigin.extractiveSummary &&
          this.sourceMemoryIds.isEmpty) ||
        (origin == MemoryOrigin.rollingSummary &&
          (kind != MemoryKind.summary || ownerId != 'player' || pinned ||
           this.sourceMemoryIds.isEmpty || text.runes.length > 2200)) ||
        (this.sourceMemoryIds.isNotEmpty && kind != MemoryKind.summary) ||
        (status == MemoryStatus.resolved && kind != MemoryKind.promise) ||
        (status == MemoryStatus.archived && pinned)) {
      throw const FormatException('Invalid memory metadata');
    }
    for (final entity in this.entityIds) {
      requireText(entity, 'memory entity');
    }
    for (final source in this.sourceMemoryIds) {
      requireText(source, 'summary source');
    }
  }

  final String id;
  final MemoryKind kind;
  final String ownerId;
  final String text;
  final int importance;
  final String evidenceId;
  final int revision;
  final MemoryOrigin origin;
  final MemoryStatus status;
  final bool pinned;
  final List<String> entityIds;
  final List<String> sourceMemoryIds;
  final String? subjectKey;
  final String? claimValue;
  final String? supersedesId;

  bool get isActive => status == MemoryStatus.active;

  MemoryRecord withStatus(MemoryStatus next) => MemoryRecord(
    id: id, kind: kind, ownerId: ownerId, text: text, importance: importance,
    evidenceId: evidenceId, revision: revision, origin: origin, status: next,
    pinned: pinned, entityIds: entityIds, sourceMemoryIds: sourceMemoryIds,
    subjectKey: subjectKey, claimValue: claimValue, supersedesId: supersedesId,
  );

  Map<String, Object?> toJson() => {
    'id': id, 'kind': kind.name, 'ownerId': ownerId, 'text': text,
    'importance': importance, 'evidenceId': evidenceId,
    if (revision != 0) 'revision': revision,
    if (origin != MemoryOrigin.legacy) 'origin': origin.name,
    if (status != MemoryStatus.active) 'status': status.name,
    if (pinned) 'pinned': true,
    if (entityIds.isNotEmpty) 'entityIds': entityIds,
    if (sourceMemoryIds.isNotEmpty) 'sourceMemoryIds': sourceMemoryIds,
    if (subjectKey != null) 'subjectKey': subjectKey,
    if (claimValue != null) 'claimValue': claimValue,
    if (supersedesId != null) 'supersedesId': supersedesId,
  };

  factory MemoryRecord.fromJson(Object? value) {
    final json = jsonObject(value);
    if (json.containsKey('pinned') && json['pinned'] is! bool) {
      throw const FormatException('Invalid memory pin');
    }
    return MemoryRecord(
      id: requireText(json['id'], 'memory ID'),
      kind: MemoryKind.values.byName(requireText(json['kind'], 'memory kind')),
      ownerId: requireText(json['ownerId'], 'memory owner'),
      text: requireText(json['text'], 'memory text'),
      importance: percent(json['importance'], 'memory importance'),
      evidenceId: requireText(json['evidenceId'], 'memory evidence'),
      revision: requireInt(json['revision'] ?? 0, 'memory revision'),
      origin: MemoryOrigin.values.byName((json['origin'] ?? 'legacy') as String),
      status: MemoryStatus.values.byName((json['status'] ?? 'active') as String),
      pinned: json['pinned'] as bool? ?? false,
      entityIds: requireList(json['entityIds'] ?? const [], 'memory entities')
          .map((e) => requireText(e, 'memory entity')),
      sourceMemoryIds: requireList(json['sourceMemoryIds'] ?? const [], 'summary sources')
          .map((e) => requireText(e, 'summary source')),
      subjectKey: optionalText(json['subjectKey'], 'memory subject'),
      claimValue: optionalText(json['claimValue'], 'memory claim'),
      supersedesId: optionalText(json['supersedesId'], 'superseded memory'),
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
