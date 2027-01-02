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
