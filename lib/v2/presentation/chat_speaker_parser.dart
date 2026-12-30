import '../domain/world_state.dart';
import '../domain/scenario_definition.dart';

/// Display-only segmentation. Original narration stays intact in the ledger.
final class ChatSpeakerSegment {
  const ChatSpeakerSegment(this.text, {this.actorId});
  final String text;
  final String? actorId;
}

/// Accept explicit quoted dialogue with a unique authored name or short name.
/// Unlabelled, ambiguous or unknown text remains ordinary prose.
List<ChatSpeakerSegment> parseChatSpeakers(String text, Map<String, String> names) {
  final byName = <String, List<String>>{};
  for (final entry in names.entries) {
    if (entry.key == 'player') continue;
    final full = entry.value.trim().toLowerCase();
    final first = full.split(RegExp(r'\s+')).first;
    final aliases = <String>{
      full,
      if (RegExp(r'^[a-z][a-z-]{2,}
  }
  final pattern = RegExp(r'^\s*(?:\*\*)?([^:\n]{1,160}?)(?:\*\*)?:\s*(?:\*\*)?\s*(["“].*)$');
  final result = <ChatSpeakerSegment>[];
  final pending = <String>[];
  void flush() {
    if (pending.isEmpty) return;
    final body = pending.join('\n').trim();
    if (body.isNotEmpty) result.add(ChatSpeakerSegment(body));
    pending.clear();
  }
  for (final line in text.split('\n')) {
    final match = pattern.firstMatch(line);
    final ids = match == null ? null : byName[match.group(1)!.trim().toLowerCase()];
    if (ids == null || ids.length != 1 || match == null) {
      pending.add(line);
      continue;
    }
    final dialogue = match.group(2)!.trim();
    if (!(dialogue.endsWith('"') || dialogue.endsWith('”'))) {
      pending.add(line);
      continue;
    }
    flush();
    result.add(ChatSpeakerSegment(dialogue, actorId: ids.single));
  }
  flush();
  return result.every((segment) => segment.actorId == null)
      ? [ChatSpeakerSegment(text)] : result;
}

bool isConfirmedChatSpeaker(String actorId, WorldState state) {
  if (actorId == 'player' || !state.actorLocations.containsKey(actorId)) return false;
  final location = state.actorLocations['player'];
  if (location != null) return state.actorLocations[actorId] == location;
  return state.mode == ExperienceMode.character && state.actorLocations.length == 2 &&
      state.actorLocations[actorId] == null;
}
).hasMatch(first) &&
          !const {'the', 'lady', 'lord', 'prince', 'princess', 'chancellor',
            'captain', 'doctor', 'archivist', 'professor', 'sir'}.contains(first)) first,
      for (final nickname in RegExp(r'"([^"]+)"').allMatches(full))
        nickname.group(1)!,
    };
    for (final alias in aliases) {
      byName.putIfAbsent(alias, () => []).add(entry.key);
    }
  }
  final pattern = RegExp(r'^\s*(?:\*\*)?([^:\n]{1,160}?)(?:\*\*)?:\s*(?:\*\*)?\s*(["“].*)$');
  final result = <ChatSpeakerSegment>[];
  final pending = <String>[];
  void flush() {
    if (pending.isEmpty) return;
    final body = pending.join('\n').trim();
    if (body.isNotEmpty) result.add(ChatSpeakerSegment(body));
    pending.clear();
  }
  for (final line in text.split('\n')) {
    final match = pattern.firstMatch(line);
    final ids = match == null ? null : byName[match.group(1)!.trim().toLowerCase()];
    if (ids == null || ids.length != 1 || match == null) {
      pending.add(line);
      continue;
    }
    final dialogue = match.group(2)!.trim();
    if (!(dialogue.endsWith('"') || dialogue.endsWith('”'))) {
      pending.add(line);
      continue;
    }
    flush();
    result.add(ChatSpeakerSegment(dialogue, actorId: ids.single));
  }
  flush();
  return result.every((segment) => segment.actorId == null)
      ? [ChatSpeakerSegment(text)] : result;
}

bool isConfirmedChatSpeaker(String actorId, WorldState state) {
  if (actorId == 'player' || !state.actorLocations.containsKey(actorId)) return false;
  final location = state.actorLocations['player'];
  if (location != null) return state.actorLocations[actorId] == location;
  return state.mode == ExperienceMode.character && state.actorLocations.length == 2 &&
      state.actorLocations[actorId] == null;
}
