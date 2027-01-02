import 'package:storyyou/v2/presentation/material_compat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/presentation/reader_message_text.dart';
import 'package:storyyou/v2/domain/dialogue_speakers.dart';

void main() {
  const narrated = TextStyle(fontStyle: FontStyle.italic, color: Colors.grey);
  test('mixed roleplay keeps exact transcript and italics only marked passages', () {
    const input = '*I sit down.* Hello there.\n*I wonder why she is quiet.*';
    final spans = roleplayMessageSpans(input, narrated);
    expect(spans.map((span) => span.text).join(), input);
    expect(spans.where((span) => span.style == narrated).map((span) => span.text),
      ['*I sit down.*', '*I wonder why she is quiet.*']);
    expect(spans.singleWhere((span) => span.text!.contains('Hello')).style, isNull);
  });

  test('escaped, bold, incomplete and multiline markers remain safe literal text', () {
    const input = r'Use \* literally. **Name:** "Hello." *unfinished';
    final spans = roleplayMessageSpans(input, narrated);
    expect(spans.map((span) => span.text).join(), input);
    expect(spans.every((span) => span.style == null), isTrue);
    const multi = '*First\nSecond*';
    expect(roleplayMessageSpans(multi, narrated).single.style, narrated);
  });

  test('speaker labels resolve actual dialogue, not mentions or ambiguous aliases', () {
    const cast = {'lyra': 'Lyra Vey', 'nemi': 'Nemi', 'one': 'Ari North', 'two': 'Ari South'};
    const reply = 'Lyra Vey walks over.\n**Lyra Vey:** "Hello."\n'
        '**Nemi**: "Welcome."\nAri: "Ambiguous."\n'
        'Unknown: "No portrait."\nLyra: "Again."\nNemi:';
    final speakers = dialogueSpeakers(reply, cast);
    expect(speakers.map((s) => s.actorId), ['lyra', 'nemi', 'lyra']);
    expect(speakers.map((s) => reply.substring(s.start, s.end)),
      ['**Lyra Vey:**', '**Nemi**:', 'Lyra:']);
  });

  testWidgets('speaker names are highlighted without changing the selectable transcript', (tester) async {
    const reply = '*The door opens.*\n**Lyra Vey:** "Come in."\nNemi: "Hello."';
    final speakers = dialogueSpeakers(reply, {'lyra': 'Lyra Vey', 'nemi': 'Nemi'});
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: readerMessageText(
      text: reply, style: const TextStyle(fontSize: 20), narratedColor: Colors.grey,
      speakers: speakers, speakerColor: Colors.purple, key: const ValueKey('dialogue')))));
    final widget = tester.widget<SelectableText>(find.byKey(const ValueKey('dialogue')));
    expect(widget.textSpan!.toPlainText(), reply);
    final highlighted = widget.textSpan!.children!.whereType<TextSpan>()
        .where((span) => span.style?.fontWeight == FontWeight.bold);
    expect(highlighted.map((span) => span.text), ['**Lyra Vey:**', 'Nemi:']);
    expect(highlighted.every((span) => span.style!.color == Colors.purple), isTrue);
  });

  testWidgets('formatted story text remains selectable and unmodified', (tester) async {
    const input = 'Hello. *I look around.*';
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: readerMessageText(
      text: input, style: const TextStyle(fontSize: 20),
      narratedColor: Colors.grey, key: const ValueKey('message')))));
    final widget = tester.widget<SelectableText>(find.byKey(const ValueKey('message')));
    expect(widget.textSpan!.toPlainText(), input);
    expect(widget.style!.fontSize, 20);
  });
}
