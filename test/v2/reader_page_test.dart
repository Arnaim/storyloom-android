import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/presentation/storyyou_style.dart';
import 'package:storyyou/v2/infrastructure/built_ins/unhurried_road.dart';
import 'package:storyyou/v2/infrastructure/built_in_scenario_catalog.dart';
import 'package:storyyou/v2/presentation/reader_scene_artwork.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/turn_journal.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/presentation/material_compat.dart';
import 'package:storyyou/v2/presentation/reader_page.dart';
import 'package:storyyou/v2/presentation/storyyou_session.dart';

import 'presentation_test_support.dart';

AiProfile _profile() => AiProfile(
  id: 'reader-widget',
  provider: AiProvider.openRouter,
  model: 'openrouter/free',
  freeOnly: true,
);

Stream<AiStreamEvent> _reply(String text) async* {
  yield AiDelta(text);
  yield AiCompleted(
    text: text,
    usage: const AiUsage(totalTokens: 12),
    attempts: 1,
    estimatedInputTokens: 30,
  );
}

Widget _app(
  PresentationHarness harness,
  String id, {
  double textScale = 1,
  double keyboard = 0,
  Key? readerKey,
}) => MaterialApp(
  theme: StoryYouTheme.dark(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      viewInsets: EdgeInsets.only(bottom: keyboard),
    ),
    child: child!,
  ),
  home: V2ReaderPage(key: readerKey, session: harness.session, timelineId: id),
);

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}

Future<(PresentationHarness, String)> _mount(
  WidgetTester tester, {
  int acceptedTurns = 0,
  ScenarioDefinition? scenario,
  bool configured = true,
  String? openingReply,
  bool installBuiltIns = false,
  double textScale = 1,
  double keyboard = 0,
}) async {
  final selected = scenario ?? presentationScenario();
  final profile = _profile();
  final harness = (await tester.runAsync(
    () => createPresentationHarness(
      scenarios: installBuiltIns ? [] : [selected],
      preferences: SessionPreferences(profile: configured ? profile : null),
    ),
  ))!;
  addTearDown(harness.close);
  if (openingReply != null) {
    harness.gateway.onGenerate = (_, _) => _reply(openingReply);
  }
  final id = (await tester.runAsync(() async {
    if (installBuiltIns) await harness.repo.scenarios.installBuiltIns();
    final head = await harness.session.createAdventure(
      selected,
      mode: ExperienceMode.story,
      playerName: 'Mina',
    );
    for (var i = 0; i < acceptedTurns; i++) {
      await harness.session.engine.submit(
        TurnIntent(
          requestId: 'preset-$i',
          sourceId: head.id,
          expectedHead: i,
          action: i == 0 ? PlayerAction.opening() : PlayerAction.wait(5),
          profile: profile,
        ),
      );
    }
    return head.id;
  }))!;
  await tester.pumpWidget(
    _app(harness, id, textScale: textScale, keyboard: keyboard),
  );
  await _settle(tester);
  return (harness, id);
}

Future<void> _tapKey(
  WidgetTester tester,
  String key, {
  bool settle = true,
}) async {
  final target = find.byKey(ValueKey(key));
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  if (settle) {
    await _settle(tester);
  } else {
    await tester.pump();
  }
}

Future<void> _menu(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(const ValueKey('reader-menu')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await _settle(tester);
}

void main() {
  testWidgets('compact reader leaves room for prose and focus mode is saved without a turn', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final (harness, id) = await _mount(tester, acceptedTurns: 1);
    final calls = harness.gateway.calls.length;
    final before = canonicalJson(
      (await tester.runAsync(() => harness.repo.head(id)))!.state.toJson(),
    );
    final accepted = find.byKey(const ValueKey('reader-accepted'));
    final bar = find.byKey(const ValueKey('reader-quick-actions'));
    expect(tester.getSize(bar).height, lessThanOrEqualTo(64));
    expect(tester.getSize(find.byType(AppBar)).height, lessThanOrEqualTo(56));
    expect(tester.getSize(find.byKey(const ValueKey('reader-compact-navigation'))).height, lessThanOrEqualTo(64));
    expect(tester.getTopLeft(accepted).dy, lessThan(160));
    final size = tester.widget<SelectableText>(accepted).style!.fontSize;
    final spacing = tester.widget<SelectableText>(accepted).style!.height;
    await _menu(tester, 'Focus mode');
    expect(harness.preferencesStore.value.focusReading, isTrue);
    expect(harness.preferencesStore.value.showSceneArt, isTrue);
    expect(bar, findsNothing);
    expect(tester.widget<SelectableText>(accepted).style!.fontSize, size);
    expect(tester.widget<SelectableText>(accepted).style!.height, spacing);
    expect(find.byKey(const ValueKey('reader-input')), findsOneWidget);
    await _tapKey(tester, 'reader-jump-actions');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_app(harness, id, readerKey: const ValueKey('focus-reopen')));
    await _settle(tester);
    expect(bar, findsNothing);
    await _menu(tester, 'Exit focus mode');
    expect(harness.preferencesStore.value.focusReading, isFalse);
    expect(bar, findsOneWidget);
    expect(harness.gateway.calls, hasLength(calls));
    expect(canonicalJson((await tester.runAsync(() => harness.repo.head(id)))!.state.toJson()), before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reading appearance persists without generating or changing history', (tester) async {
    final (harness, id) = await _mount(tester, acceptedTurns: 1);
    final before = canonicalJson(
      (await tester.runAsync(() => harness.repo.head(id)))!.state.toJson(),
    );
    final calls = harness.gateway.calls.length;
    final prior = harness.session.preferences;
    await _menu(tester, 'Reading appearance');
    await _tapKey(tester, 'reader-font-26');
    await _tapKey(tester, 'reader-spacing-2');
    await _tapKey(tester, 'reader-show-art');
    await _tapKey(tester, 'reader-save-appearance');
    expect(harness.preferencesStore.value.readerFontSize, 26);
    expect(harness.preferencesStore.value.readerLineSpacing, 1.9);
    expect(harness.preferencesStore.value.showSceneArt, isFalse);
    expect(harness.preferencesStore.value.showCharacterPortraits, isTrue);
    expect(harness.session.preferences.profile, same(prior.profile));
    final accepted = find.byKey(const ValueKey('reader-accepted'));
    expect(tester.widget<SelectableText>(accepted).style!.fontSize, 26);
    expect(tester.widget<SelectableText>(accepted).style!.height, 1.9);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_app(harness, id, readerKey: const ValueKey('reopen-appearance')));
    await _settle(tester);
    expect(tester.widget<SelectableText>(accepted).style!.fontSize, 26);
    expect(harness.gateway.calls, hasLength(calls));
    expect(canonicalJson((await tester.runAsync(() => harness.repo.head(id)))!.state.toJson()), before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('live chat preserves accepted player and AI exchanges in order', (tester) async {
    final (harness, id) = await _mount(tester, acceptedTurns: 1);
    harness.gateway.onGenerate = (_, _) => _reply('Ari smiles. Hello!');
    await tester.ensureVisible(find.byKey(const ValueKey('reader-input')));
    await tester.enterText(find.byKey(const ValueKey('reader-input')), 'Hello, Ari.');
    await _tapKey(tester, 'reader-send');
    final earlier = find.byKey(const ValueKey('reader-reply-1'));
    final action = find.byKey(const ValueKey('reader-player-bubble-2'));
    final latest = find.byKey(const ValueKey('reader-accepted'));
    expect(earlier, findsOneWidget);
    expect(action, findsOneWidget);
    expect(latest, findsOneWidget);
    expect(tester.getTopLeft(earlier).dy, lessThan(tester.getTopLeft(action).dy));
    expect(tester.getTopLeft(action).dy, lessThan(tester.getTopLeft(latest).dy));
    expect(find.descendant(of: action, matching: find.text('Hello, Ari.')), findsOneWidget);
    expect(find.text('Ari smiles. Hello!'), findsOneWidget);
    final saved = await tester.runAsync(() => harness.repo.history(id));
    expect(saved!.last.playerAction!.kind, PlayerActionKind.say);
    expect(saved.last.narration, 'Ari smiles. Hello!');
    await _tapKey(tester, 'reader-previous-scene');
    expect(find.byKey(const ValueKey('reader-player-bubble-2')), findsNothing);
    expect(find.text('Ari smiles. Hello!'), findsNothing);
    await _tapKey(tester, 'reader-return-latest');
    expect(find.byKey(const ValueKey('reader-player-bubble-2')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('built-in opening shows its prologue and typed travel changes the actual backdrop', (tester) async {
    await tester.runAsync(() => StoryArtBundle.available);
    final story = BuiltInScenarioCatalog.load().firstWhere((s) => s.id == 'legacy:unhurried-road');
    final (harness, id) = await _mount(tester, acceptedTurns: 1,
      scenario: story, installBuiltIns: true,
      openingReply: 'Lyra Vey: "Good morning."');
    final intro = find.byKey(const ValueKey('reader-prologue'));
    expect(intro, findsOneWidget);
    expect(tester.widget<SelectableText>(intro).data, contains('Bramblegate Waystation'));
    expect(find.byKey(const ValueKey('reader-speaker-npc:lyra')), findsOneWidget);
    harness.gateway.onGenerate = (_, _) => _reply('*The market stalls are open.*');
    await tester.ensureVisible(find.byKey(const ValueKey('reader-input')));
    await tester.enterText(find.byKey(const ValueKey('reader-input')), '*I walk to Copperleaf Market.*');
    await _tapKey(tester, 'reader-send');
    final state = (await tester.runAsync(() => harness.repo.head(id)))!.state;
    expect(state.actorLocations['player'], 'loc:market');
    final turns = (await tester.runAsync(() => harness.repo.history(id)))!;
    expect(turns.last.playerAction!.typedTravel, isTrue);
    final bg = tester.widget<Image>(find.byKey(const ValueKey('reader-fixed-background')));
    expect((bg.image as ResizeImage).imageProvider,
      isA<AssetImage>().having((image) => image.assetName, 'asset',
        'assets/storyloom_v2/unhurried/bg_market.webp'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('real Unhurried artwork is visible in the reader and background toggle preserves portraits', (tester) async {
    await tester.runAsync(() => StoryArtBundle.available);
    final (harness, id) = await _mount(tester, acceptedTurns: 1,
      scenario: unhurriedRoadScenario(),
      openingReply: 'Lyra: "Good morning."\nBrynn: "Breakfast is ready."');
    final bg = find.byKey(const ValueKey('reader-fixed-background'));
    final lyra = find.byKey(const ValueKey('reader-speaker-npc:lyra'));
    final brynn = find.byKey(const ValueKey('reader-speaker-npc:brann'));
    final accepted = find.byKey(const ValueKey('reader-accepted'));
    expect(bg, findsOneWidget);
    expect(lyra, findsOneWidget);
    expect(brynn, findsOneWidget);
    expect(tester.widget<SelectableText>(accepted).style!.color!.a, 1.0);
    final before = canonicalJson((await tester.runAsync(() => harness.repo.head(id)))!.state.toJson());
    final calls = harness.gateway.calls.length;
    await _menu(tester, 'Hide scene background');
    expect(bg, findsNothing);
    expect(lyra, findsOneWidget);
    expect(brynn, findsOneWidget);
    await _menu(tester, 'Show scene background');
    expect(bg, findsOneWidget);
    expect(lyra, findsOneWidget);
    expect(brynn, findsOneWidget);
    expect(harness.gateway.calls, hasLength(calls));
    expect(canonicalJson((await tester.runAsync(() => harness.repo.head(id)))!.state.toJson()), before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('explicit speaker labels render separately while saved text is preserved', (tester) async {
    final (harness, id) = await _mount(tester, acceptedTurns: 1);
    const reply = 'Ari: "Hello!"\n\nShe waves.';
    harness.gateway.onGenerate = (_, _) => _reply(reply);
    await _tapKey(tester, 'reader-continue');
    expect(find.text('Ari'), findsWidgets);
    expect(find.text('"Hello!"'), findsOneWidget);
    expect(find.text('She waves.'), findsOneWidget);
    final history = (await tester.runAsync(() => harness.repo.history(id)))!;
    expect(history.last.narration, reply);
    expect(tester.takeException(), isNull);
  });

  testWidgets('single input supports private thoughts and continues the scene', (tester) async {
    final (harness, id) = await _mount(tester, acceptedTurns: 1);
    final before = (await tester.runAsync(() => harness.repo.head(id)))!.state.minute;
    harness.gateway.onGenerate = (_, _) => _reply('*The guide looks toward the window.*');
    expect(find.byKey(const ValueKey('reader-mode-think')), findsNothing);
    expect(find.byKey(const ValueKey('reader-mode-ooc')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('reader-input')));
    await tester.enterText(find.byKey(const ValueKey('reader-input')), '*I distrust the guide and wait.*');
    await _tapKey(tester, 'reader-send');
    expect(find.text('AI · outside the scene'), findsNothing);
    final head = (await tester.runAsync(() => harness.repo.head(id)))!;
    expect(head.state.minute, greaterThan(before));
    final turns = (await tester.runAsync(() => harness.repo.history(id)))!;
    expect(turns.last.playerAction!.kind, PlayerActionKind.act);
    expect(turns.last.playerAction!.spokenText, isNull);
    final reply = tester.widget<SelectableText>(find.byKey(const ValueKey('reader-accepted')));
    expect(reply.textSpan!.toPlainText(), 'The guide looks toward the window.');
    expect((reply.textSpan!.children!.single as TextSpan).style!.fontStyle, FontStyle.italic);
    expect((reply.textSpan!.children!.single as TextSpan).style!.color!.a, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('direct scene navigation is read-only and composer returns at latest', (tester) async {
    final (harness, id) = await _mount(tester, acceptedTurns: 3);
    final calls = harness.gateway.calls.length;
    final before = canonicalJson(
      (await tester.runAsync(() => harness.repo.head(id)))!.state.toJson(),
    );
    await _tapKey(tester, 'reader-previous-scene');
    expect(find.text('Checkpoint 2'), findsOneWidget);
    expect(find.byKey(const ValueKey('reader-input')), findsNothing);
    await _tapKey(tester, 'reader-previous-scene');
    expect(find.text('Checkpoint 1'), findsOneWidget);
    await _tapKey(tester, 'reader-next-scene');
    expect(find.text('Checkpoint 2'), findsOneWidget);
    await _tapKey(tester, 'reader-return-latest');
    expect(find.text('Checkpoint 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('reader-input')), findsOneWidget);
    await _tapKey(tester, 'reader-jump-actions');
    expect(harness.gateway.calls, hasLength(calls));
    expect(canonicalJson((await tester.runAsync(() => harness.repo.head(id)))!.state.toJson()), before);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'opening requires an explicit button and resuming only reads accepted text',
    (tester) async {
      final (harness, id) = await _mount(tester);
      expect(harness.gateway.calls, isEmpty);
      expect(find.byKey(const ValueKey('reader-begin')), findsOneWidget);
      expect((await tester.runAsync(() => harness.repo.head(id)))!.revision, 0);
      await _tapKey(tester, 'reader-begin');
      expect(harness.gateway.calls, hasLength(1));
      expect(find.byKey(const ValueKey('reader-accepted')), findsOneWidget);
      expect(
        find.text('The guide waits for your next decision.'),
        findsOneWidget,
      );
      expect(
        (await tester.runAsync(() => harness.repo.head(id)))!.state.minute,
        0,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _app(harness, id, readerKey: const ValueKey('resumed')),
      );
      await _settle(tester);
      expect(harness.gateway.calls, hasLength(1));
      expect(find.byKey(const ValueKey('reader-input')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'an unconfigured reader can open settings without a provider call',
    (tester) async {
      final (harness, id) = await _mount(tester, configured: false);
      final begin = tester.widget<FilledButton>(
        find.byKey(const ValueKey('reader-begin')),
      );
      expect(begin.onPressed, isNull);
      await _tapKey(tester, 'reader-settings');
      expect(find.text('API key'), findsWidgets);
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect((await tester.runAsync(() => harness.repo.head(id)))!.revision, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cancel keeps the accepted scene and removes unfinished streamed text',
    (tester) async {
      final (harness, id) = await _mount(tester, acceptedTurns: 1);
      final before = canonicalJson(
        (await tester.runAsync(() => harness.repo.head(id)))!.state.toJson(),
      );
      final entered = Completer<void>();
      final stopped = Completer<void>();
      harness.gateway.onGenerate = (_, token) async* {
        final remove = token.onCancel(() {
          if (!stopped.isCompleted) stopped.complete();
        });
        try {
          yield const AiDelta('UNSAVED_WIDGET_STREAM');
          entered.complete();
          await stopped.future;
          token.check();
        } finally {
          remove();
        }
      };
      await _tapKey(tester, 'reader-continue', settle: false);
      await tester.runAsync(() => entered.future);
      await tester.pump();
      expect(find.byKey(const ValueKey('reader-draft')), findsOneWidget);
      expect(find.text('UNSAVED_WIDGET_STREAM'), findsOneWidget);
      expect(
        find.text('The guide waits for your next decision.'),
        findsOneWidget,
      );
      await _tapKey(tester, 'reader-cancel');
      expect(find.text('UNSAVED_WIDGET_STREAM'), findsNothing);
      expect(find.byKey(const ValueKey('reader-draft')), findsNothing);
      expect(
        find.text('The guide waits for your next decision.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('reader-retry')), findsOneWidget);
      expect(
        canonicalJson(
          (await tester.runAsync(() => harness.repo.head(id)))!.state.toJson(),
        ),
        before,
      );
      expect(harness.gateway.calls, hasLength(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'failure and reopen show the original model before an explicit exact retry',
    (tester) async {
      final (harness, id) = await _mount(tester, acceptedTurns: 1);
      harness.gateway.onGenerate = (_, _) async* {
        yield const AiDelta('FAILED_WIDGET_DRAFT');
        throw const AiFailure(AiFailureKind.network, retryable: true);
      };
      await tester.ensureVisible(find.byKey(const ValueKey('reader-input')));
      await tester.enterText(
        find.byKey(const ValueKey('reader-input')),
        'Hello, Ari.',
      );
      await _tapKey(tester, 'reader-send');
      expect(find.text('FAILED_WIDGET_DRAFT'), findsNothing);
      expect(
        find.text('The guide waits for your next decision.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('reader-retry-model')), findsOneWidget);
      expect(find.text('OpenRouter · openrouter/free'), findsOneWidget);
      final calls = harness.gateway.calls.length;
      await harness.session.savePreferences(
        SessionPreferences(
          profile: AiProfile(
            id: 'changed-ui-profile',
            provider: AiProvider.groq,
            model: 'different-model',
          ),
        ),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _app(harness, id, readerKey: const ValueKey('reopened-failure')),
      );
      await _settle(tester);
      expect(harness.gateway.calls, hasLength(calls));
      expect(find.text('OpenRouter · openrouter/free'), findsOneWidget);
      harness.gateway.onGenerate = (_, _) =>
          _reply('Your greeting reaches the guide.');
      await _tapKey(tester, 'reader-retry');
      expect(find.text('Your greeting reaches the guide.'), findsOneWidget);
      expect(
        harness.gateway.calls.last.profile.provider,
        AiProvider.openRouter,
      );
      expect(harness.gateway.calls.last.profile.model, 'openrouter/free');
      expect((await tester.runAsync(() => harness.repo.head(id)))!.revision, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ordinary journal views hide secrets and offscreen facts until explicit spoiler consent',
    (tester) async {
      final scenario = presentationScenario(
        source: {
          'worldSimulation': {
            'timedEvents': [
              {
                'id': 'private-event',
                'dueMinute': 1,
                'facts': {'PRIVATE_WORLD_FACT': 'PRIVATE_WORLD_VALUE'},
              },
            ],
          },
        },
      );
      final (harness, id) = await _mount(
        tester,
        scenario: scenario,
        acceptedTurns: 2,
      );
      await harness.secrets.write(_profile(), 'PRIVATE_PROVIDER_KEY');
      final before = canonicalJson(
        (await tester.runAsync(() => harness.repo.head(id)))!.state.toJson(),
      );
      final calls = harness.gateway.calls.length;
      expect(find.textContaining('PRIVATE_'), findsNothing);
      await _menu(tester, 'World');
      for (final tab in ['World', 'Cast', 'Memory', 'Timeline']) {
        await tester.tap(find.widgetWithText(Tab, tab));
        await tester.pumpAndSettle();
        expect(find.textContaining('PRIVATE_'), findsNothing, reason: tab);
      }
      await _tapKey(tester, 'close-reader-journal');
      await _menu(tester, 'Diagnostics · spoilers');
      expect(find.text('Reveal story spoilers?'), findsOneWidget);
      expect(find.textContaining('PRIVATE_'), findsNothing);
      await tester.tap(find.text('Keep hidden'));
      await tester.pumpAndSettle();
      await _menu(tester, 'Diagnostics · spoilers');
      await _tapKey(tester, 'reader-spoiler-confirm');
      final details = tester
          .widget<SelectableText>(
            find.byKey(const ValueKey('reader-spoiler-details')),
          )
          .data!;
      expect(details, contains('PRIVATE_ACTOR_SECRET'));
      expect(details, contains('PRIVATE_WORLD_VALUE'));
      expect(details, isNot(contains('PRIVATE_PROVIDER_KEY')));
      await tester.tap(find.byTooltip('Hide diagnostics'));
      await tester.pumpAndSettle();
      expect(find.textContaining('PRIVATE_'), findsNothing);
      expect(harness.gateway.calls, hasLength(calls));
      expect(
        canonicalJson(
          (await tester.runAsync(() => harness.repo.head(id)))!.state.toJson(),
        ),
        before,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow large-text reader and keyboard remain scrollable without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final (harness, _) = await _mount(
        tester,
        acceptedTurns: 1,
        textScale: 1.6,
        keyboard: 240,
        scenario: presentationScenario(
          title: 'A deliberately long archive title for a small phone screen',
        ),
      );
      await tester.ensureVisible(find.byKey(const ValueKey('reader-input')));
      await tester.enterText(
        find.byKey(const ValueKey('reader-input')),
        'A careful question.',
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _tapKey(tester, 'reader-actions');
      await tester.ensureVisible(
        find.byKey(const ValueKey('reader-wait-minutes')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('reader-wait-minutes')),
        '0',
      );
      // Let the focused field finish revealing its caret before scrolling to
      // the action. Otherwise that queued scroll can move the button mid-tap.
      await tester.pumpAndSettle();
      final waitButton = find.byKey(const ValueKey('reader-wait-submit'));
      await tester.ensureVisible(waitButton);
      await tester.pumpAndSettle();
      expect(waitButton.hitTestable(), findsOneWidget);
      await tester.tap(waitButton);
      await _settle(tester);
      expect(find.text('Choose between 1 and 1,440 minutes.'), findsOneWidget);
      expect(harness.gateway.calls, hasLength(1));
      expect(tester.takeException(), isNull);
      final closeActions = find.byTooltip('Close actions');
      await tester.ensureVisible(closeActions);
      await tester.pumpAndSettle();
      expect(closeActions.hitTestable(), findsOneWidget);
      await tester.tap(closeActions);
      await tester.pumpAndSettle();
      await _menu(tester, 'Cast');
      expect(find.text('An archive apprentice.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'timeline fork is local and regeneration commits a separate branch',
    (tester) async {
      final (harness, original) = await _mount(tester, acceptedTurns: 2);
      final before = canonicalJson(
        (await tester.runAsync(() => harness.repo.head(original)))!.state
            .toJson(),
      );
      final calls = harness.gateway.calls.length;
      await _menu(tester, 'Timeline & branches');
      await _tapKey(tester, 'reader-fork');
      expect((await tester.runAsync(harness.repo.list))!, hasLength(2));
      expect(harness.gateway.calls, hasLength(calls));
      harness.gateway.onGenerate = (_, _) =>
          _reply('A new branch keeps every original choice.');
      await _menu(tester, 'Timeline & branches');
      await _tapKey(tester, 'reader-regenerate');
      expect((await tester.runAsync(harness.repo.list))!, hasLength(3));
      expect(
        find.text('A new branch keeps every original choice.'),
        findsOneWidget,
      );
      expect(
        canonicalJson(
          (await tester.runAsync(() => harness.repo.head(original)))!.state
              .toJson(),
        ),
        before,
      );
      expect(harness.gateway.calls, hasLength(calls + 1));
      expect(tester.takeException(), isNull);
    },
  );
}
