import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/turn_journal.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/scenario_package.dart';
import 'package:storyloom/v2/infrastructure/session_preferences_store.dart';
import 'package:storyloom/v2/infrastructure/sqlite_timeline_repository.dart';
import 'package:storyloom/v2/presentation/adventure_backup_page.dart';
import 'package:storyloom/v2/presentation/material_compat.dart';
import 'package:storyloom/v2/presentation/scenario_file_access.dart';
import 'package:storyloom/v2/presentation/storyloom_session.dart';

// Run only through tool/m13_android_acceptance.py on a disposable emulator.
// Flutter operates its production page; the host observes and operates the
// actual Android DocumentsUI. Neither side replaces a platform method channel.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final runId = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  SharedPreferences.setPrefix('storyloom.m13.ui.$runId.');

  testWidgets(
    'native saved documents can be chosen, reviewed and restored independently',
    (tester) async {
      expect(Platform.isAndroid, isTrue);
      expect(
        const bool.fromEnvironment('M13_NATIVE_AUTOMATION'),
        isTrue,
        reason: 'Use the emulator-only native UI acceptance helper.',
      );
      final fixture = await tester.runAsync(() => _UiFixture.create(runId));
      expect(fixture, isNotNull);
      final native = fixture!;
      addTearDown(native.close);
      final bridge = await tester.runAsync(() => _NativeUiBridge.create(runId));
      expect(bridge, isNotNull);
      final commands = bridge!;
      addTearDown(commands.close);
      try {
        await tester.pumpWidget(
          MaterialApp(home: V2AdventureBackupPage(session: native.session)),
        );
        await tester.pumpAndSettle();
        expect(native.gateway.calls, 2);
        final originalHeads = await tester.runAsync(
          () async => {
            for (final head in await native.repo.list())
              head.id: canonicalJson(head.state.toJson()),
          },
        );
        expect(originalHeads!.length, 2);

        final saved = await _operateBackup(
          tester,
          commands,
          button: 'exportAdventureBackup',
          operation: 'save',
        );
        expect(saved.name, endsWith('.storyloom-backup'));
        await _pumpUntil(
          tester,
          () => find.byKey(const Key('backupNotice')).evaluate().isNotEmpty,
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('backupNotice'))).data,
          contains('Adventure backup saved'),
        );
        expect(find.byKey(const Key('backupError')), findsNothing);

        final chosen = await _operateBackup(
          tester,
          commands,
          button: 'chooseAdventureBackup',
          operation: 'open',
        );
        expect(chosen.name, saved.name);
        await _pumpUntil(
          tester,
          () =>
              find.byKey(const Key('backupPreviewTitle')).evaluate().isNotEmpty,
        );
        expect(find.text('Native chooser archive'), findsOneWidget);
        expect(find.text('2 timelines · 2 saved turns'), findsOneWidget);
        expect((await tester.runAsync(native.repo.list))!.length, 2);
        expect(native.gateway.calls, 2);

        await _operateBackup(
          tester,
          commands,
          button: 'chooseAdventureBackup',
          operation: 'cancel',
        );
        await _pumpUntil(
          tester,
          () => find
              .text('No file selected. Nothing was restored.')
              .evaluate()
              .isNotEmpty,
        );
        expect(find.byKey(const Key('backupPreviewTitle')), findsOneWidget);
        expect((await tester.runAsync(native.repo.list))!.length, 2);

        final restore = find.byKey(const Key('confirmAdventureRestore'));
        await tester.ensureVisible(restore);
        await tester.pump();
        await tester.tap(restore);
        await _pumpUntil(
          tester,
          () => find
              .byKey(const Key('openRestoredAdventure'))
              .evaluate()
              .isNotEmpty,
        );
        expect(find.byKey(const Key('backupError')), findsNothing);
        final allHeads = await tester.runAsync(native.repo.list);
        expect(allHeads!.length, 4);
        final restored = allHeads
            .where((head) => !originalHeads.containsKey(head.id))
            .toList();
        expect(restored.length, 2);
        expect(restored.map((head) => head.adventureId).toSet().length, 1);
        expect(restored.first.adventureId, isNot('native-ui-original'));
        for (final head in allHeads) {
          if (originalHeads.containsKey(head.id)) {
            expect(canonicalJson(head.state.toJson()), originalHeads[head.id]);
          } else {
            expect(
              originalHeads.values,
              contains(canonicalJson(head.state.toJson())),
            );
          }
        }
        expect(native.gateway.calls, 2);
        expect(native.gateway.discoveries, 0);

        // This second round trip uses the unmodified production scenario
        // adapter and codec, including the real .storyloom extension.
        const files = NativeScenarioFileAccess();
        final scenarioBytes = Uint8List.fromList(
          utf8.encode(
            const ScenarioPackageCodec().encode(
              ScenarioPackage(scenario: native.scenario),
            ),
          ),
        );
        final scenarioSaved = await tester.runAsync(() async {
          final step = await commands.begin(
            operation: 'save',
            slot: 'scenario',
          );
          final results = await Future.wait<Object?>([
            files.saveScenario(
              fileName: 'storyloom-m13-ui-$runId.storyloom',
              bytes: scenarioBytes,
            ),
            step.finish(),
          ], eagerError: true).timeout(const Duration(minutes: 2));
          expect(results.first, isTrue);
          return results.last! as _NativeUiReply;
        });
        expect(scenarioSaved!.name, endsWith('.storyloom'));
        final selectedScenario = await tester.runAsync(() async {
          final step = await commands.begin(
            operation: 'open',
            slot: 'scenario',
          );
          final results = await Future.wait<Object?>([
            files.pickScenario(),
            step.finish(),
          ], eagerError: true).timeout(const Duration(minutes: 2));
          final picked = results.first as ScenarioPickedFile?;
          expect(picked, isNotNull);
          final reply = results.last! as _NativeUiReply;
          expect(reply.name, scenarioSaved.name);
          expect(picked!.name, scenarioSaved.name);
          final bytes = await readScenarioFile(
            picked,
            maxBytes: ScenarioPackageCodec.maxBytes,
          );
          return const ScenarioPackageCodec().decodeBytes(bytes);
        });
        expect(
          canonicalJson(selectedScenario!.scenario.toJson()),
          canonicalJson(native.scenario.toJson()),
        );
        expect(native.gateway.calls, 2);
        expect(native.gateway.discoveries, 0);
        expect(tester.takeException(), isNull);
        binding.reportData = {
          'nativeUi': 'passed',
          'backupTimelines': 2,
          'restoredTimelines': 2,
          'acceptedFixtureNarrations': 2,
          'extraNarrations': 0,
          'keyboardRotation': 'manual-not-run',
        };
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.runAsync(() async {
          try {
            await native.close();
          } finally {
            await commands.close();
          }
        });
      }
    },
    timeout: const Timeout(Duration(minutes: 10)),
  );
}

Future<_NativeUiReply> _operateBackup(
  WidgetTester tester,
  _NativeUiBridge bridge, {
  required String button,
  required String operation,
}) async {
  final finder = find.byKey(Key(button));
  await tester.ensureVisible(finder);
  await tester.pump();
  final step = await tester.runAsync(
    () => bridge.begin(operation: operation, slot: 'backup'),
  );
  await tester.tap(finder);
  await tester.pump();
  final reply = await tester.runAsync(step!.finish);
  await tester.pump();
  return reply!;
}

Future<void> _pumpUntil(WidgetTester tester, bool Function() condition) async {
  final watch = Stopwatch()..start();
  while (!condition()) {
    if (watch.elapsed > const Duration(seconds: 30)) {
      throw StateError(
        'The production backup page did not reach its expected state.',
      );
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final class _NativeUiReply {
  const _NativeUiReply(this.name);
  final String? name;
}

final class _NativeUiBridge {
  _NativeUiBridge(this.runId, this.command, this.response);
  final String runId;
  final File command;
  final File response;
  int _step = 0;

  static Future<_NativeUiBridge> create(String runId) async {
    final directory = await getApplicationSupportDirectory();
    final bridge = _NativeUiBridge(
      runId,
      File(p.join(directory.path, 'm13-ui-command.json')),
      File(p.join(directory.path, 'm13-ui-response.json')),
    );
    await bridge.close();
    return bridge;
  }

  Future<_NativeUiStep> begin({
    required String operation,
    required String slot,
  }) async {
    if (!{'save', 'open', 'cancel'}.contains(operation) ||
        !{'backup', 'scenario'}.contains(slot)) {
      throw StateError('Invalid native UI acceptance step.');
    }
    if (await response.exists()) await response.delete();
    final step = ++_step;
    final temporary = File('${command.path}.tmp');
    await temporary.writeAsString(
      jsonEncode({
        'version': 1,
        'runId': runId,
        'step': step,
        'operation': operation,
        'slot': slot,
      }),
      flush: true,
    );
    await temporary.rename(command.path);
    return _NativeUiStep(this, step);
  }

  Future<void> close() async {
    for (final file in [
      command,
      response,
      File('${command.path}.tmp'),
      File('${response.path}.tmp'),
    ]) {
      if (await file.exists()) await file.delete();
    }
  }
}

final class _NativeUiStep {
  const _NativeUiStep(this.bridge, this.step);
  final _NativeUiBridge bridge;
  final int step;

  Future<_NativeUiReply> finish() async {
    final watch = Stopwatch()..start();
    while (watch.elapsed < const Duration(minutes: 2)) {
      if (await bridge.response.exists()) {
        if (await bridge.response.length() > 2048) {
          throw StateError('Native UI response exceeds its limit.');
        }
        final value = jsonDecode(await bridge.response.readAsString());
        if (value is Map &&
            value['version'] == 1 &&
            value['runId'] == bridge.runId &&
            value['step'] == step) {
          if (value['result'] != 'ok') {
            throw StateError(
              'The host could not complete the observed native UI step.',
            );
          }
          final name = value['name'];
          if (name != null && (name is! String || name.length > 200)) {
            throw StateError('Native UI response has an invalid filename.');
          }
          return _NativeUiReply(name as String?);
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    throw TimeoutException(
      'No completion from the native UI acceptance helper.',
    );
  }
}

final class _UiFixture {
  _UiFixture(
    this.directory,
    this.repo,
    this.session,
    this.gateway,
    this.scenario,
    this.preferences,
  );
  final Directory directory;
  final SqliteTimelineRepository repo;
  final StoryloomSession session;
  final _LocalNarration gateway;
  final ScenarioDefinition scenario;
  final SharedPreferences preferences;
  Future<void>? _closing;

  static Future<_UiFixture> create(String runId) async {
    final directory = await Directory.systemTemp.createTemp(
      'storyloom-m13-ui-',
    );
    SqliteTimelineRepository? repo;
    StoryloomSession? session;
    try {
      repo = await SqliteTimelineRepository.open(
        path: p.join(directory.path, 'native-ui.db'),
      );
      final preferences = await SharedPreferences.getInstance();
      final gateway = _LocalNarration();
      final scenario = _scenario(runId);
      final profile = AiProfile(
        id: 'm13-ui-local',
        provider: AiProvider.custom,
        model: 'local-fixture-only',
        customBaseUrl: 'https://m13-ui.invalid/v1',
      );
      session = StoryloomSession(
        timelines: repo,
        journal: repo,
        catalog: repo.scenarios,
        drafts: repo.scenarios,
        gateway: gateway,
        secrets: _NoSecrets(),
        preferencesStore: SharedSessionPreferencesStore(preferences),
        preferences: SessionPreferences(profile: profile),
        backups: repo.backups,
      );
      await repo.scenarios.publishScenario(
        definition: scenario,
        expectedLatestRevision: 0,
      );
      await repo.create(
        timelineId: 'native-ui-original',
        scenario: scenario,
        mode: ExperienceMode.story,
        playerName: 'Native UI tester',
        randomSeed: 31,
      );
      await session.engine.submit(
        TurnIntent(
          requestId: 'native-ui-opening',
          sourceId: 'native-ui-original',
          expectedHead: 0,
          action: PlayerAction.opening(),
          profile: profile,
        ),
      );
      await repo.fork(
        parentId: 'native-ui-original',
        revision: 1,
        newTimelineId: 'native-ui-branch',
      );
      await session.engine.submit(
        TurnIntent(
          requestId: 'native-ui-branch-turn',
          sourceId: 'native-ui-branch',
          expectedHead: 1,
          action: PlayerAction.wait(5),
          profile: profile,
        ),
      );
      await session.refresh();
      return _UiFixture(
        directory,
        repo,
        session,
        gateway,
        scenario,
        preferences,
      );
    } catch (_) {
      if (session != null) {
        await session.close();
        session.dispose();
      } else {
        await repo?.close();
      }
      await directory.delete(recursive: true);
      rethrow;
    }
  }

  Future<void> close() => _closing ??= () async {
    try {
      await session.close();
      session.dispose();
    } finally {
      try {
        for (final key in preferences.getKeys().toList()) {
          expect(await preferences.remove(key), isTrue);
        }
      } finally {
        await directory.delete(recursive: true);
      }
    }
  }();
}

final class _NoSecrets implements AiSecretStore {
  @override
  Future<String?> read(AiProfile profile) async => null;
  @override
  Future<void> write(AiProfile profile, String key) =>
      throw StateError('No credentials in native UI acceptance.');
  @override
  Future<void> delete(AiProfile profile) =>
      throw StateError('No credentials in native UI acceptance.');
}

final class _LocalNarration implements AiGateway {
  int calls = 0;
  int discoveries = 0;
  @override
  Stream<AiStreamEvent> generate(
    AiRequest request,
    AiCancellation cancellation,
  ) async* {
    cancellation.check();
    calls++;
    final text = 'Synthetic accepted scene $calls. The archive waits.';
    yield AiDelta(text);
    yield AiCompleted(
      text: text,
      usage: const AiUsage(totalTokens: 8),
      attempts: 1,
      estimatedInputTokens: 20,
    );
  }

  @override
  Future<List<AiModel>> discover(
    AiProfile profile,
    AiCancellation cancellation,
  ) async {
    discoveries++;
    throw StateError('Native document acceptance must not discover providers.');
  }
}

ScenarioDefinition _scenario(String runId) => ScenarioDefinition(
  id: 'm13:ui:$runId',
  revision: 1,
  title: 'Native chooser archive',
  rating: AudienceRating.general,
  rpgEnabled: false,
  actors: [
    ScenarioEntity(
      id: 'guide',
      name: 'Guide',
      source: const {
        'character': {
          'ageYears': 28,
          'initialLocationId': 'hall',
          'public': {'description': 'A synthetic archive guide.'},
        },
      },
    ),
  ],
  locations: [ScenarioEntity(id: 'hall', name: 'Hall', source: const {})],
  source: const {
    'description': 'A synthetic fixture for native file acceptance.',
    'opening_scene': 'The archive opens.',
    'rules': 'Respect the player.',
    'experience': {'entryLocationId': 'hall'},
  },
);
