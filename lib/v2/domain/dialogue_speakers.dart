/// A presentation-only reference to a named dialogue label in the exact
/// narration string. Offsets are Dart string (UTF-16) offsets, not runes.
final class DialogueSpeaker {
  const DialogueSpeaker({
    required this.actorId, required this.name, required this.start, required this.end,
  });
  final String actorId, name;
  final int start, end;
}

String _normalizeName(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Resolve only explicit line-leading cast labels, including common Markdown
/// bold forms and unambiguous first names. Mere mentions, unknown names,
/// incomplete streaming labels and ambiguous aliases never select portraits.
/// The result is display metadata, not a change to world state.
List<DialogueSpeaker> dialogueSpeakers(String text, Map<String, String> cast) {
  if (text.isEmpty || cast.isEmpty) return const [];
  final names = <String, Set<String>>{};
  for (final entry in cast.entries) {
    final name = _normalizeName(entry.value);
    if (name.isEmpty) continue;
    for (final alias in {name, name.split(' ').first}) {
      (names[alias] ??= <String>{}).add(entry.key);
    }
  }
  final result = <DialogueSpeaker>[];
  var offset = 0;
  for (final line in text.split('\n')) {
    final lineOffset = offset;
    offset += line.length + 1;
    final colon = line.indexOf(':');
    if (colon < 1 || colon > 120) continue;
    final raw = line.substring(0, colon).trim();
    if (raw.isEmpty) continue;
    var label = raw;
    var end = colon + 1;
    final marker = raw.startsWith('**') ? '**' : raw.startsWith('__') ? '__' : null;
    if (marker != null) {
      if (raw.length > 4 && raw.endsWith(marker)) {
        label = raw.substring(2, raw.length - 2);
      } else if (raw.length > 2 && line.startsWith(marker, end)) {
        label = raw.substring(2);
        end += 2;
      } else {
        continue;
      }
    } else if (raw.startsWith('*') || raw.startsWith('_') || raw.startsWith('>')) {
      continue;
    }
    if (line.substring(end).trim().isEmpty) continue;
    final candidates = names[_normalizeName(label)];
    if (candidates == null || candidates.length != 1) continue;
    final id = candidates.single;
    result.add(DialogueSpeaker(actorId: id, name: cast[id]!,
      start: lineOffset + line.indexOf(raw), end: lineOffset + end));
  }
  return List.unmodifiable(result);
}
