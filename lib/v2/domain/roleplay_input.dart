/// A roleplay message is an ordered sequence of spoken words and non-spoken
/// prose. Narrated prose can describe an attempt or a private thought; it is
/// never automatically audible. No AI call is needed to separate the channels.
enum RoleplayChannel { speech, narrated }

final class RoleplaySegment {
  const RoleplaySegment(this.channel, this.text);
  final RoleplayChannel channel;
  final String text;

  Map<String, String> toJson() => {'channel': channel.name, 'text': text};
}

List<RoleplaySegment> parseRoleplay(String input) {
  final parts = <RoleplaySegment>[];
  var narrated = false;
  var buffer = StringBuffer();
  void flush() {
    final text = buffer.toString().trim();
    if (text.isNotEmpty) {
      parts.add(RoleplaySegment(
        narrated ? RoleplayChannel.narrated : RoleplayChannel.speech, text));
    } else if (narrated) {
      throw const FormatException('Empty roleplay action');
    }
    buffer = StringBuffer();
  }
  for (var i = 0; i < input.length; i++) {
    final char = input[i];
    // An escaped asterisk is a literal character, not a channel delimiter.
    if (char == '\\' && i + 1 < input.length && input[i + 1] == '*') {
      buffer.write('*');
      i++;
    } else if (char == '*') {
      flush();
      narrated = !narrated;
    } else {
      buffer.write(char);
    }
  }
  if (narrated) throw const FormatException('Close the action or thought with *');
  flush();
  if (parts.isEmpty) throw const FormatException('Enter a roleplay message');
  return List.unmodifiable(parts);
}

/// Narrator-facing interpretation of marked prose. This does not change
/// RoleplayChannel, durable action envelopes, or what NPCs actually heard.
/// Explicit third-person scene cues are author directions, not something the
/// protagonist tried to tell a character. Ambiguity remains non-spoken.
enum RoleplayMeaning { speech, playerAction, privateThought, sceneDirection, nonSpoken }

RoleplayMeaning roleplayMeaning(RoleplaySegment segment,
    {Iterable<String> actorNames = const []}) {
  if (segment.channel == RoleplayChannel.speech) return RoleplayMeaning.speech;
  final text = segment.text.trim();
  if (RegExp(r'^(?:i\s+(?:think|wonder|imagine|suspect|remember|hope|wish|realize|realise|consider|believe|mentally|silently\s+think)\b|my\s+(?:thoughts?|mind)\b|in\s+my\s+(?:mind|head)\b)',
      caseSensitive: false).hasMatch(text)) {
    return RoleplayMeaning.privateThought;
  }
  // First-person observations can also contain user-authored scene details.
  // The narrator must distinguish those from the protagonist's attempts.
  if (RegExp(r"^(?:i\b|i'm\b|i've\b|i'll\b|me\b|my\b|we\b|we're\b|our\b)",
      caseSensitive: false).hasMatch(text)) {
    return RoleplayMeaning.playerAction;
  }
  if (RegExp(r'^(?:ooc|narrator|story\s+direction|scene\s+direction)\s*:',
      caseSensitive: false).hasMatch(text)) {
    return RoleplayMeaning.sceneDirection;
  }
  if (RegExp(r'^(?:she|he|they|it|the|a|an|everyone|someone|meanwhile|suddenly|later)\s+',
      caseSensitive: false).hasMatch(text)) {
    return RoleplayMeaning.sceneDirection;
  }
  final normalized = text.toLowerCase();
  for (final name in actorNames) {
    final full = name.trim().toLowerCase();
    if (full.isEmpty) continue;
    final first = full.split(RegExp(r'\s+')).first;
    if (normalized.startsWith('$full ') ||
        (first.length > 2 && normalized.startsWith('$first '))) {
      return RoleplayMeaning.sceneDirection;
    }
  }
  return RoleplayMeaning.nonSpoken;
}
