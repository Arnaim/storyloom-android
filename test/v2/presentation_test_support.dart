import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/ai_usage.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/infrastructure/sqlite_timeline_repository.dart';
import 'package:storyloom/v2/presentation/storyloom_session.dart';

ScenarioDefinition presentationScenario({
  String id = 'ui:archive',
  int revision = 1,
  String title = 'The archive',
  AudienceRating rating = AudienceRating.general,
  bool rpgEnabled = false,
  Map<String, Object?> source = const {},
  Iterable<ScenarioEntity>? actors,
  Iterable<ScenarioEntity>? locations,
}) => ScenarioDefinition(
  id: id,
  revision: revision,
  title: title,
  rating: rating,
  rpgEnabled: rpgEnabled,
  actors:
      actors ??
      [
        ScenarioEntity(
          id: 'guide',
          name: 'Ari',
          source: {
            'character': {
              'ageYears': 17,
              'initialLocationId': 'hall',
              'public': {'description': 'An archive apprentice.'},
              'secrets': ['PRIVATE_ACTOR_SECRET'],
            },
          },
        ),
      ],
  locations:
      locations ??
      [
        ScenarioEntity(
          id: 'hall',
          name: 'Hall',
          source: {'description': 'A quiet hall.'},
        ),
        ScenarioEntity(
          id: 'garden',
          name: 'Garden',
          source: {'description': 'An enclosed garden.'},
        ),
      ],
  source: {
    'description': 'Explore a quiet archive.',
    'genre': 'Mystery',
    'premise': 'An archive opens its doors.',
    'opening_scene': 'A guide waits in the hall.',
    'experience': {
      'entryLocationId': 'hall',
      'focusActorId': 'guide',
      'travelLinks': [
        {'from': 'hall', 'to': 'garden'},
      ],
    },
    ...source,
  },
);

final class MemorySessionPreferencesStore implements SessionPreferencesStore {
  MemorySessionPreferencesStore([SessionPreferences? initial])
    : value = initial ?? SessionPreferences();
  SessionPreferences value;
  bool failSave = false;
  final saves = <SessionPreferences>[];

  @override
  Future<SessionPreferences> load() async => value;
  @override
  Future<void> save(SessionPreferences preferences) async {
    if (failSave) throw const AiFailure(AiFailureKind.credentialStore);
    saves.add(preferences);
    value = preferences;
  }
}

final class MemoryAiSecrets implements AiSecretStore {
  final values = <String, String>{};
  final writes = <String>[];
  Future<void> Function()? beforeWrite;
  Future<void> Function()? beforeDelete;
  @override
  Future<String?> read(AiProfile profile) async =>
      values[profile.credentialScope];
  @override
  Future<void> write(AiProfile profile, String key) async {
    await beforeWrite?.call();
    values[profile.credentialScope] = key;
    writes.add(profile.credentialScope);
  }

  @override
  Future<void> delete(AiProfile profile) async {
    await beforeDelete?.call();
    values.remove(profile.credentialScope);
  }
}

final class PresentationGateway implements AiGateway {
  PresentationGateway({this.delegate});
  final AiGateway? delegate;
  final calls = <AiRequest>[];
  final discoveries = <AiProfile>[];
  Stream<AiStreamEvent> Function(AiRequest, AiCancellation)? onGenerate;
  Future<List<AiModel>> Function(AiProfile, AiCancellation)? onDiscover;

  @override
  Stream<AiStreamEvent> generate(
    AiRequest request,
    AiCancellation cancellation,
  ) async* {
    calls.add(request);
    cancellation.check();
    if (delegate != null) {
      yield* delegate!.generate(request, cancellation);
    } else if (onGenerate != null) {
      yield* onGenerate!(request, cancellation);
    } else {
      const reply = 'The guide waits for your next decision.';
      yield const AiDelta(reply);
      cancellation.check();
      yield const AiCompleted(
        text: reply,
        usage: AiUsage(totalTokens: 12),
        attempts: 1,
        estimatedInputTokens: 30,
      );
    }
  }

  @override
  Future<List<AiModel>> discover(
    AiProfile profile,
    AiCancellation cancellation,
  ) async {
    discoveries.add(profile);
    cancellation.check();
    if (delegate != null) return delegate!.discover(profile, cancellation);
    if (onDiscover != null) return onDiscover!(profile, cancellation);
    return const [
      AiModel(id: 'example/model:free', knownFree: true, supportsJson: true),
    ];
  }
}

final class PresentationHarness {
  PresentationHarness(
    this.directory,
    this.repo,
    this.session,
    this.gateway,
    this.secrets,
    this.preferencesStore,
  );
  final Directory directory;
  final SqliteTimelineRepository repo;
  final StoryloomSession session;
  final PresentationGateway gateway;
  final MemoryAiSecrets secrets;
  final MemorySessionPreferencesStore preferencesStore;
  bool _closed = false;

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await session.close();
    session.dispose();
    await directory.delete(recursive: true);
  }
}

Future<PresentationHarness> createPresentationHarness({
  Iterable<ScenarioDefinition>? scenarios,
  AiGateway? gateway,
  SessionPreferences? preferences,
  AiUsageMonitor? usage,
}) async {
  sqfliteFfiInit();
  final directory = await Directory.systemTemp.createTemp('storyloom-ui-');
  final repo = await SqliteTimelineRepository.open(
    factory: databaseFactoryFfiNoIsolate,
    path: p.join(directory.path, SqliteTimelineRepository.databaseName),
  );
  for (final scenario in scenarios ?? [presentationScenario()]) {
    await repo.scenarios.publishScenario(
      definition: scenario,
      expectedLatestRevision: 0,
    );
  }
  final recording = PresentationGateway(delegate: gateway);
  final secrets = MemoryAiSecrets();
  final store = MemorySessionPreferencesStore(preferences);
  final session = StoryloomSession(
    timelines: repo,
    journal: repo,
    catalog: repo.scenarios,
    drafts: repo.scenarios,
    gateway: recording,
    secrets: secrets,
    preferencesStore: store,
    preferences: store.value,
    usage: usage,
    backups: repo.backups,
  );
  await session.refresh();
  return PresentationHarness(
    directory,
    repo,
    session,
    recording,
    secrets,
    store,
  );
}
