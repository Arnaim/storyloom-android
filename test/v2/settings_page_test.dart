import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/presentation/storyyou_style.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/ai_usage.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/presentation/material_compat.dart';
import 'package:storyloom/v2/presentation/settings_page.dart';
import 'package:storyloom/v2/presentation/storyloom_session.dart';

import 'presentation_test_support.dart';

Future<PresentationHarness> _mount(
  WidgetTester tester, {
  SessionPreferences? preferences,
  Future<void> Function(PresentationHarness)? beforeMount,
  AiUsageMonitor? usage,
}) async {
  final harness = (await tester.runAsync(
    () => createPresentationHarness(preferences: preferences, usage: usage),
  ))!;
  addTearDown(harness.close);
  await beforeMount?.call(harness);
  await tester.pumpWidget(
    MaterialApp(
      theme: StoryYouTheme.dark(),
      home: V2SettingsPage(session: harness.session),
    ),
  );
  await tester.pumpAndSettle();
  return harness;
}

final class _UsageFixture implements AiUsageMonitor, AiUsageRecovery {
  bool corrupted = false;
  int repairs = 0, reads = 0;

  @override
  Future<AiUsageSnapshot> snapshot({AiProfile? profile}) async {
    reads++;
    if (corrupted) throw const AiFailure(AiFailureKind.usageStore);
    return AiUsageSnapshot(
      dayUtc: DateTime.utc(2026, 12, 28),
      reservedCalls: repairs == 0 ? 4 : 0,
      reservedTokens: repairs == 0 ? 12000 : 0,
      completedCalls: 2,
      failedCalls: 1,
      activeCalls: 0,
      unknownUsageCalls: 1,
      reportedUsage: const AiUsage(inputTokens: 150, outputTokens: 50),
      reportedUsageCalls: 1,
    );
  }

  @override
  Future<void> resetLedger() async {
    repairs++;
    corrupted = false;
  }
}

Future<void> _reveal(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  final scrollable = find.byType(Scrollable).first;
  tester.state<ScrollableState>(scrollable).position.jumpTo(0);
  await tester.pump();
  await tester.scrollUntilVisible(target, 350, scrollable: scrollable);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await _reveal(tester, key);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void _resume(WidgetTester tester) {
  if (tester.binding.lifecycleState == AppLifecycleState.paused) {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  }
  if (tester.binding.lifecycleState == AppLifecycleState.hidden) {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  }
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

void main() {
  for (final operation in ['discoverModels', 'testConnection']) {
    testWidgets(
      'backgrounding settings cancels $operation without automatic resume',
      (tester) async {
        _resume(tester);
        addTearDown(() => _resume(tester));
        final profile = AiProfile(
          id: 'primary-openRouter',
          provider: AiProvider.openRouter,
          model: 'openrouter/free',
          freeOnly: true,
        );
        final harness = await _mount(
          tester,
          preferences: SessionPreferences(profile: profile),
        );
        AiCancellation? active;
        final stopped = Completer<void>();
        if (operation == 'discoverModels') {
          harness.gateway.onDiscover = (_, token) async {
            active = token;
            token.onCancel(stopped.complete);
            await stopped.future;
            token.check();
            return const [];
          };
        } else {
          harness.gateway.onGenerate = (_, token) async* {
            active = token;
            token.onCancel(stopped.complete);
            await stopped.future;
            token.check();
          };
        }
        await _reveal(tester, operation);
        await tester.tap(find.byKey(Key(operation)));
        await tester.pump();
        expect(active, isNotNull);
        expect(active!.isCancelled, isFalse);
        for (final state in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(state);
        }
        expect(active!.isCancelled, isTrue);
        _resume(tester);
        await tester.pumpAndSettle();
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(
          harness.gateway.calls.length + harness.gateway.discoveries.length,
          1,
        );
        expect(harness.session.adventures, isEmpty);
        expect(harness.preferencesStore.saves, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'daily caps and usage separate reservations from unknown provider totals',
    (tester) async {
      final usage = _UsageFixture();
      final harness = await _mount(tester, usage: usage);
      final calls = find.byKey(const Key('dailyCallLimit'));
      await tester.scrollUntilVisible(
        calls,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(calls, '25');
      await tester.enterText(find.byKey(const Key('dailyTokenLimit')), '80000');
      await _tap(tester, 'saveSettings');
      expect(harness.session.preferences.dailyCallLimit, 25);
      expect(harness.session.preferences.dailyTokenLimit, 80000);
      await _reveal(tester, 'reservedCalls');
      expect(find.text('Reserved attempts: 4'), findsOneWidget);
      expect(find.text('Reserved tokens: 12000'), findsOneWidget);
      expect(find.text('Provider-reported tokens: unknown'), findsOneWidget);
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(usage.repairs, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'usage storage repair is explicit and preserves keys and adventures',
    (tester) async {
      final usage = _UsageFixture()..corrupted = true;
      final profile = AiProfile(
        id: 'profile',
        provider: AiProvider.openRouter,
        model: 'openrouter/free',
      );
      final harness = await _mount(
        tester,
        usage: usage,
        preferences: SessionPreferences(profile: profile),
        beforeMount: (harness) =>
            harness.secrets.write(profile, 'KEEP_SAVED_KEY'),
      );
      final adventure = (await tester.runAsync(
        () => harness.session.createAdventure(
          presentationScenario(),
          mode: ExperienceMode.story,
          playerName: 'Reader',
        ),
      ))!;
      final original = harness.session.preferences;
      final before = harness.session.catalogEntries.length;
      await _tap(tester, 'repairUsage');
      expect(usage.repairs, 0);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(usage.repairs, 0);
      await _tap(tester, 'repairUsage');
      await tester.tap(find.byKey(const Key('confirmUsageRepair')));
      await tester.pumpAndSettle();
      expect(usage.repairs, 1);
      expect(find.byKey(const Key('usageError')), findsNothing);
      expect(harness.session.preferences, same(original));
      expect(harness.session.catalogEntries.length, before);
      expect(harness.preferencesStore.saves, isEmpty);
      expect(await harness.secrets.read(profile), 'KEEP_SAVED_KEY');
      expect(harness.secrets.writes, hasLength(1));
      final head = (await tester.runAsync(
        () => harness.repo.head(adventure.id),
      ))!;
      expect(head.revision, 0);
      expect(head.state.minute, 0);
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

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
          theme: StoryYouTheme.dark(),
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
