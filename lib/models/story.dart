import 'character.dart';
import 'relationship.dart';

/// A story message. `role`: user | assistant | system.
/// `kind`: action | narration | system_event | loot | location | relationship | quest.
class StoryMessage {
  StoryMessage({
    this.id = 0,
    required this.storyId,
    required this.seq,
    required this.role,
    this.kind = 'narration',
    this.speaker = '',
    this.content = '',
    this.variants = const [],
    this.activeVariant = 0,
    this.suggestions = const [],
    this.meta = const {},
  });

  final int id;
  final int storyId;
  final int seq;
  final String role;
  final String kind;
  final String speaker;
  final String content;
  final List<String> variants;
  final int activeVariant;
  final List<String> suggestions;
  final Map<String, dynamic> meta;

  bool get isUser => role == 'user';
  bool get isSystem => role == 'system';

  /// Legacy relationship cards are replaced by silent meters. Keep saved
  /// history intact for sequence and checkpoint compatibility.
  static bool isRelationshipNoticeText(String text) => RegExp(
    r'\btrust\s+(?:(?:has|had)\s+)?(?:increased|decreased)\b',
    caseSensitive: false,
  ).hasMatch(text);

  bool get isRelationshipNotice => isSystem &&
      (kind == 'relationship' || isRelationshipNoticeText(content));

  /// True when this user message is a physical/narrated action (*like this*)
  /// rather than spoken dialogue.
  bool get isUserAction =>
      isUser && (kind == 'action' || isActionSyntax(content));

  /// Input wrapped in asterisks (*i gazed at her*) is a narrated action.
  static bool isActionSyntax(String text) {
    final t = text.trim();
    return t.length >= 3 && t.startsWith('*') && t.endsWith('*');
  }

  /// Strips the * wrapping from action-syntax input for display/prompt use.
  static String stripActionSyntax(String text) {
    var t = text.trim();
    if (t.length >= 3 && t.startsWith('*') && t.endsWith('*')) {
      t = t.substring(1, t.length - 1).trim();
    }
    return t;
  }

  String get activeContent {
    if (variants.isEmpty) return content;
    final idx = activeVariant.clamp(0, variants.length - 1);
    return variants[idx];
  }

  String get kindLabel {
    switch (kind) {
      case 'location':
        return 'LOCATION';
      case 'loot':
        return 'ITEM';
      case 'relationship':
        return 'RELATIONSHIP';
      case 'quest':
        return 'QUEST';
      case 'system_event':
        return 'EVENT';
      default:
        return kind.toUpperCase().replaceAll('_', ' ');
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'story_id': storyId,
        'seq': seq,
        'role': role,
        'kind': kind,
        'speaker': speaker,
        'content': content,
        'variants': variants,
        'active_variant': activeVariant,
        'suggestions': suggestions,
        'meta': meta,
      };

  factory StoryMessage.fromJson(Map<String, dynamic> j) => StoryMessage(
        id: (j['id'] as num?)?.toInt() ?? 0,
        storyId: (j['story_id'] as num?)?.toInt() ?? 0,
        seq: (j['seq'] as num?)?.toInt() ?? 0,
        role: (j['role'] as String?) ?? 'assistant',
        kind: (j['kind'] as String?) ?? 'narration',
        speaker: (j['speaker'] as String?) ?? '',
        content: (j['content'] as String?) ?? '',
        variants: (j['variants'] as List?)?.whereType<String>().toList() ?? const [],
        activeVariant: (j['active_variant'] as num?)?.toInt() ?? 0,
        suggestions: (j['suggestions'] as List?)?.whereType<String>().toList() ?? const [],
        meta: Map<String, dynamic>.from(j['meta'] as Map? ?? const {}),
      );
}

/// Story-level metadata (world state lives in [Story.currentState]).
class Story {
  Story({
    this.id = 0,
    required this.title,
    required this.scenarioId,
    this.character,
    this.status = 'active',
    this.turnCount = 0,
    this.lastMessageSeq = 0,
    this.currentState = const {},
    this.createdAt = 0,
    this.updatedAt = 0,
    this.lastPlayedAt = 0,
    this.coverArt,
    this.backgroundArt,
    this.scenarioTitle,
    this.scenarioData,
  });

  final int id;
  final String title;
  final int scenarioId;
  final Character? character;
  final String status;
  final int turnCount;
  final int lastMessageSeq;
  final Map<String, dynamic> currentState;
  final int createdAt;
  final int updatedAt;
  final int lastPlayedAt;
  final String? coverArt;
  final String? backgroundArt;
  final String? scenarioTitle;
  final Map<String, dynamic>? scenarioData;

  Story copyWith({
    String? title,
    String? status,
    int? turnCount,
    int? lastMessageSeq,
    Map<String, dynamic>? currentState,
    int? updatedAt,
    int? lastPlayedAt,
    String? coverArt,
    String? backgroundArt,
    String? scenarioTitle,
    Map<String, dynamic>? scenarioData,
  }) =>
      Story(
        id: id,
        title: title ?? this.title,
        scenarioId: scenarioId,
        character: character,
        status: status ?? this.status,
        turnCount: turnCount ?? this.turnCount,
        lastMessageSeq: lastMessageSeq ?? this.lastMessageSeq,
        currentState: currentState ?? this.currentState,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
        coverArt: coverArt ?? this.coverArt,
        backgroundArt: backgroundArt ?? this.backgroundArt,
        scenarioTitle: scenarioTitle ?? this.scenarioTitle,
        scenarioData: scenarioData ?? this.scenarioData,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'scenario_id': scenarioId,
        'character': character?.toJson() ?? {},
        'status': status,
        'turn_count': turnCount,
        'last_message_seq': lastMessageSeq,
        'current_state': currentState,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'last_played_at': lastPlayedAt,
        'cover_art': coverArt,
        'background_art': backgroundArt,
        'scenario_title': scenarioTitle,
        'scenario_data': scenarioData,
      };

  factory Story.fromJson(Map<String, dynamic> j) => Story(
        id: (j['id'] as num?)?.toInt() ?? 0,
        title: (j['title'] as String?) ?? '',
        scenarioId: (j['scenario_id'] as num?)?.toInt() ?? 0,
        character: Character.fromJson(
            (j['character'] as Map?)?.cast<String, dynamic>() ?? const {}),
        status: (j['status'] as String?) ?? 'active',
        turnCount: (j['turn_count'] as num?)?.toInt() ?? 0,
        lastMessageSeq: (j['last_message_seq'] as num?)?.toInt() ?? 0,
        currentState: Map<String, dynamic>.from(j['current_state'] as Map? ?? const {}),
        createdAt: (j['created_at'] as num?)?.toInt() ?? 0,
        updatedAt: (j['updated_at'] as num?)?.toInt() ?? 0,
        lastPlayedAt: (j['last_played_at'] as num?)?.toInt() ?? 0,
        coverArt: j['cover_art'] as String?,
        backgroundArt: j['background_art'] as String?,
        scenarioTitle: j['scenario_title'] as String?,
        scenarioData: j['scenario_data'] is Map
            ? Map<String, dynamic>.from(j['scenario_data'] as Map)
            : null,
      );
}

class StoryNPC {
  StoryNPC({
    this.id = 0,
    required this.storyId,
    required this.name,
    this.details = const {},
    this.relationshipValue = 0,
    this.emotionalState = '',
    this.status = 'alive',
    this.location = '',
    this.image,
  });

  final int id;
  final int storyId;
  final String name;
  final Map<String, dynamic> details;
  final double relationshipValue;
  final String emotionalState;
  final String status;
  final String location;
  final String? image;

  RelationshipProgress relationshipProgress({bool arcanum = false}) =>
      RelationshipProgress.fromDetails(
        trust: relationshipValue,
        romanceEligible: RelationshipProgress.eligibleFor(details,
            arcanumName: arcanum ? name : null),
        details: details,
      );

  String get relationshipLabel {
    final v = relationshipValue;
    if (v >= 60) return 'devoted ally';
    if (v >= 25) return 'friendly';
    if (v > -25) return 'neutral';
    if (v > -60) return 'wary / distrustful';
    return 'hostile';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'story_id': storyId,
        'name': name,
        'details': details,
        'relationship_value': relationshipValue,
        'emotional_state': emotionalState,
        'status': status,
        'location': location,
        'image': image,
      };

  factory StoryNPC.fromJson(Map<String, dynamic> j) => StoryNPC(
        id: (j['id'] as num?)?.toInt() ?? 0,
        storyId: (j['story_id'] as num?)?.toInt() ?? 0,
        name: (j['name'] as String?) ?? '',
        details: Map<String, dynamic>.from(j['details'] as Map? ?? const {}),
        relationshipValue: (j['relationship_value'] as num?)?.toDouble() ?? 0,
        emotionalState: (j['emotional_state'] as String?) ?? '',
        status: (j['status'] as String?) ?? 'alive',
        location: (j['location'] as String?) ?? '',
        image: (j['image'] as String?),
      );
}

class Quest {
  Quest({
    this.id = 0,
    required this.storyId,
    required this.title,
    this.description = '',
    this.status = 'active',
    this.createdSeq = 0,
  });

  final int id;
  final int storyId;
  final String title;
  final String description;
  final String status;
  final int createdSeq;

  Map<String, dynamic> toJson() => {
        'id': id,
        'story_id': storyId,
        'title': title,
        'description': description,
        'status': status,
        'created_seq': createdSeq,
      };

  factory Quest.fromJson(Map<String, dynamic> j) => Quest(
        id: (j['id'] as num?)?.toInt() ?? 0,
        storyId: (j['story_id'] as num?)?.toInt() ?? 0,
        title: (j['title'] as String?) ?? '',
        description: (j['description'] as String?) ?? '',
        status: (j['status'] as String?) ?? 'active',
        createdSeq: (j['created_seq'] as num?)?.toInt() ?? 0,
      );
}

class InventoryItem {
  InventoryItem({
    this.id = 0,
    required this.storyId,
    required this.name,
    this.description = '',
    this.quantity = 1,
  });

  final int id;
  final int storyId;
  final String name;
  final String description;
  final int quantity;

  Map<String, dynamic> toJson() => {
        'id': id,
        'story_id': storyId,
        'name': name,
        'description': description,
        'quantity': quantity,
      };

  factory InventoryItem.fromJson(Map<String, dynamic> j) => InventoryItem(
        id: (j['id'] as num?)?.toInt() ?? 0,
        storyId: (j['story_id'] as num?)?.toInt() ?? 0,
        name: (j['name'] as String?) ?? '',
        description: (j['description'] as String?) ?? '',
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
      );
}

class Memory {
  Memory({
    this.id = 0,
    required this.storyId,
    this.kind = 'fact',
    required this.text,
    this.importance = 0.5,
    this.active = true,
    this.createdSeq = 0,
  });

  final int id;
  final int storyId;
  final String kind; // summary | fact
  final String text;
  final double importance;
  final bool active;
  final int createdSeq;

  Map<String, dynamic> toJson() => {
        'id': id,
        'story_id': storyId,
        'kind': kind,
        'text': text,
        'importance': importance,
        'active': active ? 1 : 0,
        'created_seq': createdSeq,
      };

  factory Memory.fromJson(Map<String, dynamic> j) => Memory(
        id: (j['id'] as num?)?.toInt() ?? 0,
        storyId: (j['story_id'] as num?)?.toInt() ?? 0,
        kind: (j['kind'] as String?) ?? 'fact',
        text: (j['text'] as String?) ?? '',
        importance: (j['importance'] as num?)?.toDouble() ?? 0.5,
        active: (j['active'] == 1 || j['active'] == true),
        createdSeq: (j['created_seq'] as num?)?.toInt() ?? 0,
      );
}

/// Per-NPC memory — what a specific character remembers about the player.
class NPCMemory {
  NPCMemory({
    this.id = 0,
    required this.storyId,
    required this.npcName,
    required this.fact,
    this.importance = 0.5,
    this.active = true,
    this.createdSeq = 0,
  });

  final int id;
  final int storyId;
  final String npcName;
  final String fact;
  final double importance;
  final bool active;
  final int createdSeq;

  Map<String, dynamic> toJson() => {
        'id': id,
        'story_id': storyId,
        'npc_name': npcName,
        'fact': fact,
        'importance': importance,
        'active': active ? 1 : 0,
        'created_seq': createdSeq,
      };

  factory NPCMemory.fromJson(Map<String, dynamic> j) => NPCMemory(
        id: (j['id'] as num?)?.toInt() ?? 0,
        storyId: (j['story_id'] as num?)?.toInt() ?? 0,
        npcName: (j['npc_name'] as String?) ?? '',
        fact: (j['fact'] as String?) ?? '',
        importance: (j['importance'] as num?)?.toDouble() ?? 0.5,
        active: (j['active'] == 1 || j['active'] == true),
        createdSeq: (j['created_seq'] as num?)?.toInt() ?? 0,
      );
}