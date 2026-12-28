import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/scenario_package.dart';
import 'package:storyloom/v2/presentation/material_compat.dart';
import 'package:storyloom/v2/presentation/scenario_file_access.dart';
import 'package:storyloom/v2/presentation/scenario_transfer_page.dart';

import 'presentation_test_support.dart';

final class _Files implements ScenarioFileAccess {
  ScenarioPickedFile? scenario;
  int choices = 0;
  bool saveResult = true;
  final saves = <({String name, Uint8List bytes})>[];

  @override
  Future<ScenarioPickedFile?> pickScenario() async {
    choices++;
    return scenario;
  }

  @override
  Future<ScenarioPickedFile?> pickArtwork() async => null;

  @override
  Future<bool> saveScenario({
    required String fileName,
    required Uint8List bytes,
  }) async {
    saves.add((name: fileName, bytes: Uint8List.fromList(bytes)));
    return saveResult;
  }
}

ScenarioPickedFile _picked(String text) {
  final bytes = utf8.encode(text);
  return ScenarioPickedFile(
    name: 'chosen.storyloom.json',
    declaredSize: bytes.length,
    openRead: () =>
        Stream.fromIterable([bytes.take(17).toList(), bytes.skip(17).toList()]),
  );
}

String _encoded(ScenarioDefinition scenario) =>
    const ScenarioPackageCodec().encode(ScenarioPackage(scenario: scenario));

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
  fail('The transfer page did not finish its local operation.');
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await _settle(tester);
}

Future<PresentationHarness> _harness(
  WidgetTester tester, {
  Iterable<ScenarioDefinition> scenarios = const [],
}) async {
  final harness = (await tester.runAsync(
    () => createPresentationHarness(scenarios: scenarios),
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
  _Files files, {
  ScenarioDefinition? export,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: V2ScenarioTransferPage(
        session: harness.session,
        exportScenario: export,
        files: files,
      ),
    ),
  );
  await _settle(tester);
}

void main() {
  test(
    'streaming file reads bound actual bytes and cancel an overflowing source',
    () async {
      var completedAfterOverflow = false;
      var cancelled = false;
      Stream<List<int>> source() async* {
        try {
          yield [1, 2];
          yield [3, 4];
          completedAfterOverflow = true;
          yield [5];
        } finally {
          cancelled = true;
        }
      }

      await expectLater(
        readScenarioFile(
          ScenarioPickedFile(
            name: 'small.json',
            declaredSize: 1,
            openRead: source,
          ),
          maxBytes: 3,
        ),
        throwsFormatException,
      );
      expect(completedAfterOverflow, isFalse);
      expect(cancelled, isTrue);
      var opened = false;
      await expectLater(
        readScenarioFile(
          ScenarioPickedFile(
            name: 'large.json',
            declaredSize: 4,
            openRead: () {
              opened = true;
              return const Stream.empty();
            },
          ),
          maxBytes: 3,
        ),
        throwsFormatException,
      );
      expect(opened, isFalse);
    },
  );

  test(
    'bounded reads copy chunks and reject invalid bytes before returning data',
    () async {
      Stream<List<int>> chunks() async* {
        final mutable = [1, 2];
        yield mutable;
        mutable[0] = 9;
        yield [3];
      }

      expect(
        await readScenarioFile(
          ScenarioPickedFile(name: 'file', openRead: chunks),
          maxBytes: 3,
        ),
        [1, 2, 3],
      );
      await expectLater(
        readScenarioFile(
          ScenarioPickedFile(name: 'file', openRead: () => Stream.value([256])),
          maxBytes: 3,
        ),
        throwsFormatException,
      );
      await expectLater(
        readScenarioFile(
          ScenarioPickedFile(name: 'file', openRead: () => Stream.value([-1])),
          maxBytes: 3,
        ),
        throwsFormatException,
      );
    },
  );

  testWidgets(
    'choosing a package only previews it and cancellation preserves the reviewed file',
    (tester) async {
      final harness = await _harness(tester);
      final scenario = presentationScenario(
        id: 'custom:imported',
        title: 'Imported archive',
        source: {
          'forks': [
            {
              'id': 'future',
              'label': 'Later',
              'leadsTo': 'PRIVATE_FUTURE_BRANCH',
            },
          ],
        },
      );
      final files = _Files()..scenario = _picked(_encoded(scenario));
      await _open(tester, harness, files);
      await _tap(tester, find.byKey(const ValueKey('choose-scenario-file')));
      expect(find.byKey(const ValueKey('scenario-preview')), findsOneWidget);
      expect(find.text('Imported archive'), findsOneWidget);
      expect(find.textContaining('PRIVATE_ACTOR_SECRET'), findsNothing);
      expect(find.textContaining('PRIVATE_FUTURE_BRANCH'), findsNothing);
      expect(
        (await tester.runAsync(harness.session.catalog.listScenarios)),
        isEmpty,
      );
      expect((await tester.runAsync(harness.session.timelines.list)), isEmpty);
      files.scenario = null;
      await _tap(tester, find.byKey(const ValueKey('choose-scenario-file')));
      expect(find.text('Imported archive'), findsOneWidget);
      expect(
        (await tester.runAsync(harness.session.catalog.listScenarios)),
        isEmpty,
      );
      await _tap(tester, find.byKey(const ValueKey('confirm-scenario-import')));
      expect(
        (await tester.runAsync(
          () => harness.session.catalog.getScenario(scenario.id),
        ))!.toJson(),
        scenario.toJson(),
      );
      expect((await tester.runAsync(harness.session.timelines.list)), isEmpty);
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'an identity conflict requires an explicit new copy and cannot replace stored content',
    (tester) async {
      final original = presentationScenario(title: 'Stored original');
      final incoming = presentationScenario(
        title: 'Different imported content',
      );
      final harness = await _harness(tester, scenarios: [original]);
      final files = _Files()..scenario = _picked(_encoded(incoming));
      await _open(tester, harness, files);
      await _tap(tester, find.byKey(const ValueKey('choose-scenario-file')));
      expect(find.textContaining('cannot be replaced'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('confirm-scenario-import')),
            )
            .onPressed,
        isNull,
      );
      await _tap(tester, find.byKey(const ValueKey('import-as-copy')));
      await tester.enterText(
        find.byKey(const ValueKey('copy-scenario-id')),
        'custom:separate-copy',
      );
      await _tap(tester, find.byKey(const ValueKey('confirm-scenario-import')));
      final stored = (await tester.runAsync(
        () => harness.session.catalog.getScenario(original.id),
      ))!;
      final copy = (await tester.runAsync(
        () => harness.session.catalog.getScenario('custom:separate-copy'),
      ))!;
      expect(stored.toJson(), original.toJson());
      expect(copy.revision, 1);
      expect(copy.title, incoming.title);
      expect(copy.source, incoming.source);
      expect(
        copy.actors.map((actor) => actor.id),
        incoming.actors.map((actor) => actor.id),
      );
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'confirmation uses the reviewed catalog token and refresh requires another confirmation',
    (tester) async {
      final original = presentationScenario();
      final reviewed = presentationScenario(
        revision: 3,
        title: 'Reviewed revision',
      );
      final concurrent = presentationScenario(
        revision: 2,
        title: 'Concurrent revision',
      );
      final harness = await _harness(tester, scenarios: [original]);
      final files = _Files()..scenario = _picked(_encoded(reviewed));
      await _open(tester, harness, files);
      await _tap(tester, find.byKey(const ValueKey('choose-scenario-file')));
      await tester.runAsync(
        () => harness.session.catalog.publishScenario(
          definition: concurrent,
          expectedLatestRevision: 1,
        ),
      );
      await _tap(tester, find.byKey(const ValueKey('confirm-scenario-import')));
      expect(find.textContaining('newer scenario revision'), findsOneWidget);
      expect(
        (await tester.runAsync(
          () => harness.session.catalog.listScenarioRevisions(original.id),
        )),
        [1, 2],
      );
      await _tap(tester, find.text('Refresh catalog status'));
      expect(
        (await tester.runAsync(
          () => harness.session.catalog.listScenarioRevisions(original.id),
        )),
        [1, 2],
      );
      await _tap(tester, find.byKey(const ValueKey('confirm-scenario-import')));
      expect(
        (await tester.runAsync(
          () => harness.session.catalog.getScenario(original.id),
        ))!.toJson(),
        reviewed.toJson(),
      );
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'export and clipboard use the explicitly selected revision and respect save cancellation',
    (tester) async {
      final original = presentationScenario(title: 'First edition');
      final newer = presentationScenario(revision: 2, title: 'Newer edition');
      final harness = await _harness(tester, scenarios: [original]);
      await tester.runAsync(
        () => harness.session.catalog.publishScenario(
          definition: newer,
          expectedLatestRevision: 1,
        ),
      );
      final files = _Files()..saveResult = false;
      String? clipboard;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              clipboard = (call.arguments as Map)['text'] as String;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await _open(tester, harness, files, export: original);
      expect(find.text('First edition'), findsOneWidget);
      expect(find.text('Newer edition'), findsNothing);
      await _tap(tester, find.byKey(const ValueKey('save-scenario-file')));
      expect(find.text('Export cancelled.'), findsOneWidget);
      expect(files.saves.single.name, 'first-edition-r1.storyloom.json');
      expect(
        const ScenarioPackageCodec()
            .decodeBytes(files.saves.single.bytes)
            .scenario
            .toJson(),
        original.toJson(),
      );
      files.saveResult = true;
      await _tap(tester, find.byKey(const ValueKey('save-scenario-file')));
      expect(find.text('Scenario file saved.'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('copy-scenario-json')));
      expect(
        const ScenarioPackageCodec().decode(clipboard!).scenario.toJson(),
        original.toJson(),
      );
      expect(
        (await tester.runAsync(
          () => harness.session.catalog.listScenarioRevisions(original.id),
        )),
        [1, 2],
      );
      expect((await tester.runAsync(harness.session.timelines.list)), isEmpty);
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'standalone legacy import is an explicit choice with a new custom identity',
    (tester) async {
      final harness = await _harness(tester);
      final legacy = <String, Object?>{
        'id': 7,
        'title': 'Arcanum Academy',
        'description': 'A custom legacy story.',
        'content_rating': 'mature',
        'rpg_enabled': 0,
        'is_sample': 1,
        'play_count': 4,
        'npcs': [
          {
            'name': 'Mira',
            'ageYears': 13,
            'secrets': ['RETAINED_PRIVATE_SECRET'],
          },
        ],
        'locations': [
          {'name': 'Hall', 'description': 'A room.'},
        ],
        'forks': [
          {'id': 'old', 'label': 'Future', 'leadsTo': 'RETAINED_RAW_FUTURE'},
        ],
      };
      final files = _Files()..scenario = _picked(jsonEncode(legacy));
      await _open(tester, harness, files);
      await _tap(tester, find.byKey(const ValueKey('choose-scenario-file')));
      expect(find.byKey(const ValueKey('scenario-preview')), findsNothing);
      expect(
        (await tester.runAsync(harness.session.catalog.listScenarios)),
        isEmpty,
      );
      await _tap(tester, find.text('Legacy JSON'));
      await tester.enterText(
        find.byKey(const ValueKey('legacy-scenario-id')),
        'custom:legacy-import',
      );
      await _tap(tester, find.byKey(const ValueKey('choose-scenario-file')));
      expect(find.byKey(const ValueKey('scenario-preview')), findsOneWidget);
      expect(find.textContaining('RETAINED_PRIVATE_SECRET'), findsNothing);
      expect(
        (await tester.runAsync(harness.session.catalog.listScenarios)),
        isEmpty,
      );
      await _tap(tester, find.byKey(const ValueKey('confirm-scenario-import')));
      final imported = (await tester.runAsync(
        () => harness.session.catalog.getScenario('custom:legacy-import'),
      ))!;
      expect(imported.id, isNot('legacy:arcanum-academy'));
      expect(imported.rating, AudienceRating.mature);
      expect(imported.actors.single.source['ageYears'], 13);
      expect(imported.actors.single.source['secrets'], [
        'RETAINED_PRIVATE_SECRET',
      ]);
      expect(imported.source['forks'], legacy['forks']);
      expect(imported.source.containsKey('id'), isFalse);
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'invalid and oversized selected files never create a preview or mutate the catalog',
    (tester) async {
      final harness = await _harness(tester);
      final files = _Files()
        ..scenario = _picked(
          '{"format":"storyloom.scenario","format":"duplicate"}',
        );
      await _open(tester, harness, files);
      await _tap(tester, find.byKey(const ValueKey('choose-scenario-file')));
      expect(find.byKey(const ValueKey('scenario-preview')), findsNothing);
      expect(find.byKey(const ValueKey('transfer-error')), findsOneWidget);
      var opened = false;
      files.scenario = ScenarioPickedFile(
        name: 'oversized.json',
        declaredSize: ScenarioPackageCodec.maxBytes + 1,
        openRead: () {
          opened = true;
          return const Stream.empty();
        },
      );
      await _tap(tester, find.byKey(const ValueKey('choose-scenario-file')));
      expect(opened, isFalse);
      expect(find.byKey(const ValueKey('scenario-preview')), findsNothing);
      expect(
        (await tester.runAsync(harness.session.catalog.listScenarios)),
        isEmpty,
      );
      expect(harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
