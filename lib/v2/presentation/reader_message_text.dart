import '../domain/dialogue_speakers.dart';
import 'material_compat.dart';

/// Presentation only: retain the exact stored text (including punctuation,
/// whitespace, and delimiters). Paired unescaped single asterisks distinguish
/// narration/thought from spoken words. Bold markers and incomplete streamed
/// markers are left literal; no Markdown, HTML, or link execution is involved.
List<TextSpan> roleplayMessageSpans(String text, TextStyle narratedStyle) {
  final spans = <TextSpan>[];
  int? start;
  var plainStart = 0;
  bool escaped(int index) {
    var count = 0;
    for (var i = index - 1; i >= 0 && text[i] == '\\'; i--) {
      count++;
    }
    return count.isOdd;
  }

  for (var i = 0; i < text.length; i++) {
    if (text[i] != '*' || escaped(i) ||
        (i > 0 && text[i - 1] == '*') ||
        (i + 1 < text.length && text[i + 1] == '*')) {
      continue;
    }
    final opening = start;
    if (opening == null) {
      start = i;
      continue;
    }
    if (opening > plainStart) {
      spans.add(TextSpan(text: text.substring(plainStart, opening)));
    }
    spans.add(TextSpan(text: text.substring(opening, i + 1), style: narratedStyle));
    plainStart = i + 1;
    start = null;
  }
  if (plainStart < text.length) {
    spans.add(TextSpan(text: text.substring(plainStart)));
  }
  return List.unmodifiable(spans);
}

/// Retain ordinary SelectableText for unformatted prose, including its font
/// and accessibility behavior. Rich text is used only for actual roleplay.
Widget readerMessageText({
  required String text,
  required TextStyle? style,
  required Color narratedColor,
  Key? key,
  bool formatActions = true,
  bool allNarrated = false,
  List<DialogueSpeaker> speakers = const [],
  Color? speakerColor,
}) {
  final narrated = TextStyle(fontStyle: FontStyle.italic, color: narratedColor);
  if (allNarrated) {
    return SelectableText(text, key: key, style: (style ?? const TextStyle()).merge(narrated));
  }
  if (speakers.isNotEmpty) {
    final spans = <TextSpan>[];
    var cursor = 0;
    final emphasis = TextStyle(fontWeight: FontWeight.bold, color: speakerColor);
    for (final speaker in speakers) {
      if (speaker.start > cursor) {
        spans.addAll(roleplayMessageSpans(text.substring(cursor, speaker.start), narrated));
      }
      spans.add(TextSpan(text: text.substring(speaker.start, speaker.end), style: emphasis));
      cursor = speaker.end;
    }
    if (cursor < text.length) {
      spans.addAll(roleplayMessageSpans(text.substring(cursor), narrated));
    }
    return SelectableText.rich(TextSpan(children: spans), key: key, style: style);
  }
  if (formatActions) {
    final spans = roleplayMessageSpans(text, narrated);
    if (spans.any((span) => span.style != null)) {
      return SelectableText.rich(TextSpan(children: spans), key: key, style: style);
    }
  }
  return SelectableText(text, key: key, style: style);
}
