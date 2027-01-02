import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/presentation/storyyou_style.dart';
import 'package:storyyou/v2/application/local_turn_planner.dart';
import 'package:storyyou/v2/application/timeline_repository.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/presentation/home_page.dart';
import 'package:storyyou/v2/presentation/material_compat.dart';
import 'package:storyyou/v2/presentation/reader_page.dart';
import 'package:storyyou/v2/presentation/scenario_editor_page.dart';
import 'package:storyyou/v2/presentation/scenario_transfer_page.dart';
import 'package:storyyou/v2/presentation/settings_page.dart';
import 'package:storyyou/v2/presentation/storyyou_session.dart';

import 'presentation_test_support.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  for (var attempt = 0; attempt < 200; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 20));
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty &&
        find.byType(LinearProgressIndicator).evaluate().isEmpty) {
      await tester.pumpAndSettle();
      return;
    }
  }
  fail('The library did not finish its local operation.');
}

Future<void> _show(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _show(tester, finder);
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await _settle(tester);
}

Future<PresentationHarness> _harness(
  WidgetTester tester, {
  Iterable<ScenarioDefinition>? scenarios,
}) async {
  final harness = (await tester.runAsync(
    () => createPresentationHarness(scenarios: scenarios),
  ))!;
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(harness.close);
  });
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(430, 900);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return harness;
}

Future<void> _open(
  WidgetTester tester,
  StoryYouSession session, {
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: StoryYouTheme.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: V2HomePage(session: session),
    ),
  );
  await _settle(tester);
}

Future<void> _search(WidgetTester tester, String query) async {
  final finder = find.byKey(const Key('library-search'));
  await _show(tester, finder);
  await tester.enterText(finder, query);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'public search and audience or mode filters never inspect secrets',
    (tester) async {
      final harness = await _harness(
        tester,
        scenarios: [
          presentationScenario(
            source: {
              'tags': ['archival'],
              'experience': {
                'allowedModes': ['story'],
              },
            },
          ),
          presentationScenario(
            id: 'ui:garden',
            title: 'The moon garden',
            rating: AudienceRating.mature,
            source: {
              'description': 'A moonlit gathering.',
              'genre': 'Fantasy',
              'experience': {
                'allowedModes': ['character'],
              },
            },
          ),
        ],
      );
      await _open(tester, harness.session);
      await _search(tester, 'PRIVATE_ACTOR_SECRET');
      expect(find.text('No matches'), findsOneWidget);
      expect(find.byKey(const Key('scenario-card-ui:archive-1')), findsNothing);
      await _search(tester, 'archival');
      expect(
        find.byKey(const Key('scenario-card-ui:archive-1')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('scenario-card-ui:garden-1')), findsNothing);
      await _tap(tester, find.byKey(const Key('library-clear-filters')));
      await _tap(tester, find.byKey(const Key('library-audience-all')));
      await tester.tap(find.text('Mature · 18+').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('scenario-card-ui:archive-1')), findsNothing);
      await _show(tester, find.byKey(const Key('scenario-card-ui:garden-1')));
      expect(
        find.byKey(const Key('scenario-card-ui:garden-1')),
        findsOneWidget,
      );
      await _tap(tester, find.byKey(const Key('library-clear-filters')));
      await _tap(tester, find.byKey(const Key('library-mode-all')));
      await tester.tap(find.text('Story').last);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('scenario-card-ui:archive-1')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('scenario-card-ui:garden-1')), findsNothing);
      expect(harness.session.adventures, isEmpty);
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'alternate timelines resume their saved head without creating a turn',
    (tester) async {
      final scenario = presentationScenario();
      final harness = await _harness(tester, scenarios: [scenario]);
      final heads = (await tester.runAsync(() async {
        final root = await harness.repo.create(
          timelineId: 'saved-root',
          scenario: scenario,
          mode: ExperienceMode.story,
          playerName: 'Reader',
          randomSeed: 42,
        );
        final action = PlayerAction.opening();
        final plan = const LocalTurnPlanner().plan(
          scenario: scenario,
          before: root.state,
          action: action,
          revision: 1,
          requestId: 'saved-opening',
        );
        await harness.repo.commit(
          TurnCommit(
            timelineId: root.id,
            requestId: 'saved-opening',
            expectedRevision: 0,
            action: action.text,
            narration: 'The archive opens at dawn.',
            events: plan.events,
            playerAction: action,
          ),
        );
        final branch = await harness.repo.fork(
          parentId: root.id,
          revision: 1,
          newTimelineId: 'saved-branch',
        );
        await harness.session.catalog.publishScenario(
          definition: presentationScenario(
            revision: 2,
            title: 'The rewritten garden',
          ),
          expectedLatestRevision: 1,
        );
        await harness.session.refresh();
        return (await harness.repo.head(root.id), branch);
      }))!;
      final originalRoot = canonicalJson(heads.$1.state.toJson());
      final originalBranch = canonicalJson(heads.$2.state.toJson());
      await _open(tester, harness.session);
      await _tap(tester, find.byKey(const Key('library-nav-adventures')));
      await _search(tester, 'The rewritten garden');
      expect(find.text('No matches'), findsOneWidget);
      await _search(tester, 'The archive');
      await _settle(tester);
      await _show(tester, find.byKey(const Key('adventure-card-saved-branch')));
      expect(find.text('The archive'), findsWidgets);
      expect(find.text('The rewritten garden'), findsNothing);
      expect(find.text('Conversation saved automatically'), findsOneWidget);
      expect(find.byKey(Key('adventure-card-${heads.$1.id}')), findsNothing);
      await _tap(
        tester,
        find.byKey(const Key('resume-adventure-saved-branch')),
      );
      expect(
        tester.widget<V2ReaderPage>(find.byType(V2ReaderPage)).timelineId,
        'saved-branch',
      );
      final unchanged = (await tester.runAsync(
        () async => (
          await harness.repo.head(heads.$1.id),
          await harness.repo.head(heads.$2.id),
          await harness.repo.history(heads.$2.id),
          await harness.repo.list(),
        ),
      ))!;
      expect(canonicalJson(unchanged.$1.state.toJson()), originalRoot);
      expect(canonicalJson(unchanged.$2.state.toJson()), originalBranch);
      expect(unchanged.$1.revision, 1);
      expect(unchanged.$2.revision, 1);
      expect(unchanged.$3, hasLength(1));
      expect(unchanged.$4, hasLength(2));
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'new scenarios and resumed drafts open the editor without adventures',
    (tester) async {
      final harness = await _harness(tester);
      await _open(tester, harness.session);
      await _tap(tester, find.byKey(const Key('library-new-scenario')));
      final editor = tester.widget<V2ScenarioEditorPage>(
        find.byType(V2ScenarioEditorPage),
      );
      final draftId = editor.draftId;
      final draft = (await tester.runAsync(
        () => harness.session.drafts.getDraft(draftId),
      ))!;
      expect(draft.baseRevision, 0);
      expect(draft.document['title'], '');
      expect(harness.session.adventures, isEmpty);
      await _back(tester);
      await _tap(tester, find.byKey(const Key('library-nav-drafts')));
      expect(find.text('Untitled draft'), findsOneWidget);
      await _tap(tester, find.byKey(Key('open-draft-$draftId')));
      expect(
        tester
            .widget<V2ScenarioEditorPage>(find.byType(V2ScenarioEditorPage))
            .draftId,
        draftId,
      );
      expect(
        (await tester.runAsync(harness.session.drafts.listDrafts))!,
        hasLength(1),
      );
      expect(harness.session.adventures, isEmpty);
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'edit and copy have distinct identities and preserve their source revision',
    (tester) async {
      final original = presentationScenario();
      final harness = await _harness(tester, scenarios: [original]);
      await _open(tester, harness.session);
      await _tap(tester, find.byKey(const Key('scenario-options-ui:archive')));
      await tester.tap(find.text('Edit scenario'));
      await _settle(tester);
      final editId = tester
          .widget<V2ScenarioEditorPage>(find.byType(V2ScenarioEditorPage))
          .draftId;
      final edited = (await tester.runAsync(
        () => harness.session.drafts.getDraft(editId),
      ))!;
      expect(edited.scenarioId, original.id);
      expect(edited.baseRevision, 1);
      await _back(tester);
      await _tap(tester, find.byKey(const Key('scenario-options-ui:archive')));
      await tester.tap(find.text('Make an editable copy'));
      await _settle(tester);
      final copyId = tester
          .widget<V2ScenarioEditorPage>(find.byType(V2ScenarioEditorPage))
          .draftId;
      final copied = (await tester.runAsync(
        () => harness.session.drafts.getDraft(copyId),
      ))!;
      expect(copied.scenarioId, isNot(original.id));
      expect(copied.draftId, isNot(edited.draftId));
      expect(copied.baseRevision, 0);
      expect(copied.document['source'], original.toJson()['source']);
      final retained = (await tester.runAsync(
        () => harness.session.catalog.getScenario(original.id, revision: 1),
      ))!;
      expect(
        canonicalJson(retained.toJson()),
        canonicalJson(original.toJson()),
      );
      expect(harness.session.adventures, isEmpty);
      expect(harness.gateway.calls, isEmpty);
    },
  );

  testWidgets(
    'bundled stories offer editable copies while preserving the original',
    (tester) async {
      final harness = await _harness(tester, scenarios: const []);
      await tester.runAsync(harness.repo.scenarios.installBuiltIns);
      await tester.runAsync(harness.session.refresh);
      final entry = harness.session.catalogEntries.first;
      final original = (await tester.runAsync(
        () => harness.session.catalog.getScenario(
          entry.id,
          revision: entry.revision,
        ),
      ))!;
      await _open(tester, harness.session);
      await _search(tester, entry.title);
      await _tap(tester, find.byKey(Key('scenario-options-${entry.id}')));
      expect(find.text('Edit scenario'), findsNothing);
      await tester.tap(find.text('Make an editable copy'));
      await _settle(tester);
      final draftId = tester
          .widget<V2ScenarioEditorPage>(find.byType(V2ScenarioEditorPage))
          .draftId;
      final copied = (await tester.runAsync(
        () => harness.session.drafts.getDraft(draftId),
      ))!;
      expect(copied.scenarioId.startsWith('legacy:'), isFalse);
      expect(copied.baseRevision, 0);
      expect(copied.document['source'], original.toJson()['source']);
      expect(
        (await tester.runAsync(harness.session.catalog.listScenarios))!,
        hasLength(14),
      );
      expect(harness.gateway.calls, isEmpty);
      expect(harness.session.adventures, isEmpty);
    },
  );

  testWidgets(
    'import, exact export and settings navigation make no provider calls',
    (tester) async {
      final harness = await _harness(tester);
      await _open(tester, harness.session);
      await _tap(tester, find.byKey(const Key('library-import')));
      expect(
        tester
            .widget<V2ScenarioTransferPage>(find.byType(V2ScenarioTransferPage))
            .exportScenario,
        isNull,
      );
      await _back(tester);
      await _tap(tester, find.byKey(const Key('scenario-options-ui:archive')));
      await tester.tap(find.text('Export scenario'));
      await _settle(tester);
      final exported = tester
          .widget<V2ScenarioTransferPage>(find.byType(V2ScenarioTransferPage))
          .exportScenario!;
      expect(exported.id, 'ui:archive');
      expect(exported.revision, 1);
      await _back(tester);
      await tester.tap(find.byKey(const Key('library-settings')));
      await _settle(tester);
      expect(find.byType(V2SettingsPage), findsOneWidget);
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(harness.session.adventures, isEmpty);
      expect(harness.secrets.writes, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty views and retry preserve read-only navigation', (
    tester,
  ) async {
    final harness = await _harness(tester, scenarios: const []);
    harness.session.error = 'The library could not be loaded.';
    await _open(tester, harness.session);
    expect(find.byKey(const Key('library-retry')), findsOneWidget);
    await _tap(tester, find.byKey(const Key('library-retry')));
    expect(harness.session.error, isNull);
    expect(find.text('No scenarios yet'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('library-nav-adventures')));
    expect(find.text('No adventures yet'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('library-nav-drafts')));
    expect(find.text('No drafts yet'), findsOneWidget);
    expect(harness.gateway.calls, isEmpty);
    expect(harness.gateway.discoveries, isEmpty);
  });

  testWidgets(
    'recovery and settings notices do not block library navigation or restart work',
    (tester) async {
      final harness = await _harness(tester);
      final session = StoryYouSession(
        timelines: harness.repo,
        journal: harness.repo,
        catalog: harness.repo.scenarios,
        drafts: harness.repo.scenarios,
        gateway: harness.gateway,
        secrets: harness.secrets,
        preferencesStore: harness.preferencesStore,
        preferences: harness.session.preferences,
        engine: harness.session.engine,
        interruptedRequests: 2,
        settingsNotice: 'Check your saved provider settings.',
        onClose: () async {},
      );
      addTearDown(session.dispose);
      await tester.runAsync(session.refresh);
      await _open(tester, session);
      expect(find.textContaining('2 unfinished generations'), findsOneWidget);
      expect(find.text('Check your saved provider settings.'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('library-nav-adventures')));
      await _show(tester, find.text('No adventures yet'));
      expect(find.text('No adventures yet'), findsOneWidget);
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(session.adventures, isEmpty);
    },
  );

  testWidgets(
    '320-pixel library supports enlarged text and accessible section switching',
    (tester) async {
      final harness = await _harness(tester);
      tester.view.physicalSize = const Size(320, 700);
      final semantics = tester.ensureSemantics();
      try {
        await _open(tester, harness.session, textScale: 2);
        await _show(tester, find.byKey(const Key('library-mode-all')));
        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel('Discover'), findsWidgets);
        await _tap(tester, find.byKey(const Key('library-nav-adventures')));
        await _show(tester, find.text('No adventures yet'));
        expect(tester.takeException(), isNull);
        await _tap(tester, find.byKey(const Key('library-nav-drafts')));
        await _show(tester, find.text('No drafts yet'));
        expect(tester.takeException(), isNull);
        await _tap(tester, find.byKey(const Key('library-nav-discover')));
        await _show(
          tester,
          find.byKey(const Key('scenario-options-ui:archive')),
        );
        expect(tester.takeException(), isNull);
        expect(harness.gateway.calls, isEmpty);
      } finally {
        semantics.dispose();
      }
    },
  );
}
