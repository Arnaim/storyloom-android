import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/presentation/material_compat.dart';
import 'package:storyloom/v2/presentation/scenario_editor_page.dart';
import 'package:storyloom/v2/presentation/scenario_file_access.dart';

import 'presentation_test_support.dart';

final class _Files implements ScenarioFileAccess {
  ScenarioPickedFile? artwork;
  int artworkChoices = 0;

  @override
  Future<ScenarioPickedFile?> pickArtwork() async {
    artworkChoices++;
    return artwork;
  }

  @override
  Future<ScenarioPickedFile?> pickScenario() async => null;
  @override
  Future<bool> saveScenario({
    required String fileName,
    required Uint8List bytes,
  }) async => false;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 200; i++) {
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
  fail('The editor did not finish its local operation.');
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  // enterText schedules enabled/disabled state changes without rendering a
  // frame. Tap the current control, including after an asynchronous store edit.
  await tester.pump();
  await tester.ensureVisible(finder);
  await tester.pump();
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
  addTearDown(() => tester.runAsync(harness.close));
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(430, 900);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return harness;
}

Future<void> _open(
  WidgetTester tester,
  PresentationHarness harness,
  String draftId, {
  _Files? files,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: V2ScenarioEditorPage(
        session: harness.session,
        draftId: draftId,
        files: files,
      ),
    ),
  );
  await _settle(tester);
}

void main() {
  testWidgets(
    'basic edits preserve complete source and publish an immutable revision',
    (tester) async {
      final scenario = presentationScenario(
        rpgEnabled: true,
        source: {
          'cover_art': 'assets/covers/scenario1.jpg',
          'rules': 'Keep this exact rule.',
          'forks': [
            {'id': 'later', 'label': 'Later', 'leadsTo': 'PRIVATE_FUTURE'},
          ],
          'worldSimulation': {
            'timedEvents': [
              {
                'id': 'bell',
                'dueMinute': 60,
                'facts': {'bell': 'heard'},
              },
            ],
          },
          'rpg': {
            'resources': [
              {'id': 'focus', 'label': 'Focus', 'initial': 2, 'max': 5},
            ],
          },
        },
      );
      final harness = await _harness(tester, scenario: scenario);
      final draft = (await tester.runAsync(
        () => harness.session.creator.edit(
          draftId: 'draft:edit',
          scenarioId: scenario.id,
          revision: 1,
        ),
      ))!;
      final adventure = (await tester.runAsync(
        () => harness.session.createAdventure(
          scenario,
          mode: ExperienceMode.story,
          playerName: 'Reader',
        ),
      ))!;
      await _open(tester, harness, draft.draftId);
      await tester.enterText(
        find.byKey(const ValueKey('editor-title')),
        'A revised archive',
      );
      await tester.enterText(
        find.byKey(const ValueKey('editor-description')),
        'A changed public description.',
      );
      await _tap(tester, find.byKey(const ValueKey('save-draft')));
      final saved = (await tester.runAsync(
        () => harness.session.drafts.getDraft(draft.draftId),
      ))!;
      expect(saved.document['title'], 'A revised archive');
      expect(saved.document['source'], {
        ...scenario.source,
        'description': 'A changed public description.',
      });
      expect(saved.document['actors'], scenario.toJson()['actors']);
      expect(
        (await tester.runAsync(
          () => harness.session.catalog.getScenario(scenario.id),
        ))!.revision,
        1,
      );
      await _tap(tester, find.byKey(const ValueKey('publish-draft')));
      expect(find.textContaining('Published revision 2.'), findsOneWidget);
      final published = (await tester.runAsync(
        () => harness.session.catalog.getScenario(scenario.id),
      ))!;
      expect(published.revision, 2);
      expect(published.title, 'A revised archive');
      expect(
        (await tester.runAsync(
          () => harness.session.timelines.scenarioFor(adventure.id),
        ))!.toJson(),
        scenario.toJson(),
      );
      expect(
        (await tester.runAsync(
          () => harness.session.drafts.getDraft(draft.draftId),
        ))!.isPublished,
        isTrue,
      );
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'incomplete drafts save while validation and publication show field diagnostics',
    (tester) async {
      final harness = await _harness(tester);
      final draft = (await tester.runAsync(
        () => harness.session.creator.create(
          draftId: 'draft:incomplete',
          scenarioId: 'custom:incomplete',
        ),
      ))!;
      await _open(tester, harness, draft.draftId);
      await tester.enterText(
        find.byKey(const ValueKey('editor-title')),
        'Temporary',
      );
      await tester.enterText(find.byKey(const ValueKey('editor-title')), '');
      await tester.enterText(
        find.byKey(const ValueKey('editor-description')),
        'Unfinished, but worth saving.',
      );
      await _tap(tester, find.byKey(const ValueKey('save-draft')));
      final saved = (await tester.runAsync(
        () => harness.session.drafts.getDraft(draft.draftId),
      ))!;
      expect(saved.document['title'], '');
      expect(saved.version, 2);
      await _tap(tester, find.byKey(const ValueKey('validate-draft')));
      expect(find.byKey(const ValueKey('validation-issues')), findsOneWidget);
      expect(find.textContaining(r'$.title:'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('publish-draft')));
      expect(
        (await tester.runAsync(
          () => harness.session.catalog.listScenarioRevisions(
            'custom:incomplete',
          ),
        )),
        isEmpty,
      );
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'entity edits, additions, reordering and removal retain stable identities and private source',
    (tester) async {
      final original = presentationScenario();
      final scenario = presentationScenario(
        actors: [
          ...original.actors,
          ScenarioEntity(
            id: 'visitor',
            name: 'Bo',
            source: {'description': 'A visitor.'},
          ),
        ],
      );
      final harness = await _harness(tester, scenario: scenario);
      final draft = (await tester.runAsync(
        () => harness.session.creator.edit(
          draftId: 'draft:entities',
          scenarioId: scenario.id,
        ),
      ))!;
      await _open(tester, harness, draft.draftId);
      await _tap(tester, find.text('Characters'));
      await _tap(tester, find.byKey(const ValueKey('edit-guide')));
      await tester.enterText(
        find.byKey(const ValueKey('entity-name')),
        'Ari renamed',
      );
      await tester.enterText(
        find.byKey(const ValueKey('entity-description')),
        'An updated public description.',
      );
      await _tap(tester, find.byKey(const ValueKey('apply-entity')));
      await _tap(tester, find.byKey(const ValueKey('down-guide')));
      await _tap(tester, find.byKey(const ValueKey('add-actors')));
      await tester.enterText(
        find.byKey(const ValueKey('entity-name')),
        'A new companion',
      );
      await _tap(tester, find.byKey(const ValueKey('apply-entity')));
      await _tap(tester, find.byKey(const ValueKey('save-draft')));
      var saved = (await tester.runAsync(
        () => harness.session.drafts.getDraft(draft.draftId),
      ))!;
      final actors = saved.document['actors'] as List;
      expect(actors.map((row) => (row as Map)['id']).take(2), [
        'visitor',
        'guide',
      ]);
      final guide = actors[1] as Map;
      expect(guide['name'], 'Ari renamed');
      final character = (guide['source'] as Map)['character'] as Map;
      expect(character['ageYears'], 17);
      expect(character['secrets'], ['PRIVATE_ACTOR_SECRET']);
      expect(
        (character['public'] as Map)['description'],
        'An updated public description.',
      );
      final newId = (actors.last as Map)['id'] as String;
      expect(newId, isNot(anyOf('guide', 'visitor')));
      await _tap(tester, find.byKey(ValueKey('remove-$newId')));
      await _tap(tester, find.widgetWithText(FilledButton, 'Remove'));
      await _tap(tester, find.byKey(const ValueKey('save-draft')));
      saved = (await tester.runAsync(
        () => harness.session.drafts.getDraft(draft.draftId),
      ))!;
      expect(
        (saved.document['actors'] as List).map((row) => (row as Map)['id']),
        ['visitor', 'guide'],
      );
      expect(saved.document['source'], scenario.source);
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'advanced source rejects duplicate JSON and retains fields during valid edits',
    (tester) async {
      final scenario = presentationScenario(
        source: {
          'forks': [
            {'id': 'raw', 'label': 'Future', 'opening_scene': 'PRIVATE_BRANCH'},
          ],
        },
      );
      final harness = await _harness(tester, scenario: scenario);
      final draft = (await tester.runAsync(
        () => harness.session.creator.edit(
          draftId: 'draft:source',
          scenarioId: scenario.id,
        ),
      ))!;
      await _open(tester, harness, draft.draftId);
      await _tap(tester, find.text('Advanced'));
      await _tap(tester, find.byKey(const ValueKey('edit-structured-source')));
      final originalText = tester
          .widget<TextField>(find.byKey(const ValueKey('structured-json')))
          .controller!
          .text;
      expect(jsonDecode(originalText), scenario.source);
      await tester.enterText(
        find.byKey(const ValueKey('structured-json')),
        '{"rules":"one","rules":"two"}',
      );
      await _tap(tester, find.byKey(const ValueKey('apply-json')));
      expect(
        find.textContaining('No changes have been applied.'),
        findsOneWidget,
      );
      final changed = <String, Object?>{
        ...scenario.source,
        'worldSimulation': {
          'timedEvents': [
            {
              'id': 'bell',
              'dueMinute': 40,
              'facts': {'bell': 'heard'},
            },
          ],
        },
      };
      await tester.enterText(
        find.byKey(const ValueKey('structured-json')),
        jsonEncode(changed),
      );
      await _tap(tester, find.byKey(const ValueKey('apply-json')));
      await _tap(tester, find.byKey(const ValueKey('save-draft')));
      final saved = (await tester.runAsync(
        () => harness.session.drafts.getDraft(draft.draftId),
      ))!;
      expect(saved.document['source'], changed);
      expect(saved.document['actors'], scenario.toJson()['actors']);
      await _tap(tester, find.byKey(const ValueKey('validate-draft')));
      expect(find.textContaining('Validation passed.'), findsOneWidget);
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a draft conflict preserves local edits and can save a separate copy',
    (tester) async {
      final harness = await _harness(tester);
      final draft = (await tester.runAsync(
        () => harness.session.creator.edit(
          draftId: 'draft:conflict',
          scenarioId: 'ui:archive',
        ),
      ))!;
      await _open(tester, harness, draft.draftId);
      await tester.enterText(
        find.byKey(const ValueKey('editor-title')),
        'My unsaved version',
      );
      await tester.runAsync(
        () => harness.session.creator.save(
          draft.update(title: 'Concurrent editor'),
          expectedVersion: draft.version,
        ),
      );
      await tester.pump();
      expect(
        tester
            .widget<OutlinedButton>(find.byKey(const ValueKey('save-draft')))
            .onPressed,
        isNotNull,
        reason:
            'Unsaved local edits enable Save before the stale-version attempt.',
      );
      await _tap(tester, find.byKey(const ValueKey('save-draft')));
      expect(find.textContaining('newer saved version'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('editor-title')))
            .controller!
            .text,
        'My unsaved version',
      );
      expect(
        (await tester.runAsync(
          () => harness.session.drafts.getDraft(draft.draftId),
        ))!.document['title'],
        'Concurrent editor',
      );
      await _tap(tester, find.text('Save as copy'));
      final drafts = (await tester.runAsync(
        () => harness.session.drafts.listDrafts(),
      ))!;
      final copy = drafts.singleWhere(
        (value) => value.draftId != draft.draftId,
      );
      expect(copy.scenarioId, isNot(draft.scenarioId));
      expect(copy.baseRevision, 0);
      expect(copy.document['title'], 'My unsaved version');
      expect(copy.document['source'], draft.document['source']);
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'back navigation guards unsaved changes and Save and leave persists them',
    (tester) async {
      final harness = await _harness(tester);
      final draft = (await tester.runAsync(
        () => harness.session.creator.edit(
          draftId: 'draft:leave',
          scenarioId: 'ui:archive',
        ),
      ))!;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => V2ScenarioEditorPage(
                        session: harness.session,
                        draftId: draft.draftId,
                      ),
                    ),
                  ),
                  child: const Text('Open editor'),
                ),
              ),
            ),
          ),
        ),
      );
      await _tap(tester, find.text('Open editor'));
      await tester.enterText(
        find.byKey(const ValueKey('editor-title')),
        'Saved before leaving',
      );
      await _tap(tester, find.byType(BackButton));
      expect(find.text('Leave without saving?'), findsOneWidget);
      await _tap(tester, find.text('Keep editing'));
      expect(find.byKey(const ValueKey('editor-title')), findsOneWidget);
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.text('Save and leave'));
      expect(find.text('Open editor'), findsOneWidget);
      expect(
        (await tester.runAsync(
          () => harness.session.drafts.getDraft(draft.draftId),
        ))!.document['title'],
        'Saved before leaving',
      );
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'structured source remains usable with enlarged text and a keyboard on a narrow phone',
    (tester) async {
      final harness = await _harness(tester);
      tester.view.physicalSize = const Size(320, 700);
      final draft = (await tester.runAsync(
        () => harness.session.creator.edit(
          draftId: 'draft:narrow-source',
          scenarioId: 'ui:archive',
        ),
      ))!;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.6),
              viewInsets: const EdgeInsets.only(bottom: 240),
            ),
            child: child!,
          ),
          home: V2ScenarioEditorPage(
            session: harness.session,
            draftId: draft.draftId,
          ),
        ),
      );
      await _settle(tester);
      await _tap(tester, find.text('Advanced'));
      await _tap(tester, find.byKey(const ValueKey('edit-structured-source')));
      expect(tester.takeException(), isNull);
      final changed = {
        ...((draft.document['source']) as Map<String, Object?>),
        'rules': 'A rule entered on a narrow phone.',
      };
      await tester.enterText(
        find.byKey(const ValueKey('structured-json')),
        jsonEncode(changed),
      );
      await tester.pumpAndSettle();
      final apply = find.byKey(const ValueKey('apply-json'));
      await tester.ensureVisible(apply);
      await tester.pumpAndSettle();
      expect(apply.hitTestable(), findsOneWidget);
      await _tap(tester, apply);
      await _tap(tester, find.byKey(const ValueKey('save-draft')));
      final saved = (await tester.runAsync(
        () => harness.session.drafts.getDraft(draft.draftId),
      ))!;
      expect(saved.document['source'], changed);
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'image selection cancellation is inert and selected bytes attach and remove explicitly',
    (tester) async {
      final harness = await _harness(tester);
      final draft = (await tester.runAsync(
        () => harness.session.creator.edit(
          draftId: 'draft:art',
          scenarioId: 'ui:archive',
        ),
      ))!;
      final files = _Files();
      await _open(tester, harness, draft.draftId, files: files);
      await _tap(tester, find.text('Artwork'));
      await _tap(tester, find.byKey(const ValueKey('choose-cover_art')));
      expect(files.artworkChoices, 1);
      expect(
        tester
            .widget<OutlinedButton>(find.byKey(const ValueKey('save-draft')))
            .onPressed,
        isNull,
      );
      final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGOQ908EAAFgANDhdqufAAAAAElFTkSuQmCC',
      );
      files.artwork = ScenarioPickedFile(
        name: 'selected.png',
        declaredSize: bytes.length,
        openRead: () =>
            Stream.fromIterable([bytes.sublist(0, 20), bytes.sublist(20)]),
      );
      await _tap(tester, find.byKey(const ValueKey('choose-cover_art')));
      await _tap(tester, find.byKey(const ValueKey('save-draft')));
      final attached = (await tester.runAsync(
        () => harness.session.drafts.assetsForDraft(draft.draftId),
      ))!;
      expect(attached, hasLength(1));
      expect(attached.single.bytes, bytes);
      var saved = (await tester.runAsync(
        () => harness.session.drafts.getDraft(draft.draftId),
      ))!;
      expect(
        (saved.document['source'] as Map)['cover_art'],
        'scenario-asset:${attached.single.id}',
      );
      await _tap(tester, find.byKey(const ValueKey('remove-cover_art')));
      await _tap(tester, find.byKey(const ValueKey('save-draft')));
      expect(
        (await tester.runAsync(
          () => harness.session.drafts.assetsForDraft(draft.draftId),
        )),
        isEmpty,
      );
      saved = (await tester.runAsync(
        () => harness.session.drafts.getDraft(draft.draftId),
      ))!;
      expect(
        (saved.document['source'] as Map).containsKey('cover_art'),
        isFalse,
      );
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
