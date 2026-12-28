import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/ui/theme.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/turn_journal.dart';
import 'package:storyloom/v2/domain/adventure_backup.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/presentation/adventure_backup_files.dart';
import 'package:storyloom/v2/presentation/adventure_backup_page.dart';
import 'package:storyloom/v2/presentation/material_compat.dart';
import 'package:storyloom/v2/presentation/reader_page.dart';
import 'package:storyloom/v2/presentation/scenario_file_access.dart';

import 'presentation_test_support.dart';

final class _Files implements AdventureBackupFiles {
  ScenarioPickedFile? picked;
  bool saved = true;
  final writes = <Uint8List>[];

  @override
  Future<ScenarioPickedFile?> pickBackup() async => picked;
  @override
  Future<bool> saveBackup({
    required String fileName,
    required Uint8List bytes,
  }) async {
    expect(fileName, endsWith('.storyloom-backup'));
    writes.add(Uint8List.fromList(bytes));
    return saved;
  }
}

ScenarioPickedFile _picked(Uint8List bytes) => ScenarioPickedFile(
  name: 'saved.storyloom-backup',
  declaredSize: bytes.length,
  openRead: () => Stream.value(bytes),
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 200; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 20));
    if (find.byType(LinearProgressIndicator).evaluate().isEmpty &&
        find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      await tester.pumpAndSettle();
      return;
    }
  }
  fail('The local backup operation did not settle.');
}

Future<void> _reveal(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  final scrollable = find.byType(Scrollable).first;
  tester.state<ScrollableState>(scrollable).position.jumpTo(0);
  await tester.pump();
  await tester.scrollUntilVisible(target, 300, scrollable: scrollable);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await _reveal(tester, key);
  expect(target.hitTestable(), findsOneWidget);
  await tester.tap(target);
  await _settle(tester);
}

Future<({PresentationHarness harness, AdventureBackup backup, Uint8List bytes})>
_fixture(WidgetTester tester, {bool mature = false}) async {
  final fixture = (await tester.runAsync(() async {
    final scenario = presentationScenario(
      rating: mature ? AudienceRating.mature : AudienceRating.general,
    );
    final harness = await createPresentationHarness(scenarios: [scenario]);
    final profile = AiProfile(
      id: 'PRIVATE_PROFILE_METADATA',
      provider: AiProvider.openRouter,
      model: 'openrouter/free',
    );
    await harness.secrets.write(profile, 'PRIVATE_PROVIDER_KEY');
    final root = await harness.session.createAdventure(
      scenario,
      mode: ExperienceMode.story,
      playerName: 'Reader',
      adultOptIn: mature,
    );
    await harness.session.engine.submit(
      TurnIntent(
        requestId: 'backup-ui-opening',
        sourceId: root.id,
        expectedHead: 0,
        action: PlayerAction.opening(),
        profile: profile,
      ),
    );
    final branch = await harness.repo.fork(
      parentId: root.id,
      revision: 1,
      newTimelineId: 'backup-ui-branch',
    );
    await harness.session.refresh();
    final backup = await harness.repo.backups.exportAdventure(branch.id);
    harness.gateway.calls.clear();
    return (
      harness: harness,
      backup: backup,
      bytes: Uint8List.fromList(
        utf8.encode(const AdventureBackupCodec().encode(backup)),
      ),
    );
  }))!;
  addTearDown(() => tester.runAsync(fixture.harness.close));
  return fixture;
}

Future<void> _mount(
  WidgetTester tester,
  PresentationHarness harness,
  _Files files, {
  double scale = 1,
  bool nativeCodec = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: V2AdventureBackupPage(
        session: harness.session,
        files: files,
        decodeBackup: nativeCodec
            ? decodeAdventureBackup
            : (bytes) async => const AdventureBackupCodec().decodeBytes(bytes),
        encodeBackup: nativeCodec
            ? encodeAdventureBackup
            : (backup) async => Uint8List.fromList(
                utf8.encode(const AdventureBackupCodec().encode(backup)),
              ),
      ),
    ),
  );
  await _settle(tester);
}

void main() {
  testWidgets(
    'backup preview is read-only and confirmation restores an isolated adventure with no AI',
    (tester) async {
      final fixture = await _fixture(tester);
      final harness = fixture.harness;
      final original = canonicalJson(fixture.backup.toJson());
      final files = _Files()..picked = _picked(fixture.bytes);
      await _mount(tester, harness, files, nativeCodec: true);
      await _tap(tester, 'chooseAdventureBackup');
      expect(find.byKey(const Key('backupPreviewTitle')), findsOneWidget);
      expect(harness.session.adventures, hasLength(2));
      expect(harness.gateway.calls, isEmpty);
      files.picked = null;
      await _tap(tester, 'chooseAdventureBackup');
      expect(find.byKey(const Key('backupPreviewTitle')), findsOneWidget);
      expect(harness.session.adventures, hasLength(2));
      await _tap(tester, 'confirmAdventureRestore');
      expect(harness.session.adventures, hasLength(4));
      expect(find.byKey(const Key('confirmAdventureRestore')), findsNothing);
      final stillOriginal = (await tester.runAsync(
        () => harness.repo.backups.exportAdventure(
          fixture.backup.selectedTimelineId,
        ),
      ))!;
      expect(canonicalJson(stillOriginal.toJson()), original);
      await _tap(tester, 'openRestoredAdventure');
      expect(find.byType(V2ReaderPage), findsOneWidget);
      expect(
        find.text('The guide waits for your next decision.'),
        findsOneWidget,
      );
      expect(harness.gateway.calls, isEmpty);
      expect(harness.gateway.discoveries, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'explicit save exports every branch without provider data and cancellation is honest',
    (tester) async {
      final fixture = await _fixture(tester);
      final files = _Files();
      await _mount(tester, fixture.harness, files, nativeCodec: true);
      expect(files.writes, isEmpty);
      await _tap(tester, 'exportAdventureBackup');
      expect(files.writes, hasLength(1));
      final text = utf8.decode(files.writes.single);
      expect(text, isNot(contains('PRIVATE_PROVIDER_KEY')));
      expect(text, isNot(contains('PRIVATE_PROFILE_METADATA')));
      final exported = const AdventureBackupCodec().decode(text);
      expect(exported.timelines, hasLength(2));
      expect(exported.turnCount, 1);
      expect(find.textContaining('Adventure backup saved'), findsOneWidget);
      files.saved = false;
      await _tap(tester, 'exportAdventureBackup');
      expect(find.textContaining('Save cancelled.'), findsOneWidget);
      expect(fixture.harness.session.adventures, hasLength(2));
      expect(fixture.harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'invalid or oversized selection clears an old preview before restore',
    (tester) async {
      final fixture = await _fixture(tester);
      final files = _Files()..picked = _picked(fixture.bytes);
      await _mount(tester, fixture.harness, files);
      await _tap(tester, 'chooseAdventureBackup');
      files.picked = _picked(Uint8List.fromList([0xff, 0xfe]));
      await _tap(tester, 'chooseAdventureBackup');
      expect(find.byKey(const Key('backupError')), findsOneWidget);
      expect(find.byKey(const Key('confirmAdventureRestore')), findsNothing);
      var opened = false;
      files.picked = ScenarioPickedFile(
        name: 'too-large.json',
        declaredSize: AdventureBackupCodec.maxBytes + 1,
        openRead: () {
          opened = true;
          return const Stream.empty();
        },
      );
      await _tap(tester, 'chooseAdventureBackup');
      expect(opened, isFalse);
      expect(fixture.harness.session.adventures, hasLength(2));
      expect(fixture.harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'immutable scenario collision reports a conflict without replacing local content',
    (tester) async {
      final fixture = await _fixture(tester);
      final target = (await tester.runAsync(
        () => createPresentationHarness(
          scenarios: [presentationScenario(title: 'Different local scenario')],
        ),
      ))!;
      addTearDown(() => tester.runAsync(target.close));
      final files = _Files()..picked = _picked(fixture.bytes);
      await _mount(tester, target, files);
      await _tap(tester, 'chooseAdventureBackup');
      await _tap(tester, 'confirmAdventureRestore');
      expect(find.textContaining('different local content'), findsOneWidget);
      expect(target.session.adventures, isEmpty);
      expect(
        target.session.catalogEntries.single.title,
        'Different local scenario',
      );
      expect(target.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'mature restore requires fresh consent and stays usable at320px with enlarged text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fixture = await _fixture(tester, mature: true);
      final files = _Files()..picked = _picked(fixture.bytes);
      await _mount(tester, fixture.harness, files, scale: 1.6);
      await _tap(tester, 'chooseAdventureBackup');
      await _reveal(tester, 'confirmAdventureRestore');
      final confirm = find.byKey(const Key('confirmAdventureRestore'));
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await _tap(tester, 'backupAdultConsent');
      expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
      await _tap(tester, 'confirmAdventureRestore');
      expect(fixture.harness.session.adventures, hasLength(4));
      expect(fixture.harness.gateway.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
