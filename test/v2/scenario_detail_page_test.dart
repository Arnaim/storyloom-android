import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/presentation/storyyou_style.dart';
import 'package:storyyou/v2/domain/character_profile.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/presentation/reader_scene_artwork.dart';
import 'package:storyyou/v2/presentation/material_compat.dart';
import 'package:storyyou/v2/presentation/reader_page.dart';
import 'package:storyyou/v2/presentation/scenario_detail_page.dart';
import 'package:storyyou/v2/presentation/scenario_transfer_page.dart';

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
  fail('The scenario did not finish its local operation.');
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

Future<PresentationHarness> _harness(
  WidgetTester tester, {
  ScenarioDefinition? scenario,
}) async {
  final harness = (await tester.runAsync(
    () => createPresentationHarness(
      scenarios: scenario == null ? null : [scenario],
    ),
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
  PresentationHarness harness, {
  String id = 'ui:archive',
  int? revision = 1,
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
      home: V2ScenarioDetailPage(
        session: harness.session,
        scenarioId: id,
        revision: revision,
      ),
    ),
  );
  await _settle(tester);
}

void main() {
  testWidgets('built-in details show the plot, illustrated cast and starting scenario before play', (tester) async {
    final harness = await _harness(tester);
    await tester.runAsync(() async {
      await harness.repo.scenarios.installBuiltIns();
      await StoryArtBundle.available;
    });
    await _open(tester, harness, id: 'legacy:unhurried-road', revision: 3);
    await _show(tester, find.text('Plot'));
    await _tap(tester, find.byKey(const ValueKey('cast-card-npc:lyra')));
    expect(find.text('Lyra Vey'), findsWidgets);
    expect(find.byType(BottomSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await _settle(tester);
    await _show(tester, find.text('Starting scenario'));
    expect(find.text('A road without a destiny'), findsOneWidget);
    expect(harness.gateway.calls, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'exact revisions expose only public synopsis and explicit cast introductions',
    (tester) async {
      final original = presentationScenario(
        source: {
          'description': 'PUBLIC_OLD_SYNOPSIS',
          'premise': 'PRIVATE_PREMISE',
          'opening_scene': 'PRIVATE_OPENING',
          'world_description': 'PRIVATE_WORLD',
        },
      );
      final revised = presentationScenario(
        revision: 2,
        title: 'The revised archive',
        source: {'description': 'PUBLIC_NEW_SYNOPSIS'},
      );
      final harness = await _harness(tester, scenario: original);
      await tester.runAsync(
        () => harness.session.catalog.publishScenario(
          definition: revised,
          expectedLatestRevision: 1,
        ),
      );
      await _open(tester, harness);
      expect(find.text('PUBLIC_OLD_SYNOPSIS'), findsOneWidget);
      expect(find.text('PUBLIC_NEW_SYNOPSIS'), findsNothing);
      expect(find.textContaining('PRIVATE_'), findsNothing);
      await _tap(tester, find.byKey(const Key('scenario-public-cast')));
      expect(find.text('Ari'), findsOneWidget);
      expect(find.text('An archive apprentice.'), findsOneWidget);
      expect(find.textContaining('PRIVATE_'), findsNothing);
      expect(harness.session.adventures, isEmpty);
      expect(harness.gateway.calls, isEmpty);

      final revision = find.byKey(const Key('scenario-revision-1'));
      await _tap(tester, revision);
      await tester.tap(find.text('Revision 2 · Latest').last);
      await _settle(tester);
      expect(find.byKey(const Key('scenario-revision-2')), findsOneWidget);
      expect(find.text('PUBLIC_NEW_SYNOPSIS'), findsOneWidget);
      expect(find.text('PUBLIC_OLD_SYNOPSIS'), findsNothing);
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'starting creates a fresh adventure with the selected immutable revision and mode',
    (tester) async {
      final original = presentationScenario(
        source: {
          'experience': {
            'allowedModes': ['character', 'livingWorld'],
            'entryLocationId': 'hall',
            'focusActorId': 'guide',
          },
        },
      );
      final harness = await _harness(tester, scenario: original);
      final existing = (await tester.runAsync(
        () => harness.session.createAdventure(
          original,
          mode: ExperienceMode.character,
          playerName: 'Existing reader',
        ),
      ))!;
      final previous = canonicalJson(existing.state.toJson());
      await tester.runAsync(
        () => harness.session.catalog.publishScenario(
          definition: presentationScenario(revision: 2),
          expectedLatestRevision: 1,
        ),
      );
      await _open(tester, harness);
      expect(find.byKey(const Key('scenario-mode-story')), findsNothing);
      expect(find.byKey(const Key('scenario-mode-character')), findsOneWidget);
      await _tap(tester, find.byKey(const Key('scenario-mode-livingWorld')));
      await _show(tester, find.byKey(const Key('scenario-player-name')));
      await tester.enterText(
        find.byKey(const Key('scenario-player-name')),
        '  New reader  ',
      );
      await _tap(tester, find.byKey(const Key('scenario-start-adventure')));
      expect(find.byType(V2ReaderPage), findsOneWidget);
      final page = tester.widget<V2ReaderPage>(find.byType(V2ReaderPage));
      expect(page.timelineId, isNot(existing.id));
      final created = (await tester.runAsync(
        () => harness.repo.head(page.timelineId),
      ))!;
      expect(created.state.scenarioRevision, 1);
      expect(created.state.mode, ExperienceMode.livingWorld);
      expect(created.state.playerName, 'New reader');
      expect(created.revision, 0);
      expect(created.state.minute, 0);
      expect(created.state.characters, isEmpty);
      expect(created.state.actorLocations.values, everyElement(isNull));
      expect(created.state.narrative, isNull);
      expect(created.state.simulation, isNull);
      final unchanged = (await tester.runAsync(
        () => harness.repo.head(existing.id),
      ))!;
      expect(canonicalJson(unchanged.state.toJson()), previous);
      expect((await tester.runAsync(harness.repo.list))!, hasLength(2));
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'mature entry requires a name and explicit adult consent without changing character ages',
    (tester) async {
      final scenario = presentationScenario(rating: AudienceRating.mature);
      final harness = await _harness(tester, scenario: scenario);
      await _open(tester, harness);
      expect(
        find.textContaining('does not make every character an adult'),
        findsOneWidget,
      );
      expect(find.textContaining('provider’s content rules'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('scenario-start-adventure')));
      expect(find.text('Enter a name for this adventure.'), findsOneWidget);
      expect(harness.session.adventures, isEmpty);
      await _show(tester, find.byKey(const Key('scenario-player-name')));
      await tester.enterText(
        find.byKey(const Key('scenario-player-name')),
        'Reader',
      );
      await _tap(tester, find.byKey(const Key('scenario-start-adventure')));
      expect(
        find.text('Confirm the adult audience choice before starting.'),
        findsOneWidget,
      );
      expect(harness.session.adventures, isEmpty);
      await _tap(tester, find.byKey(const Key('scenario-mature-opt-in')));
      await _tap(tester, find.byKey(const Key('scenario-start-adventure')));
      final head = (await tester.runAsync(harness.repo.list))!.single;
      expect(head.state.rating, AudienceRating.mature);
      expect(head.state.adultOptIn, isTrue);
      final retained = (await tester.runAsync(
        () => harness.repo.scenarioFor(head.id),
      ))!;
      expect(scenarioCharacters(retained).single.ageYears, 17);
      expect(
        canonicalJson(retained.toJson()),
        canonicalJson(scenario.toJson()),
      );
      expect(head.revision, 0);
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'changing revision resets mature consent and adopts its allowed modes',
    (tester) async {
      final harness = await _harness(
        tester,
        scenario: presentationScenario(rating: AudienceRating.mature),
      );
      await tester.runAsync(
        () => harness.session.catalog.publishScenario(
          definition: presentationScenario(
            revision: 2,
            rating: AudienceRating.mature,
            source: {
              'experience': {
                'allowedModes': ['character'],
              },
            },
          ),
          expectedLatestRevision: 1,
        ),
      );
      await _open(tester, harness);
      await _tap(tester, find.byKey(const Key('scenario-mature-opt-in')));
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(const Key('scenario-mature-opt-in')),
            )
            .value,
        isTrue,
      );
      await _tap(tester, find.byKey(const Key('scenario-revision-1')));
      await tester.tap(find.text('Revision 2 · Latest').last);
      await _settle(tester);
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(const Key('scenario-mature-opt-in')),
            )
            .value,
        isFalse,
      );
      expect(find.byKey(const Key('scenario-mode-story')), findsNothing);
      expect(find.byKey(const Key('scenario-mode-livingWorld')), findsNothing);
      expect(
        tester
            .widget<RadioGroup<ExperienceMode>>(
              find.byType(RadioGroup<ExperienceMode>),
            )
            .groupValue,
        ExperienceMode.character,
      );
      expect(harness.session.adventures, isEmpty);
      expect(harness.gateway.calls, isEmpty);
    },
  );

  testWidgets(
    'missing revisions show a safe retry and recover with no generation',
    (tester) async {
      final harness = await _harness(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: V2ScenarioDetailPage(
            session: harness.session,
            scenarioId: 'ui:missing',
            revision: 1,
          ),
        ),
      );
      expect(find.text('Loading scenario…'), findsOneWidget);
      await _settle(tester);
      expect(find.byKey(const Key('scenario-retry')), findsOneWidget);
      expect(find.textContaining('ui:missing'), findsNothing);
      await tester.runAsync(
        () => harness.session.catalog.publishScenario(
          definition: presentationScenario(
            id: 'ui:missing',
            title: 'Recovered scenario',
          ),
          expectedLatestRevision: 0,
        ),
      );
      await _tap(tester, find.byKey(const Key('scenario-retry')));
      expect(find.text('Recovered scenario'), findsWidgets);
      expect(find.byKey(const Key('scenario-retry')), findsNothing);
      expect(harness.session.adventures, isEmpty);
      expect(harness.gateway.calls, isEmpty);
    },
  );

  testWidgets('export from an old preview retains that exact revision', (
    tester,
  ) async {
    final original = presentationScenario();
    final harness = await _harness(tester, scenario: original);
    await tester.runAsync(
      () => harness.session.catalog.publishScenario(
        definition: presentationScenario(revision: 2, title: 'New title'),
        expectedLatestRevision: 1,
      ),
    );
    await _open(tester, harness);
    await tester.tap(find.byKey(const Key('scenario-authoring-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export this revision'));
    await _settle(tester);
    final transfer = tester.widget<V2ScenarioTransferPage>(
      find.byType(V2ScenarioTransferPage),
    );
    expect(transfer.exportScenario!.revision, 1);
    expect(
      canonicalJson(transfer.exportScenario!.toJson()),
      canonicalJson(original.toJson()),
    );
    expect(harness.session.adventures, isEmpty);
    expect(harness.gateway.calls, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('entry remains scrollable at 320 pixels with enlarged text', (
    tester,
  ) async {
    final harness = await _harness(
      tester,
      scenario: presentationScenario(rating: AudienceRating.mature),
    );
    tester.view.physicalSize = const Size(320, 700);
    await _open(tester, harness, textScale: 2);
    await _show(tester, find.byKey(const Key('scenario-mode-livingWorld')));
    expect(tester.takeException(), isNull);
    await _tap(tester, find.byKey(const Key('scenario-mature-opt-in')));
    await _show(tester, find.byKey(const Key('scenario-start-adventure')));
    expect(tester.takeException(), isNull);
    await _tap(tester, find.byKey(const Key('scenario-public-cast')));
    expect(find.text('An archive apprentice.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(harness.session.adventures, isEmpty);
    expect(harness.gateway.calls, isEmpty);
  });
}
