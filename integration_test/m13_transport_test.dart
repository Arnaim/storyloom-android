import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/application/ai_usage.dart';
import 'package:storyloom/v2/application/turn_journal.dart';
import 'package:storyloom/v2/application/turn_orchestrator.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/player_action.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/infrastructure/ai/ai_transport.dart';
import 'package:storyloom/v2/infrastructure/ai/budgeted_ai_gateway.dart';
import 'package:storyloom/v2/infrastructure/ai/provider_gateway.dart';
import 'package:storyloom/v2/infrastructure/ai/secure_ai_settings.dart';
import 'package:storyloom/v2/infrastructure/ai/shared_ai_usage_store.dart';
import 'package:storyloom/v2/infrastructure/sqlite_timeline_repository.dart';

const _ioTimeout = Duration(seconds: 15);
const _testTimeout = Timeout(Duration(minutes: 2));

TypeMatcher<AiFailure> _failure(AiFailureKind kind) =>
    isA<AiFailure>().having((failure) => failure.kind, 'kind', kind);

String _frame(Object value) => 'data: ${jsonEncode(value)}\n\n';

String _delta(String text) => _frame({
  'choices': [
    {
      'index': 0,
      'delta': {'content': text},
      'finish_reason': null,
    },
  ],
});

String _finish() {
  final stop = _frame({
    'choices': [
      {'index': 0, 'delta': {}, 'finish_reason': 'stop'},
    ],
  });
  final usage = _frame({
    'choices': [],
    'usage': {'prompt_tokens': 19, 'completion_tokens': 7, 'total_tokens': 26},
  });
  return '$stop${usage}data: [DONE]\n\n';
}

void _startStream(HttpResponse response) {
  response.headers.contentType = ContentType(
    'text',
    'event-stream',
    charset: 'utf-8',
  );
  response.bufferOutput = false;
}

/// Local fixture values only. The secure-store native target separately tests
/// platform credential persistence; no user credential enters this target.
final class _FixtureSecrets implements AiSecretStore {
  _FixtureSecrets([this.value]);
  String? value;

  @override
  Future<String?> read(AiProfile profile) async => value;

  @override
  Future<void> write(AiProfile profile, String key) async => value = key;

  @override
  Future<void> delete(AiProfile profile) async => value = null;
}

typedef _HttpHandler = Future<void> Function(HttpRequest request);

/// The real production HTTP client talks only to this ephemeral loopback
/// listener. Request text and credential values are never recorded or logged.
final class _NativeTransport {
  _NativeTransport._(
    this.server,
    this.preferences,
    this.handler, {
    required this.allowClientDisconnect,
  }) : instant = DateTime.now().toUtc() {
    _subscription = server.listen(
      (request) {
        paths.add(request.uri.path);
        methods.add(request.method);
        receivedCredential |=
            request.headers.value(HttpHeaders.authorizationHeader) != null ||
            request.headers.value('x-goog-api-key') != null;
        _handlers.add(_serve(request));
      },
      onError: (Object error, StackTrace stack) {
        if (!_closed) _errors.add(AsyncError(error, stack));
      },
    );
  }

  static Future<_NativeTransport> open(
    _HttpHandler handler, {
    bool allowClientDisconnect = false,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(SharedAiUsageStore.key)) {
      throw StateError('Could not prepare isolated native usage storage');
    }
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    return _NativeTransport._(
      server,
      preferences,
      handler,
      allowClientDisconnect: allowClientDisconnect,
    );
  }

  final HttpServer server;
  final SharedPreferences preferences;
  final _HttpHandler handler;
  final bool allowClientDisconnect;
  final DateTime instant;
  final paths = <String>[];
  final methods = <String>[];
  final _handlers = <Future<void>>[];
  final _errors = <AsyncError>[];
  late final StreamSubscription<HttpRequest> _subscription;
  bool receivedCredential = false;
  bool _closed = false;

  AiProfile profile({
    String id = 'native-transport',
    String model = 'fixture-model',
  }) => AiProfile(
    id: id,
    provider: AiProvider.custom,
    model: model,
    customBaseUrl: 'http://127.0.0.1:${server.port}/v1',
    includeStreamUsage: true,
  );

  BudgetedAiGateway gateway({_FixtureSecrets? secrets}) => BudgetedAiGateway(
    delegate: ProviderGateway(
      secrets: secrets ?? _FixtureSecrets(),
      transport: HttpAiTransport(),
    ),
    store: SharedAiUsageStore(preferences),
    policy: AiBudgetPolicy.new,
    // A fixed day removes midnight flakiness; socket I/O and provider request
    // deadlines still use the real device event loop.
    now: () => instant,
  );

  AiRequest request({
    String id = 'native-request',
    AiProfile? selectedProfile,
  }) => AiRequest(
    id: id,
    profile: selectedProfile ?? profile(),
    task: AiTask.narration,
    messages: [AiMessage(AiRole.user, 'Open the local fixture scene.')],
    maxOutputTokens: 64,
    timeout: const Duration(seconds: 10),
  );

  Future<void> _serve(HttpRequest request) async {
    try {
      await request.drain<void>().timeout(_ioTimeout);
      await handler(request).timeout(_ioTimeout);
      await request.response.close().timeout(_ioTimeout);
    } catch (error, stack) {
      final expectedDisconnect =
          allowClientDisconnect &&
          (error is SocketException || error is HttpException);
      if (!_closed && !expectedDisconnect) {
        _errors.add(AsyncError(error, stack));
      }
      try {
        await request.response.close().timeout(_ioTimeout);
      } catch (_) {
        // The cancellation acceptance case intentionally closes its socket.
      }
    }
  }

  Future<void> verifyServer() async {
    await Future.wait(_handlers).timeout(_ioTimeout);
    if (_errors.isNotEmpty) {
      Error.throwWithStackTrace(_errors.first.error, _errors.first.stackTrace);
    }
    expect(receivedCredential, isFalse);
  }

  Future<void> close() async {
    _closed = true;
    await Future.wait<void>([
      server.close(force: true).then<void>((_) {}).timeout(_ioTimeout),
      _subscription.cancel().timeout(_ioTimeout),
      Future.wait(_handlers).then<void>((_) {}).timeout(_ioTimeout),
      preferences
          .remove(SharedAiUsageStore.key)
          .then<void>((removed) {
            if (!removed) {
              throw StateError('Could not clear isolated native usage storage');
            }
          })
          .timeout(_ioTimeout),
    ]);
  }
}

final class _StreamCapture {
  _StreamCapture(Stream<AiStreamEvent> stream) {
    done = _collect(stream);
  }

  final firstProgress = Completer<void>();
  final events = <AiStreamEvent>[];
  Object? error;
  StackTrace? stackTrace;
  late final Future<void> done;

  Future<void> _collect(Stream<AiStreamEvent> stream) async {
    try {
      await for (final event in stream) {
        events.add(event);
        if (event is AiDelta && !firstProgress.isCompleted) {
          firstProgress.complete();
        }
      }
    } catch (failure, stack) {
      error = failure;
      stackTrace = stack;
    } finally {
      if (!firstProgress.isCompleted) firstProgress.complete();
    }
  }

  void requireSuccess() {
    if (error != null) Error.throwWithStackTrace(error!, stackTrace!);
  }
}

ScenarioDefinition _scenario() => ScenarioDefinition(
  id: 'm13:transport-fixture',
  revision: 1,
  title: 'Native transport fixture',
  rating: AudienceRating.general,
  rpgEnabled: false,
  actors: [ScenarioEntity(id: 'npc:guide', name: 'Guide', source: const {})],
  locations: [
    ScenarioEntity(id: 'location:hall', name: 'Hall', source: const {}),
  ],
  source: const {
    'opening_scene': 'A quiet hall.',
    'rules': 'Respect the player.',
  },
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // This standalone target uses the real Android preferences plugin, under a
  // unique namespace. It never calls setMockInitialValues or production clear.
  SharedPreferences.setPrefix(
    'storyloom.m13.transport.${DateTime.now().microsecondsSinceEpoch}.',
  );
  setUpAll(() {
    expect(
      Platform.isAndroid,
      isTrue,
      reason:
          'This acceptance target requires a real Android device or emulator; '
          'it has no HTTP, preferences, or SQLite platform mock.',
    );
  });

  testWidgets(
    'real socket streaming settles usage and survives adapter reopen',
    (tester) async {
      await tester.runAsync(() async {
        final release = Completer<void>();
        final native = await _NativeTransport.open((request) async {
          _startStream(request.response);
          request.response.write(_delta('A lantern '));
          await request.response.flush();
          await release.future.timeout(_ioTimeout);
          // Split an encoded multi-byte character between writes. TCP is free
          // to coalesce these writes; text must remain intact either way.
          final bytes = utf8.encode(_delta('🌙 lights the hall.'));
          final split = bytes.indexOf(0xf0) + 2;
          request.response.add(bytes.sublist(0, split));
          await request.response.flush();
          request.response.add(bytes.sublist(split));
          request.response.write(_finish());
        });
        final cancellation = AiCancellation();
        _StreamCapture? capture;
        try {
          final gateway = native.gateway();
          final request = native.request();
          capture = _StreamCapture(gateway.generate(request, cancellation));
          await capture.firstProgress.future.timeout(_ioTimeout);
          capture.requireSuccess();
          expect(
            capture.events.whereType<AiDelta>().map((event) => event.text),
            ['A lantern '],
          );
          expect(capture.events.whereType<AiCompleted>(), isEmpty);
          final active = await gateway.snapshot();
          expect(active.activeCalls, 1);
          expect(active.completedCalls, 0);

          release.complete();
          await capture.done.timeout(_ioTimeout);
          capture.requireSuccess();
          final completed = capture.events.whereType<AiCompleted>().single;
          expect(completed.text, 'A lantern 🌙 lights the hall.');
          expect(completed.attempts, 1);
          expect(completed.usage.inputTokens, 19);
          expect(completed.usage.outputTokens, 7);
          expect(completed.usage.totalTokens, 26);

          // Reload through the real plugin and construct a new store/wrapper.
          // This is adapter-reopen evidence, not an operating-system kill test.
          await native.preferences.reload();
          final reopened = native.gateway();
          final persisted = await reopened.snapshot();
          expect(persisted.reservedCalls, 1);
          expect(
            persisted.reservedTokens,
            request.estimatedInputTokens + request.maxOutputTokens,
          );
          expect(persisted.completedCalls, 1);
          expect(persisted.activeCalls, 0);
          expect(persisted.failedCalls, 0);
          expect(persisted.unknownUsageCalls, 0);
          expect(persisted.reportedUsageCalls, 1);
          expect(persisted.reportedUsage.totalTokens, 26);
          expect(native.methods, ['POST']);
          expect(native.paths, ['/v1/chat/completions']);
          await native.verifyServer();
        } finally {
          if (!release.isCompleted) release.complete();
          cancellation.cancel();
          try {
            if (capture != null) await capture.done.timeout(_ioTimeout);
          } finally {
            await native.close();
          }
        }
      });
    },
    timeout: _testTimeout,
  );

  testWidgets('cancelled real stream preserves accepted SQLite history', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final release = Completer<void>();
      var requests = 0;
      final native = await _NativeTransport.open((request) async {
        _startStream(request.response);
        if (++requests == 1) {
          request.response.write(
            _delta('The accepted opening remains.') + _finish(),
          );
        } else {
          request.response.write(_delta('A provisional interruption'));
          await request.response.flush();
          await release.future.timeout(_ioTimeout);
          // Deliberately omit the finish frame after cancellation.
        }
      }, allowClientDisconnect: true);
      Directory? directory;
      SqliteTimelineRepository? repository;
      TurnOrchestrator? engine;
      try {
        final temporary = await Directory.systemTemp.createTemp(
          'storyloom-m13-http-',
        );
        directory = temporary;
        final path = p.join(temporary.path, 'transport.db');
        final repo = await SqliteTimelineRepository.open(path: path);
        repository = repo;
        await repo.create(
          timelineId: 'native-root',
          scenario: _scenario(),
          mode: ExperienceMode.story,
          playerName: 'Player',
          randomSeed: 73,
        );
        final gateway = native.gateway();
        final orchestrator = TurnOrchestrator(
          timelines: repo,
          journal: repo,
          gateway: gateway,
        );
        engine = orchestrator;
        await orchestrator
            .submit(
              TurnIntent(
                requestId: 'native-opening',
                sourceId: 'native-root',
                expectedHead: 0,
                action: PlayerAction.opening(),
                profile: native.profile(),
              ),
            )
            .timeout(_ioTimeout);
        final before = await repo.head('native-root');
        final accepted = canonicalJson(before.state.toJson());
        final firstDraft = Completer<void>();
        final drafts = <String>[];
        final result = orchestrator
            .submit(
              TurnIntent(
                requestId: 'native-cancelled',
                sourceId: 'native-root',
                expectedHead: 1,
                action: PlayerAction.act('Look around the hall.'),
                profile: native.profile(),
              ),
              onDraft: (text) {
                drafts.add(text);
                if (!firstDraft.isCompleted) firstDraft.complete();
              },
            )
            .then<Object>(
              (outcome) => outcome,
              onError: (Object error) => error,
            );
        await Future.any([firstDraft.future, result.then<void>((_) {})])
            .timeout(_ioTimeout);
        expect(
          firstDraft.isCompleted,
          isTrue,
          reason: 'The native socket must deliver provisional text before cancellation.',
        );
        expect(drafts.join(), 'A provisional interruption');
        expect(
          (await repo.lookup('native-cancelled'))?.status,
          TurnStatus.pending,
        );
        expect((await repo.head('native-root')).revision, 1);
        expect(orchestrator.cancel('native-cancelled'), isTrue);
        expect(
          await result.timeout(_ioTimeout),
          _failure(AiFailureKind.cancelled),
        );
        release.complete();

        final after = await repo.head('native-root');
        expect(after.revision, 1);
        expect(canonicalJson(after.state.toJson()), accepted);
        expect(
          (await repo.history('native-root')).single.narration,
          'The accepted opening remains.',
        );
        expect(
          (await repo.lookup('native-cancelled'))?.status,
          TurnStatus.cancelled,
        );
        expect(await repo.pending(), isEmpty);
        final usage = await gateway.snapshot();
        expect(usage.reservedCalls, 2);
        expect(usage.completedCalls, 1);
        expect(usage.failedCalls, 1);
        expect(usage.unknownUsageCalls, 1);
        expect(usage.activeCalls, 0);
        expect(usage.reportedUsage.totalTokens, 26);

        await orchestrator.shutdown().timeout(_ioTimeout);
        engine = null;
        await repo.close();
        repository = null;
        final reopened = await SqliteTimelineRepository.open(path: path);
        repository = reopened;
        expect((await reopened.head('native-root')).revision, 1);
        expect(
          (await reopened.history('native-root')).single.narration,
          'The accepted opening remains.',
        );
        expect(
          (await reopened.lookup('native-cancelled'))?.status,
          TurnStatus.cancelled,
        );
        expect(native.paths, ['/v1/chat/completions', '/v1/chat/completions']);
        await native.verifyServer();
      } finally {
        if (!release.isCompleted) release.complete();
        try {
          await engine?.shutdown().timeout(_ioTimeout);
        } finally {
          try {
            await repository?.close();
            await directory?.delete(recursive: true);
          } finally {
            await native.close();
          }
        }
      }
    });
  }, timeout: _testTimeout);

  testWidgets(
    'HTTP 429 cooldown survives native preferences reload and blocks discovery',
    (tester) async {
      await tester.runAsync(() async {
        final native = await _NativeTransport.open((request) async {
          request.response.statusCode = HttpStatus.tooManyRequests;
          request.response.headers.set('Retry-After', '120');
          request.response.headers.contentType = ContentType.json;
          request.response.write('{"error":{"message":"local quota fixture"}}');
        });
        try {
          final gateway = native.gateway();
          await expectLater(
            gateway
                .generate(native.request(), AiCancellation())
                .toList()
                .timeout(_ioTimeout),
            throwsA(
              _failure(AiFailureKind.rateLimited).having(
                (failure) => failure.retryAfter,
                'retryAfter',
                const Duration(seconds: 120),
              ),
            ),
          );
          await native.preferences.reload();
          final reopened = native.gateway();
          final changedModel = native.profile(
            id: 'reopened-profile',
            model: 'other-fixture-model',
          );
          final persisted = await reopened.snapshot(profile: changedModel);
          // The durable ledger stores UTC epoch milliseconds, not the
          // device clock's finer microsecond precision.
          final expectedExpiry = DateTime.fromMillisecondsSinceEpoch(
            native.instant
                .add(const Duration(seconds: 120))
                .millisecondsSinceEpoch,
            isUtc: true,
          );
          expect(persisted.cooldownUntilUtc, expectedExpiry);
          expect(persisted.reservedCalls, 1);
          expect(persisted.failedCalls, 1);
          expect(persisted.unknownUsageCalls, 1);
          expect(persisted.reportedUsage.totalTokens, isNull);
          await expectLater(
            reopened
                .discover(changedModel, AiCancellation())
                .timeout(_ioTimeout),
            throwsA(_failure(AiFailureKind.rateLimited)),
          );
          await expectLater(
            reopened
                .generate(
                  native.request(id: 'blocked', selectedProfile: changedModel),
                  AiCancellation(),
                )
                .toList()
                .timeout(_ioTimeout),
            throwsA(_failure(AiFailureKind.rateLimited)),
          );
          expect((await reopened.snapshot()).reservedCalls, 1);
          expect(native.paths, ['/v1/chat/completions']);
          await native.verifyServer();
        } finally {
          await native.close();
        }
      });
    },
    timeout: _testTimeout,
  );

  testWidgets(
    'custom cleartext endpoints reject remote hosts and credentials before sockets',
    (tester) async {
      await tester.runAsync(() async {
        final native = await _NativeTransport.open((request) async {
          request.response.statusCode = HttpStatus.internalServerError;
        });
        try {
          for (final endpoint in [
            'http://192.0.2.1/v1',
            'http://example.invalid/v1',
            'http://127.0.0.1.example.invalid/v1',
          ]) {
            expect(
              () => AiProfile(
                id: 'remote-cleartext',
                provider: AiProvider.custom,
                model: 'fixture-model',
                customBaseUrl: endpoint,
              ),
              throwsFormatException,
            );
          }
          final profile = native.profile();
          expect(profile.permitsCredential, isFalse);
          await expectLater(
            SecureAiSecretStore().write(profile, 'fixture-only-key'),
            throwsA(_failure(AiFailureKind.invalidRequest)),
          );
          final gateway = native.gateway(
            secrets: _FixtureSecrets('fixture-only-key'),
          );
          await expectLater(
            gateway
                .generate(native.request(), AiCancellation())
                .toList()
                .timeout(_ioTimeout),
            throwsA(_failure(AiFailureKind.invalidRequest)),
          );
          await expectLater(
            gateway.discover(profile, AiCancellation()).timeout(_ioTimeout),
            throwsA(_failure(AiFailureKind.invalidRequest)),
          );
          expect(native.paths, isEmpty);
          await native.verifyServer();
        } finally {
          await native.close();
        }
      });
    },
    timeout: _testTimeout,
  );

  testWidgets('production HTTP transport does not follow loopback redirects', (
    tester,
  ) async {
    await tester.runAsync(() async {
      late _NativeTransport native;
      native = await _NativeTransport.open((request) async {
        if (request.uri.path == '/forwarded') {
          _startStream(request.response);
          request.response.write(
            _delta('A redirect was followed.') + _finish(),
          );
        } else {
          request.response.statusCode = HttpStatus.temporaryRedirect;
          request.response.headers.set(
            HttpHeaders.locationHeader,
            'http://127.0.0.1:${native.server.port}/forwarded',
          );
        }
      });
      try {
        await expectLater(
          native
              .gateway()
              .generate(native.request(), AiCancellation())
              .toList()
              .timeout(_ioTimeout),
          throwsA(_failure(AiFailureKind.invalidRequest)),
        );
        expect(native.paths, ['/v1/chat/completions']);
        await native.verifyServer();
      } finally {
        await native.close();
      }
    });
  }, timeout: _testTimeout);
}
