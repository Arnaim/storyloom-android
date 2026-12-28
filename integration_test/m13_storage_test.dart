import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/scenario_catalog.dart';
import 'package:storyloom/v2/application/session_preferences.dart';
import 'package:storyloom/v2/application/turn_journal.dart';
import 'package:storyloom/v2/application/turn_orchestrator.dart';
import 'package:storyloom/v2/domain/adventure_backup.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_assets.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/scenario_package.dart';
import 'package:storyloom/v2/domain/world_state.dart';
import 'package:storyloom/v2/infrastructure/ai/secure_ai_settings.dart';
import 'package:storyloom/v2/infrastructure/session_preferences_store.dart';
import 'package:storyloom/v2/infrastructure/sqlite_timeline_repository.dart';

// This target intentionally does not start the app's normal composition root:
// it must never open a player's database or preferences. All storage adapters
// and platform plugins below are real. Only completed narration is supplied
// locally; m13_transport_test.dart covers actual HTTP/SSE transport separately.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final runId = DateTime.now().microsecondsSinceEpoch.toRadixString(36);

  // The pinned Android plugin supports prefix filtering before getInstance.
  // Production stores keep their real fixed logical keys, while native reads
  // and writes are restricted to this test run's physical key prefix.
  SharedPreferences.setPrefix('storyloom.m13.storage.$runId.');

  setUpAll(() {
    expect(
      Platform.isAndroid,
      isTrue,
      reason:
          'Run this acceptance target on an Android device or emulator. '
          'It has no FFI, method-channel mock, or in-memory plugin fallback.',
    );
  });

  testWidgets(
    'native SQLite reopens exact history and restores independent branches',
    (tester) async {
      final database = await _NativeDatabase.create();
      addTearDown(database.dispose);
      final gateway = _LocalNarration();
      final profile = _profile('m13-$runId-history');
      final scenario = _scenario('m13:$runId:archive');
      final artwork = _artwork();
      await database.repo.scenarios.publishScenario(
        definition: scenario,
        expectedLatestRevision: 0,
        assets: [artwork],
      );
      await database.repo.create(
        timelineId: 'original',
        scenario: scenario,
        mode: ExperienceMode.livingWorld,
        playerName: 'Native reader',
        randomSeed: 19,
      );
      final opening = await _accept(
        database.repo,
        gateway,
        profile,
        timelineId: 'original',
        requestId: 'native-opening',
        action: PlayerAction.opening(),
      );
      await _accept(
        database.repo,
        gateway,
        profile,
        timelineId: 'original',
        requestId: 'native-promise',
        action: PlayerAction.say('I promise to return the volume.'),
      );
      await _accept(
        database.repo,
        gateway,
        profile,
        timelineId: 'original',
        requestId: 'native-check',
        action: PlayerAction.check('search'),
      );
      await database.repo.fork(
        parentId: 'original',
        revision: 1,
        newTimelineId: 'garden-branch',
      );
      await _accept(
        database.repo,
        gateway,
        profile,
        timelineId: 'garden-branch',
        requestId: 'native-garden',
        action: PlayerAction.move('garden'),
      );
      // This nested fork precedes its immediate parent's own fork revision.
      await database.repo.fork(
        parentId: 'garden-branch',
        revision: 0,
        newTimelineId: 'fresh-branch',
      );

      final checkpoints = <(String, int), String>{};
      final histories = <String, String>{};
      final references = await database.repo.related('original');
      for (final branch in references) {
        histories[branch.id] = canonicalJson(
          (await database.repo.history(branch.id))
              .map((turn) => turn.toJson())
              .toList(),
        );
        for (var revision = 0; revision <= branch.revision; revision++) {
          checkpoints[(branch.id, revision)] = _world(
            await database.repo.loadAt(branch.id, revision),
          );
        }
      }
      final acceptedCalls = gateway.calls;
      expect(acceptedCalls, 4);
      final originalHead = await database.repo.head('original');
      expect(
        originalHead.state.rpg!.lastOutcome!.evidenceId,
        'turn:native-check',
      );
      expect(originalHead.state.memories['promise:native-promise'], isNotNull);
      expect(originalHead.state.facts['delivery'], 'arrived');
      expect(originalHead.state.scheduled, isNotEmpty);
      expect(
        originalHead.state.knowledge.values.any((record) => record.isSecret),
        isTrue,
      );
      expect(
        () => originalHead.state.facts['tamper'] = 'changed',
        throwsUnsupportedError,
      );

      // Closing the production repository closes the native SQLite connection.
      // Reopening reuses the file, not a cached Dart WorldState or FFI database.
      await database.reopen();
      for (final entry in checkpoints.entries) {
        expect(
          _world(await database.repo.loadAt(entry.key.$1, entry.key.$2)),
          entry.value,
        );
      }
      for (final entry in histories.entries) {
        expect(
          canonicalJson(
            (await database.repo.history(entry.key))
                .map((turn) => turn.toJson())
                .toList(),
          ),
          entry.value,
        );
      }
      expect(
        canonicalJson((await database.repo.scenarioFor('original')).toJson()),
        canonicalJson(scenario.toJson()),
      );
      expect(
        (await database.repo.scenarios.assetsForScenario(
          scenario.id,
          1,
        )).single.bytes,
        artwork.bytes,
      );
      final retry = await database.repo.commit(opening.turn);
      expect(retry.alreadyCommitted, isTrue);
      expect(retry.revision, 1);
      expect((await database.repo.head('original')).revision, 3);

      // A conflicting immutable definition is rejected by the real transaction.
      await expectLater(
        database.repo.scenarios.publishScenario(
          definition: _scenario(scenario.id, title: 'Conflicting revision'),
          expectedLatestRevision: 1,
          assets: [artwork],
        ),
        throwsA(isA<ScenarioContentConflict>()),
      );
      expect(
        _world((await database.repo.head('original')).state),
        checkpoints[('original', 3)],
      );

      const codec = AdventureBackupCodec();
      final backup = await database.repo.backups.exportAdventure(
        'garden-branch',
      );
      final encoded = codec.encode(backup);
      final file = File(
        p.join(database.directory.path, 'native.storyloom-adventure.json'),
      );
      await file.writeAsBytes(utf8.encode(encoded), flush: true);
      final decoded = codec.decodeBytes(await file.readAsBytes());
      final receipt = await database.repo.backups.restore(
        decoded,
        newAdventureId: 'restored',
      );
      expect(receipt.timelineCount, 3);
      expect(receipt.turnCount, 4);
      expect(receipt.selectedTimelineId, receipt.timelineIds['garden-branch']);
      expect(gateway.calls, acceptedCalls);
      expect(await database.repo.recentRequests('restored'), isEmpty);

      await database.reopen();
      for (final entry in checkpoints.entries) {
        final restoredId = receipt.timelineIds[entry.key.$1]!;
        expect(
          _world(await database.repo.loadAt(restoredId, entry.key.$2)),
          entry.value,
        );
        expect(
          _world(await database.repo.loadAt(entry.key.$1, entry.key.$2)),
          entry.value,
        );
      }
      for (final branch in references) {
        final restored = await database.repo.head(
          receipt.timelineIds[branch.id]!,
        );
        expect(restored.adventureId, 'restored');
        expect(restored.parentId, receipt.timelineIds[branch.parentId]);
        final mapped =
            (await database.repo.history(receipt.timelineIds[branch.id]!))
                .map(
                  (turn) => {
                    ...turn.toJson(),
                    'timelineId': receipt.timelineIds.entries
                        .singleWhere((entry) => entry.value == turn.timelineId)
                        .key,
                  },
                )
                .toList();
        expect(canonicalJson(mapped), histories[branch.id]);
      }
      expect(
        codec.encode(
          await database.repo.backups.exportAdventure('garden-branch'),
        ),
        encoded,
      );
      expect(gateway.calls, acceptedCalls);

      await _accept(
        database.repo,
        gateway,
        profile,
        timelineId: receipt.timelineIds['fresh-branch']!,
        requestId: 'restored-opening',
        action: PlayerAction.opening(),
      );
      expect(
        (await database.repo.head(receipt.timelineIds['fresh-branch']!))
            .revision,
        1,
      );
      expect((await database.repo.head('fresh-branch')).revision, 0);
      expect(
        codec.encode(
          await database.repo.backups.exportAdventure('garden-branch'),
        ),
        encoded,
      );
      expect(gateway.calls, acceptedCalls + 1);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  testWidgets(
    'native preferences persist through host reload without credential fields',
    (tester) async {
      final preferences = await SharedPreferences.getInstance();
      addTearDown(() => _removeOwnedPreferences(preferences));
      final profile = _profile('m13-$runId-preferences');
      final expected = SessionPreferences(
        profile: profile,
        darkMode: false,
        extractObservations: true,
        inputTokenBudget: 4096,
        maxOutputTokens: 256,
        temperature: 0.25,
        dailyCallLimit: 12,
        dailyTokenLimit: 24000,
      );
      await SharedSessionPreferencesStore(preferences).save(expected);
      await AiProfileStore(preferences).save([profile]);

      // reload crosses the real native plugin boundary and replaces the Dart
      // cache. A fresh adapter then parses the values returned by Android.
      await preferences.reload();
      final reopenedPreferences = await SharedPreferences.getInstance();
      final loaded = await SharedSessionPreferencesStore(reopenedPreferences)
          .load();
      expect(canonicalJson(loaded.toJson()), canonicalJson(expected.toJson()));
      expect(
        canonicalJson(
          AiProfileStore(reopenedPreferences).load().single.toJson(),
        ),
        canonicalJson(profile.toJson()),
      );
      expect(loaded.profile!.credentialScope, profile.credentialScope);
      final metadata = jsonDecode(
        reopenedPreferences.getString(SharedSessionPreferencesStore.key)!,
      ) as Map;
      expect(metadata.keys, isNot(contains('apiKey')));
      expect((metadata['profile'] as Map).keys, isNot(contains('apiKey')));

      final cleared = loaded.copyWith(clearProfile: true, darkMode: true);
      await SharedSessionPreferencesStore(reopenedPreferences).save(cleared);
      await AiProfileStore(reopenedPreferences).save([]);
      await reopenedPreferences.reload();
      expect(
        (await SharedSessionPreferencesStore(
          reopenedPreferences,
        ).load()).profile,
        isNull,
      );
      expect(
        (await SharedSessionPreferencesStore(
          reopenedPreferences,
        ).load()).darkMode,
        isTrue,
      );
      expect(AiProfileStore(reopenedPreferences).load(), isEmpty);
    },
    timeout: const Timeout(Duration(seconds: 45)),
  );

  testWidgets(
    'native encrypted credentials are endpoint-bound, deletable and absent from exports',
    (tester) async {
      final id = 'm13-$runId-credentials';
      final primary = _profile(id);
      final anotherModel = _profile(id, model: 'native-alternate-model');
      final normalizedAlias = _profile(
        id,
        endpoint: 'https://m13-storage.invalid/v1/chat/completions/',
      );
      final anotherHost = _profile(
        id,
        endpoint: 'https://m13-other.invalid/v1',
      );
      final anotherPath = _profile(
        id,
        endpoint: 'https://m13-storage.invalid/other/v1',
      );
      final anotherId = _profile('$id-other');
      final anotherProvider = AiProfile(
        id: id,
        provider: AiProvider.openRouter,
        model: 'openrouter/free',
      );
      final profiles = [
        primary,
        anotherHost,
        anotherPath,
        anotherId,
        anotherProvider,
      ];
      final secrets = _nativeSecrets();
      addTearDown(() async {
        for (final profile in profiles) {
          await _nativeSecrets().delete(profile);
        }
      });
      final key = 'm13-synthetic-not-a-provider-key-$runId-primary';
      final hostKey = 'm13-synthetic-not-a-provider-key-$runId-host';
      final pathKey = 'm13-synthetic-not-a-provider-key-$runId-path';
      for (final profile in profiles) {
        expect(await secrets.read(profile), isNull);
      }
      await secrets.write(primary, '  $key  ');
      // Each adapter owns a new real FlutterSecureStorage object; no secret
      // values are cached by the production Dart adapter between these reads.
      final reopened = _nativeSecrets();
      expect(await reopened.read(primary), key);
      expect(await reopened.read(anotherModel), key);
      expect(await reopened.read(normalizedAlias), key);
      for (final profile in [
        anotherHost,
        anotherPath,
        anotherId,
        anotherProvider,
      ]) {
        expect(await reopened.read(profile), isNull);
      }
      await reopened.write(anotherHost, hostKey);
      await reopened.write(anotherPath, pathKey);
      expect(await _nativeSecrets().read(primary), key);
      expect(await _nativeSecrets().read(anotherHost), hostKey);
      expect(await _nativeSecrets().read(anotherPath), pathKey);

      final preferences = await SharedPreferences.getInstance();
      addTearDown(() => _removeOwnedPreferences(preferences));
      await SharedSessionPreferencesStore(preferences)
          .save(SessionPreferences(profile: primary));
      await AiProfileStore(preferences).save([primary, anotherId]);
      await preferences.reload();
      final preferenceBytes = canonicalJson({
        for (final entry in preferences.getKeys())
          entry: preferences.get(entry),
      });
      for (final secret in [key, hostKey, pathKey]) {
        expect(preferenceBytes, isNot(contains(secret)));
      }

      final database = await _NativeDatabase.create();
      addTearDown(database.dispose);
      final scenario = _scenario('m13:$runId:private-export');
      await database.repo.scenarios.publishScenario(
        definition: scenario,
        expectedLatestRevision: 0,
        assets: [_artwork()],
      );
      await database.repo.create(
        timelineId: 'private-original',
        scenario: scenario,
        mode: ExperienceMode.story,
        playerName: 'Native reader',
        randomSeed: 23,
      );
      final gateway = _LocalNarration();
      await _accept(
        database.repo,
        gateway,
        primary,
        timelineId: 'private-original',
        requestId: 'private-opening',
        action: PlayerAction.opening(),
      );
      await database.repo.stage(
        TurnIntent(
          requestId: 'private-unaccepted-request',
          sourceId: 'private-original',
          expectedHead: 1,
          action: PlayerAction.say('UNACCEPTED_NATIVE_ACTION'),
          profile: primary,
        ),
      );
      const codec = AdventureBackupCodec();
      final backup = await database.repo.backups.exportAdventure(
        'private-original',
      );
      final adventureText = codec.encode(backup);
      final scenarioText = const ScenarioPackageCodec().encode(backup.scenario);
      for (final exported in [adventureText, scenarioText]) {
        for (final secret in [key, hostKey, pathKey]) {
          expect(exported, isNot(contains(secret)));
        }
        expect(exported, isNot(contains(primary.id)));
        expect(exported, isNot(contains(primary.base.toString())));
        expect(exported, isNot(contains('private-unaccepted-request')));
        expect(exported, isNot(contains('UNACCEPTED_NATIVE_ACTION')));
      }
      final restored = await database.repo.backups.restore(
        codec.decode(adventureText),
        newAdventureId: 'private-restored',
      );
      expect((await database.repo.head(restored.adventureId)).revision, 1);
      expect(await database.repo.recentRequests(restored.adventureId), isEmpty);
      expect(gateway.calls, 1);
      expect(await _nativeSecrets().read(primary), key);

      // Deleting through the same profile with a new model removes only that
      // canonical endpoint's key. Other endpoint scopes continue to work.
      await _nativeSecrets().delete(anotherModel);
      expect(await _nativeSecrets().read(primary), isNull);
      expect(await _nativeSecrets().read(normalizedAlias), isNull);
      expect(await _nativeSecrets().read(anotherHost), hostKey);
      expect(await _nativeSecrets().read(anotherPath), pathKey);
      await _nativeSecrets().delete(anotherHost);
      expect(await _nativeSecrets().read(anotherHost), isNull);
      expect(await _nativeSecrets().read(anotherPath), pathKey);
      await _nativeSecrets().delete(anotherPath);
      expect(await _nativeSecrets().read(anotherPath), isNull);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}

SecureAiSecretStore _nativeSecrets() => SecureAiSecretStore(
  storage: FlutterSecureStorage(
    aOptions: const AndroidOptions(
      storageNamespace: 'storyloom_m13_storage',
      resetOnError: false,
    ),
  ),
);

Future<void> _removeOwnedPreferences(SharedPreferences preferences) async {
  // getKeys is filtered by this target's unique native prefix. Never call a
  // global clear, deleteAll, normal application startup or legacy migration.
  for (final key in preferences.getKeys().toList()) {
    expect(await preferences.remove(key), isTrue);
  }
}

AiProfile _profile(
  String id, {
  String model = 'native-local-fixture',
  String endpoint = 'https://m13-storage.invalid/v1',
}) => AiProfile(
  id: id,
  provider: AiProvider.custom,
  model: model,
  customBaseUrl: endpoint,
);

String _world(WorldState state) => canonicalJson(state.toJson());

Future<TurnOutcome> _accept(
  SqliteTimelineRepository repo,
  _LocalNarration gateway,
  AiProfile profile, {
  required String timelineId,
  required String requestId,
  required PlayerAction action,
}) async {
  final head = await repo.head(timelineId);
  final engine = TurnOrchestrator(
    timelines: repo,
    journal: repo,
    gateway: gateway,
  );
  try {
    return await engine.submit(
      TurnIntent(
        requestId: requestId,
        sourceId: timelineId,
        expectedHead: head.revision,
        action: action,
        profile: profile,
      ),
    );
  } finally {
    await engine.shutdown();
  }
}

/// Deliberate test boundary: no network, provider key, HTTP client or model.
/// It supplies a completed narration so the real engine can commit locally.
final class _LocalNarration implements AiGateway {
  int calls = 0;
  @override
  Stream<AiStreamEvent> generate(
    AiRequest request,
    AiCancellation cancellation,
  ) async* {
    calls++;
    cancellation.check();
    const text = 'The guide waits for your next decision.';
    yield const AiDelta(text);
    cancellation.check();
    yield const AiCompleted(
      text: text,
      usage: AiUsage(totalTokens: 10),
      attempts: 1,
      estimatedInputTokens: 30,
    );
  }

  @override
  Future<List<AiModel>> discover(
    AiProfile profile,
    AiCancellation cancellation,
  ) => throw StateError(
    'Native storage acceptance must not discover providers.',
  );
}

final class _NativeDatabase {
  _NativeDatabase(this.directory, this.path, this._repo);

  final Directory directory;
  final String path;
  SqliteTimelineRepository? _repo;
  SqliteTimelineRepository get repo => _repo!;

  static Future<_NativeDatabase> create() async {
    final parent = Directory(await getDatabasesPath());
    await parent.create(recursive: true);
    final directory = await parent.createTemp('storyloom-m13-storage-');
    final path = p.join(directory.path, 'native-acceptance.db');
    try {
      final repo = await SqliteTimelineRepository.open(path: path);
      return _NativeDatabase(directory, path, repo);
    } catch (_) {
      await directory.delete(recursive: true);
      rethrow;
    }
  }

  Future<void> reopen() async {
    final previous = _repo;
    _repo = null;
    await previous?.close();
    _repo = await SqliteTimelineRepository.open(path: path);
  }

  Future<void> dispose() async {
    final previous = _repo;
    _repo = null;
    try {
      await previous?.close();
    } finally {
      // Only paths created by this fixture are deleted. No default app
      // database name or player directory is ever passed to deleteDatabase.
      await deleteDatabase(path);
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    }
  }
}

ScenarioAsset _artwork() => ScenarioAsset(
  id: 'cover',
  mimeType: 'image/png',
  bytes: base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO7peWQAAAAASUVORK5CYII=',
  ),
);

ScenarioDefinition _scenario(String id, {String title = 'Native archive'}) =>
    ScenarioDefinition(
      id: id,
      revision: 1,
      title: title,
      rating: AudienceRating.general,
      rpgEnabled: true,
      actors: [
        ScenarioEntity(
          id: 'guide',
          name: 'Ari',
          source: {
            'character': {
              'ageYears': 27,
              'initialLocationId': 'hall',
              'public': {'description': 'The archive guide.'},
              'knowledge': ['The bell marks a delivery.'],
              'secrets': ['NATIVE_PRIVATE_STORY_SECRET'],
            },
          },
        ),
      ],
      locations: [
        ScenarioEntity(id: 'hall', name: 'Hall', source: {}),
        ScenarioEntity(id: 'garden', name: 'Garden', source: {}),
      ],
      source: {
        'description': 'A quiet archive.',
        'opening_scene': 'The guide waits in the hall.',
        'premise': 'Find the missing volume.',
        'rules': 'Respect the player.',
        'cover_art': 'scenario-asset:cover',
        'experience': {'entryLocationId': 'hall', 'focusActorId': 'guide'},
        'worldSimulation': {
          'timedEvents': [
            {
              'id': 'delivery',
              'dueMinute': 5,
              'facts': {'delivery': 'arrived'},
              'publicNotice': 'The delivery bell rings.',
              'witnessLocationId': 'hall',
            },
            {
              'id': 'later',
              'dueMinute': 100,
              'facts': {'later': 'pending consequence'},
            },
          ],
        },
        'rpg': {
          'resources': [
            {'id': 'energy', 'label': 'Energy', 'initial': 5, 'max': 5},
          ],
          'skills': [
            {'id': 'care', 'label': 'Care', 'modifier': 1},
          ],
          'checks': [
            {
              'id': 'search',
              'label': 'Search the catalogue',
              'skill': 'care',
              'dc': 10,
              'minutes': 5,
              'costs': {'energy': 1},
              'success': {
                'facts': {'search': 'found'},
              },
              'failure': {
                'facts': {'search': 'missed'},
              },
            },
          ],
        },
      },
    );
