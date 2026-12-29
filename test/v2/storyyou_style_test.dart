import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/presentation/material_compat.dart';
import 'package:storyloom/v2/presentation/storyyou_style.dart';

void main() {
  double contrast(Color a, Color b) {
    final first = a.computeLuminance();
    final second = b.computeLuminance();
    return first > second ? (first + 0.05) / (second + 0.05)
        : (second + 0.05) / (first + 0.05);
  }

  test('StoryYou themes have readable text, accent and button contrast', () {
    for (final theme in [StoryYouTheme.light(), StoryYouTheme.dark()]) {
      final colors = theme.colorScheme;
      expect(contrast(colors.onSurface, colors.surface), greaterThan(7));
      expect(contrast(colors.onSurfaceVariant, colors.surfaceContainerHighest), greaterThan(4.5));
      expect(contrast(colors.primary, colors.surface), greaterThan(4.5));
      expect(contrast(colors.onPrimaryContainer, colors.primaryContainer), greaterThan(4.5));
      final button = theme.filledButtonTheme.style!;
      expect(contrast(button.foregroundColor!.resolve({})!, button.backgroundColor!.resolve({})!),
        greaterThan(4.5));
    }
  });

  testWidgets('shared section and avatar fit a compact screen with large text', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      theme: StoryYouTheme.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
        child: child!,
      ),
      home: const Scaffold(body: Padding(padding: EdgeInsets.all(16), child: Column(children: [
        StoryYouSectionHeader(title: 'Every story begins with you.',
          subtitle: 'Choose the world you want to explore.', icon: Icons.auto_awesome),
        StoryYouAvatar(scenarioId: 'no-installed-pack', actorId: 'npc:test'),
        StoryYouPill('Presence unconfirmed'),
      ]))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Every story begins with you.'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
