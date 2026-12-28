import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/app.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/turn_journal.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/presentation/home_page.dart';
import 'package:storyloom/v2/presentation/material_compat.dart';
import 'package:storyloom/v2/presentation/storyloom_session.dart';

import 'v2/presentation_test_support.dart';

void main() {
  testWidgets(
    'startup recovery is scrollable at narrow width and enlarged text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 400);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      var attempts = 0;
      await tester.pumpWidget(
        StoryloomApp(
          openSession: () async {
            attempts++;
            throw StateError('PRIVATE_STARTUP_FAILURE');
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final retry = find.text('Retry startup');
      await tester.ensureVisible(retry);
      await tester.pumpAndSettle();
      expect(retry.hitTestable(), findsOneWidget);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(tester.takeException(), isNull);
      expect(find.textContaining('PRIVATE_STARTUP_FAILURE'), findsNothing);
    },
  );

  testWidgets(
    'app opens the functional v2 library without generating a scene',
    (tester) async {
      final harness = (await tester.runAsync(
        () => createPresentationHarness(),
      ))!;
      addTearDown(harness.close);
      await tester.pumpWidget(
        StoryloomApp(openSession: () async => harness.session),
      );
      await tester.pumpAndSettle();
      expect(find.byType(V2HomePage), findsOneWidget);
      expect(harness.session.catalogEntries, hasLength(1));
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.runAsync(harness.close);
    },
  );

  testWidgets(
    'startup failure is sanitized and retry preserves the existing library',
    (tester) async {
      final harness = (await tester.runAsync(
        () => createPresentationHarness(),
      ))!;
      addTearDown(harness.close);
      var attempts = 0;
      await tester.pumpWidget(
        StoryloomApp(
          openSession: () async {
            if (++attempts == 1) throw StateError('PRIVATE_STORAGE_DETAIL');
            return harness.session;
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('PRIVATE_STORAGE_DETAIL'), findsNothing);
      expect(find.text('Storyloom could not start'), findsOneWidget);
      await tester.tap(find.text('Retry startup'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.byType(V2HomePage), findsOneWidget);
      expect(harness.session.catalogEntries, hasLength(1));
      expect(harness.gateway.calls, isEmpty);
      await tester.runAsync(harness.close);
    },
  );

  testWidgets(
    'late startup after shell disposal closes the runtime instead of attaching it',
    (tester) async {
      final harness = (await tester.runAsync(
        () => createPresentationHarness(),
      ))!;
      addTearDown(harness.close);
      var closes = 0;
      final lateSession = StoryloomSession(
        timelines: harness.repo,
        journal: harness.repo,
        catalog: harness.repo.scenarios,
        drafts: harness.repo.scenarios,
        gateway: harness.gateway,
        secrets: harness.secrets,
        preferencesStore: harness.preferencesStore,
        preferences: harness.session.preferences,
        engine: harness.session.engine,
        onClose: () async {
          closes++;
        },
      );
      final opening = Completer<StoryloomSession>();
      await tester.pumpWidget(StoryloomApp(openSession: () => opening.future));
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      opening.complete(lateSession);
      await tester.pump();
      expect(closes, 1);
      expect(tester.takeException(), isNull);
      await tester.runAsync(harness.close);
    },
  );

  testWidgets(
    'backgrounding cancels in-flight generation without advancing the saved world',
    (tester) async {
      final profile = AiProfile(
        id: 'ui-profile',
        provider: AiProvider.openRouter,
        model: 'openrouter/free',
        freeOnly: true,
      );
      final harness = (await tester.runAsync(
        () => createPresentationHarness(
          preferences: SessionPreferences(profile: profile),
        ),
      ))!;
      addTearDown(harness.close);
      final adventure = (await tester.runAsync(
        () => harness.session.createAdventure(
          presentationScenario(),
          mode: ExperienceMode.story,
          playerName: 'Reader',
        ),
      ))!;
      await tester.pumpWidget(
        StoryloomApp(openSession: () async => harness.session),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final started = Completer<void>();
        harness.gateway.onGenerate = (_, cancellation) async* {
          yield const AiDelta('An unfinished scene.');
          final cancelled = Completer<void>();
          final remove = cancellation.onCancel(() {
            if (!cancelled.isCompleted) cancelled.complete();
          });
          started.complete();
          try {
            await cancelled.future;
            cancellation.check();
          } finally {
            remove();
          }
        };
        final pending = harness.session.engine.submit(
          TurnIntent(
            requestId: 'background-turn',
            sourceId: adventure.id,
            expectedHead: 0,
            action: PlayerAction.opening(),
            profile: profile,
          ),
        );
        final expectation = expectLater(
          pending,
          throwsA(
            isA<AiFailure>().having(
              (failure) => failure.kind,
              'kind',
              AiFailureKind.cancelled,
            ),
          ),
        );
        await started.future.timeout(const Duration(seconds: 10));
        try {
          for (final state in [
            AppLifecycleState.inactive,
            AppLifecycleState.hidden,
            AppLifecycleState.paused,
          ]) {
            tester.binding.handleAppLifecycleStateChanged(state);
          }
          await expectation.timeout(const Duration(seconds: 10));
        } finally {
          for (final state in [
            AppLifecycleState.hidden,
            AppLifecycleState.inactive,
            AppLifecycleState.resumed,
          ]) {
            tester.binding.handleAppLifecycleStateChanged(state);
          }
        }
        expect((await harness.repo.head(adventure.id)).revision, 0);
        expect((await harness.repo.head(adventure.id)).state.minute, 0);
        expect(await harness.repo.history(adventure.id), isEmpty);
        expect(
          (await harness.repo.lookup('background-turn'))!.status,
          TurnStatus.cancelled,
        );
      });
      await tester.pumpAndSettle();
      await tester.runAsync(harness.close);
      expect(tester.takeException(), isNull);
    },
  );
}
