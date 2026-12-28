import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/ui/theme.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/presentation/material_compat.dart';
import 'package:storyloom/v2/presentation/settings_page.dart';
import 'package:storyloom/v2/presentation/storyloom_session.dart';

import 'presentation_test_support.dart';

Future<PresentationHarness> _mount(
  WidgetTester tester, {
  SessionPreferences? preferences,
  Future<void> Function(PresentationHarness)? beforeMount,
}) async {
  final harness = (await tester.runAsync(
    () => createPresentationHarness(preferences: preferences),
  ))!;
  addTearDown(harness.close);
  await beforeMount?.call(harness);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: V2SettingsPage(session: harness.session),
    ),
  );
  await tester.pumpAndSettle();
  return harness;
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.scrollUntilVisible(
    target,
    350,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  for (final changeProvider in [false, true]) {
    testWidgets(
      'key removal targets the displayed ${changeProvider ? 'provider' : 'custom endpoint'}',
      (tester) async {
        final original = AiProfile(
          id: 'primary-custom',
          provider: AiProvider.custom,
          model: 'original-model',
          customBaseUrl: 'https://original.example/v1',
        );
        final displayed = AiProfile(
          id: changeProvider ? 'primary-gemini' : original.id,
          provider: changeProvider ? AiProvider.gemini : AiProvider.custom,
          model: 'another-model',
          customBaseUrl: changeProvider ? null : 'https://displayed.example/v1',
        );
        final harness = await _mount(
          tester,
          preferences: SessionPreferences(profile: original),
          beforeMount: (harness) async {
            await harness.secrets.write(original, 'KEEP_ORIGINAL_KEY');
            await harness.secrets.write(displayed, 'REMOVE_DISPLAYED_KEY');
          },
        );
        if (changeProvider) {
          await tester.tap(find.byKey(const Key('provider')));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Google Gemini').last);
        } else {
          await tester.enterText(
            find.byKey(const Key('customEndpoint')),
            displayed.base.toString(),
          );
          // Key scope must still work while a model edit is incomplete.
          await tester.enterText(
            find.byKey(const Key('model')),
            'unfinished model',
          );
        }
        await tester.pumpAndSettle();
        await _tap(tester, 'removeSavedKey');
        expect(find.textContaining(displayed.base.toString()), findsOneWidget);
        await tester.tap(find.widgetWithText(FilledButton, 'Remove key'));
        await tester.pumpAndSettle();
        expect(await harness.secrets.read(original), 'KEEP_ORIGINAL_KEY');
        expect(await harness.secrets.read(displayed), isNull);
        expect(harness.session.preferences.profile, same(original));
        expect(harness.gateway.calls, isEmpty);
        expect(harness.gateway.discoveries, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final operation in [
    'saveSettings',
    'discoverModels',
    'removeSavedKey',
  ]) {
    testWidgets(
      'leaving settings during $operation safely completes secret storage',
      (tester) async {
        final profile = AiProfile(
          id: 'primary-openRouter',
          provider: AiProvider.openRouter,
          model: 'openrouter/free',
          freeOnly: true,
        );
        final harness = await _mount(
          tester,
          preferences: SessionPreferences(profile: profile),
          beforeMount: (harness) => harness.secrets.write(profile, 'OLD_KEY'),
        );
        final gate = Completer<void>();
        if (operation == 'removeSavedKey') {
          harness.secrets.beforeDelete = () => gate.future;
          await _tap(tester, operation);
          await tester.tap(find.widgetWithText(FilledButton, 'Remove key'));
        } else {
          harness.secrets.beforeWrite = () => gate.future;
          await tester.ensureVisible(find.byKey(const Key('apiKey')));
          await tester.enterText(find.byKey(const Key('apiKey')), 'NEW_KEY');
          final target = find.byKey(Key(operation));
          await tester.scrollUntilVisible(
            target,
            350,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
        }
        await tester.pump();
        await tester.pumpWidget(const SizedBox.shrink());
        gate.complete();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          await harness.secrets.read(profile),
          operation == 'removeSavedKey' ? isNull : 'NEW_KEY',
        );
        expect(
          harness.preferencesStore.saves,
          hasLength(operation == 'saveSettings' ? 1 : 0),
        );
        expect(harness.gateway.discoveries, isEmpty);
        expect(harness.gateway.calls, isEmpty);
      },
    );
  }

  testWidgets(
    'provider setup has no automatic calls and saves secrets separately from preferences',
    (tester) async {
      final harness = await _mount(tester);
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      await tester.ensureVisible(find.byKey(const Key('apiKey')));
      await tester.enterText(
        find.byKey(const Key('apiKey')),
        'TEST_PRIVATE_KEY',
      );
      await _tap(tester, 'saveSettings');
      final profile = harness.session.preferences.profile!;
      expect(profile.provider, AiProvider.openRouter);
      expect(profile.model, 'openrouter/free');
      expect(profile.freeOnly, isTrue);
      expect(await harness.secrets.read(profile), 'TEST_PRIVATE_KEY');
      expect(
        jsonEncode(harness.preferencesStore.value.toJson()),
        isNot(contains('TEST_PRIVATE_KEY')),
      );
      expect(harness.gateway.calls, isEmpty);
      expect(find.textContaining('Settings saved.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'model discovery and connection testing are explicit and never change an adventure',
    (tester) async {
      final preferences = SessionPreferences(
        profile: AiProfile(
          id: 'primary-openRouter',
          provider: AiProvider.openRouter,
          model: 'openrouter/free',
          freeOnly: true,
        ),
      );
      final harness = await _mount(tester, preferences: preferences);
      await harness.secrets.write(preferences.profile!, 'TEST_KEY');
      expect(harness.gateway.discoveries, isEmpty);
      await _tap(tester, 'discoverModels');
      expect(harness.gateway.discoveries, hasLength(1));
      expect(harness.gateway.calls, isEmpty);
      await _tap(tester, 'testConnection');
      expect(harness.gateway.calls, hasLength(1));
      expect(harness.gateway.calls.single.task, AiTask.connectionTest);
      expect(
        harness.gateway.calls.single.messages.single.text,
        'Reply with OK.',
      );
      expect(harness.session.adventures, isEmpty);
      expect(harness.session.preferences.profile!.model, 'openrouter/free');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow large-text settings scroll without overflowing or exposing a saved key',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final harness = (await tester.runAsync(
        () => createPresentationHarness(),
      ))!;
      addTearDown(harness.close);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: V2SettingsPage(session: harness.session),
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, 'saveSettings');
      expect(tester.takeException(), isNull);
      expect(harness.session.preferences.profile!.model, 'openrouter/free');
      expect(harness.secrets.values, isEmpty);
      expect(harness.gateway.calls, isEmpty);
    },
  );

  testWidgets(
    'free-model selection errors remain visible without saving a paid model',
    (tester) async {
      final harness = await _mount(tester);
      await tester.enterText(
        find.byKey(const Key('model')),
        'vendor/paid-model',
      );
      await _tap(tester, 'saveSettings');
      expect(harness.session.preferences.profile, isNull);
      expect(find.byKey(const Key('settingsError')), findsOneWidget);
      expect(harness.secrets.writes, isEmpty);
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
