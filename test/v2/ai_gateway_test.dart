import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/infrastructure/ai/ai_transport.dart';
import 'package:storyloom/v2/infrastructure/ai/provider_gateway.dart';
import 'package:storyloom/v2/infrastructure/ai/secure_ai_settings.dart';

// Flutter's test binding normally intercepts HTTP; this explicit override
// enables only the loopback server test below.
final class _LoopbackHttpOverrides extends HttpOverrides {}

final class _Secrets implements AiSecretStore {
  final values = <String, String>{};
  @override
  Future<String?> read(AiProfile profile) async => values[profile.credentialScope];
  @override
  Future<void> write(AiProfile profile, String key) async {
    values[profile.credentialScope] = key;
  }
  @override
  Future<void> delete(AiProfile profile) async {
    values.remove(profile.credentialScope);
  }
}

typedef _Reply = FutureOr<AiWireResponse> Function(AiWireRequest, AiCancellation);

final class _Transport implements AiTransport {
  _Transport(this.replies);
  final List<_Reply> replies;
  final requests = <AiWireRequest>[];
  @override
  Future<AiWireResponse> send(AiWireRequest request, AiCancellation cancellation) async {
    requests.add(request);
    if (replies.isEmpty) throw StateError('Unexpected API request');
    return await replies.removeAt(0)(request, cancellation);
  }
}

String _sse(Object value) => 'data: ${jsonEncode(value)}\r\n\r\n';

String _delta(String text) => _sse({
  'choices': [{'index': 0, 'delta': {'content': text}, 'finish_reason': null}],
});

String _stop([String reason = 'stop']) => _sse({
  'choices': [{'index': 0, 'delta': {}, 'finish_reason': reason}],
});

AiWireResponse _response(String text, {int status = 200,
  Map<String, String>? headers, void Function()? onClose}) => AiWireResponse(
  status: status, headers: headers ?? {'content-type': 'text/event-stream'},
  // Deliberately split every byte, including multi-byte Unicode.
  body: Stream.fromIterable(utf8.encode(text).map((byte) => [byte])),
  close: onClose ?? () {},
);

TypeMatcher<AiFailure> _failure(AiFailureKind kind) =>
    isA<AiFailure>().having((e) => e.kind, 'kind', kind);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final openRouter = AiProfile(
    id: 'free', provider: AiProvider.openRouter, model: 'openrouter/free',
    freeOnly: true, includeStreamUsage: true,
  );
  final gemini = AiProfile(id: 'google', provider: AiProvider.gemini,
    model: 'gemini-3.5-flash-lite', supportsJson: true);
  late _Secrets secrets;
  late AiCancellation cancel;

  AiRequest request(AiProfile profile, {
    int maxAttempts = 1, int budget = 8000,
    AiOutput output = AiOutput.text,
    Duration timeout = const Duration(seconds: 10),
  }) => AiRequest(id: 'turn-1', profile: profile, task: AiTask.narration,
    messages: [
      AiMessage(AiRole.system, 'Narrate the world.'),
      AiMessage(AiRole.user, 'Open the door.'),
    ], inputTokenBudget: budget, output: output,
    maxAttempts: maxAttempts, timeout: timeout);

  setUp(() async {
    secrets = _Secrets();
    await secrets.write(openRouter, 'test-router-key');
    await secrets.write(gemini, 'test-google-key');
    cancel = AiCancellation();
  });

  test('OpenRouter preserves the free router ID, streams UTF-8 and reports usage', () async {
    var closed = 0;
    final transport = _Transport([
      (_, _) => _response(': heartbeat\r\n\r\n'
        '${_delta('Hello ')}${_delta('世界 🌙')}${_stop()}'
        '${_sse({'choices': [], 'usage': {
          'prompt_tokens': 13, 'completion_tokens': 5, 'total_tokens': 18,
        }})}data: [DONE]\r\n\r\n', onClose: () => closed++),
    ]);
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    final events = await gateway.generate(request(openRouter), cancel).toList();
    expect(events.whereType<AiDelta>().map((e) => e.text).join(), 'Hello 世界 🌙');
    final completed = events.whereType<AiCompleted>().single;
    expect(completed.text, 'Hello 世界 🌙');
    expect(completed.usage.totalTokens, 18);
    expect(completed.attempts, 1);
    expect(closed, 1);
    final wire = transport.requests.single;
    expect(wire.uri.toString(), 'https://openrouter.ai/api/v1/chat/completions');
    expect(wire.headers['Authorization'], 'Bearer test-router-key');
    final body = jsonDecode(wire.body!) as Map;
    expect(body['model'], 'openrouter/free');
    expect(body['stream_options'], {'include_usage': true});
    expect(wire.body, isNot(contains('test-router-key')));
  });

  test('Gemini uses native request format and ignores thought parts', () async {
    final transport = _Transport([
      (_, _) => _response(_sse({
        'candidates': [{
          'content': {'parts': [
            {'text': 'Private reasoning', 'thought': true},
            {'text': '{"event": "door"}'},
          ]}, 'finishReason': 'STOP',
        }],
        'usageMetadata': {'promptTokenCount': 10, 'candidatesTokenCount': 4,
          'totalTokenCount': 14},
      })),
    ]);
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    final events = await gateway.generate(
      request(gemini, output: AiOutput.jsonObject), cancel,
    ).toList();
    expect(events.whereType<AiCompleted>().single.text, '{"event": "door"}');
    expect(events.whereType<AiCompleted>().single.usage.inputTokens, 10);
    final wire = transport.requests.single;
    expect(wire.uri.path, '/v1beta/models/gemini-3.5-flash-lite:streamGenerateContent');
    expect(wire.uri.queryParameters, {'alt': 'sse'});
    expect(wire.headers['x-goog-api-key'], 'test-google-key');
    expect(wire.uri.toString(), isNot(contains('test-google-key')));
    final body = jsonDecode(wire.body!) as Map;
    expect(body['generationConfig']['responseMimeType'], 'application/json');
    expect(body['systemInstruction']['parts'][0]['text'], 'Narrate the world.');
  });

  test('slash-containing model ID never changes Groq destination', () async {
    final profile = AiProfile(id: 'groq', provider: AiProvider.groq,
      model: 'vendor/model');
    await secrets.write(profile, 'groq-test');
    final transport = _Transport([(_, _) => _response('${_delta('OK')}${_stop()}')]);
    await ProviderGateway(secrets: secrets, transport: transport)
        .generate(request(profile), cancel).toList();
    expect(transport.requests.single.uri.host, 'api.groq.com');
    expect((jsonDecode(transport.requests.single.body!) as Map)['model'], 'vendor/model');
  });

  test('DeepSeek and explicitly configured local custom endpoints keep their destinations', () async {
    final deep = AiProfile(id: 'deep', provider: AiProvider.deepSeek, model: 'deepseek-chat');
    final local = AiProfile(id: 'local', provider: AiProvider.custom, model: 'local/model',
      customBaseUrl: 'http://127.0.0.1:11434/v1/chat/completions');
    await secrets.write(deep, 'deep-test');
    final transport = _Transport([
      (_, _) => _response('${_delta('OK')}${_stop()}'),
      (_, _) => _response('${_delta('OK')}${_stop()}'),
    ]);
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    await gateway.generate(request(deep), cancel).toList();
    await gateway.generate(request(local), cancel).toList();
    expect(transport.requests.first.uri.toString(), 'https://api.deepseek.com/v1/chat/completions');
    expect(transport.requests.last.uri.toString(), 'http://127.0.0.1:11434/v1/chat/completions');
    expect(transport.requests.last.headers.containsKey('Authorization'), isFalse);
  });

  test('invalid endpoint, insecure credential and free-only paid model fail closed', () async {
    expect(() => AiProfile(id: 'x', provider: AiProvider.custom, model: 'm',
      customBaseUrl: 'http://example.com/v1'), throwsFormatException);
    expect(() => AiProfile(id: 'x', provider: AiProvider.custom, model: 'm',
      customBaseUrl: 'https://user:password@example.com/v1'), throwsFormatException);
    expect(() => AiProfile(id: 'x', provider: AiProvider.gemini, model: 'm',
      customBaseUrl: 'https://example.com/v1'), throwsFormatException);
    expect(() => AiProfile(id: 'x', provider: AiProvider.openRouter,
      model: 'vendor/paid', freeOnly: true), throwsFormatException);
    final local = AiProfile(id: 'local', provider: AiProvider.custom, model: 'm',
      customBaseUrl: 'http://localhost:8080/v1');
    await secrets.write(local, 'should-not-leave');
    final transport = _Transport([]);
    await expectLater(ProviderGateway(secrets: secrets, transport: transport)
      .generate(request(local), cancel).toList(),
      throwsA(_failure(AiFailureKind.invalidRequest)));
    expect(transport.requests, isEmpty);
  });

  test('endpoint-scoped keys do not leak across providers or edited custom URLs', () async {
    final a = AiProfile(id: 'custom', provider: AiProvider.custom,
      model: 'm', customBaseUrl: 'https://one.example/v1');
    final b = AiProfile(id: 'custom', provider: AiProvider.custom,
      model: 'm', customBaseUrl: 'https://two.example/v1');
    final sameEndpoint = AiProfile(id: 'custom', provider: AiProvider.custom,
      model: 'other-model', customBaseUrl: 'https://one.example/v1');
    await secrets.write(a, 'one-secret');
    expect(await secrets.read(b), isNull);
    expect(await secrets.read(sameEndpoint), 'one-secret');
    expect(jsonEncode(a.toJson()), isNot(contains('one-secret')));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = AiProfileStore(prefs);
    await store.save([a, gemini]);
    expect(store.load().map((p) => p.id), ['custom', 'google']);
    expect(store.load().first.base, a.base);
    expect(prefs.getString('storyloom.v2.ai.profiles'), isNot(contains('one-secret')));
    await secrets.delete(a);
    expect(await secrets.read(sameEndpoint), isNull);
  });

  test('input budget, missing credentials, unsupported JSON make no request', () async {
    final transport = _Transport([]);
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    await expectLater(gateway.generate(request(openRouter, budget: 1), cancel).toList(),
      throwsA(_failure(AiFailureKind.budget)));
    await expectLater(gateway.generate(request(openRouter, output: AiOutput.jsonObject), cancel).toList(),
      throwsA(_failure(AiFailureKind.unsupported)));
    await secrets.delete(openRouter);
    await expectLater(gateway.generate(request(openRouter), cancel).toList(),
      throwsA(_failure(AiFailureKind.authentication)));
    expect(transport.requests, isEmpty);
  });

  test('bounded optional retry happens before deltas and uses same profile', () async {
    final transport = _Transport([
      (_, _) => _response('', status: 429, headers: {'retry-after': '0'}),
      (_, _) => _response('${_delta('Recovered')}${_stop()}'),
    ]);
    final events = await ProviderGateway(secrets: secrets, transport: transport)
        .generate(request(openRouter, maxAttempts: 2), cancel).toList();
    expect(events.whereType<AiCompleted>().single.attempts, 2);
    expect(transport.requests.map((r) => r.uri.host).toSet(), {'openrouter.ai'});
  });

  test('default requests do not retry and long retry-after stays visible', () async {
    final transport = _Transport([
      (_, _) => _response('', status: 429, headers: {'retry-after': '120'}),
      (_, _) => _response('', status: 429, headers: {'retry-after': '120'}),
    ]);
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    final rate = isA<AiFailure>()
        .having((e) => e.kind, 'kind', AiFailureKind.rateLimited)
        .having((e) => e.retryAfter, 'retryAfter', const Duration(seconds: 120));
    await expectLater(gateway.generate(request(openRouter), cancel).toList(), throwsA(rate));
    await expectLater(gateway.generate(request(openRouter, maxAttempts: 3), cancel).toList(), throwsA(rate));
    expect(transport.requests, hasLength(2));
  });

  test('partial stream failure never retries and never emits completion', () async {
    final transport = _Transport([(_, _) => _response(
      '${_delta('Partial')}${_sse({'error': {'code': 503, 'message': 'secret raw error'}})}',
    )]);
    final events = <AiStreamEvent>[];
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    Future<void> consume() async {
      await for (final event in gateway.generate(request(openRouter, maxAttempts: 3), cancel)) {
        events.add(event);
      }
    }
    await expectLater(consume(), throwsA(_failure(AiFailureKind.unavailable)));
    expect(events.whereType<AiDelta>().single.text, 'Partial');
    expect(events.whereType<AiCompleted>(), isEmpty);
    expect(transport.requests, hasLength(1));
  });

  test('missing stop, length, malformed JSON and policy block fail without completion', () async {
    final transport = _Transport([
      (_, _) => _response(_delta('Partial')),
      (_, _) => _response('${_delta('Partial')}${_stop('length')}'),
      (_, _) => _response('data: {bad json}\n\n'),
      (_, _) => _response(_stop('content_filter')),
      (_, _) => _response(_sse({'promptFeedback': {'blockReason': 'SAFETY'}})),
      (_, _) => _response(_stop()),
    ]);
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    for (final kind in [AiFailureKind.truncated, AiFailureKind.truncated,
      AiFailureKind.protocol, AiFailureKind.policy]) {
      await expectLater(gateway.generate(request(openRouter, maxAttempts: 3), cancel).toList(),
        throwsA(_failure(kind)));
    }
    await expectLater(gateway.generate(request(gemini), cancel).toList(),
      throwsA(_failure(AiFailureKind.policy)));
    await expectLater(gateway.generate(request(openRouter), cancel).toList(),
      throwsA(_failure(AiFailureKind.empty)));
    expect(transport.requests, hasLength(6));
  });

  test('explicit HTTP policy block is typed, sanitized and never retried', () async {
    final transport = _Transport([(_, _) => _response(
      jsonEncode({'error': {'code': 'content_filter', 'message': 'raw secret'}}),
      status: 400, headers: {'content-type': 'application/json'},
    )]);
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    await expectLater(gateway.generate(request(openRouter, maxAttempts: 3), cancel).toList(),
      throwsA(_failure(AiFailureKind.policy)
        .having((e) => e.toString(), 'message', isNot(contains('raw secret')))));
    expect(transport.requests, hasLength(1));
  });

  test('invalid JSON-mode output is rejected after provider stop', () async {
    final transport = _Transport([(_, _) => _response(_sse({
      'candidates': [{'content': {'parts': [{'text': 'not JSON'}]},
        'finishReason': 'STOP'}],
    }))]);
    await expectLater(ProviderGateway(secrets: secrets, transport: transport)
      .generate(request(gemini, output: AiOutput.jsonObject), cancel).toList(),
      throwsA(_failure(AiFailureKind.protocol)));
  });

  test('cancellation during stalled stream closes transport and discards completion', () async {
    var closed = false;
    final source = StreamController<List<int>>();
    source.onListen = () => source.add(utf8.encode(_delta('Draft')));
    final transport = _Transport([(_, _) => AiWireResponse(
      status: 200, headers: {}, body: source.stream, close: () {
        if (!closed) {
          closed = true;
          unawaited(source.close());
        }
      },
    )]);
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    final seen = <AiStreamEvent>[];
    Future<void> consume() async {
      await for (final event in gateway.generate(request(openRouter), cancel)) {
        seen.add(event);
        if (event is AiDelta) cancel.cancel();
      }
    }
    await expectLater(consume(), throwsA(_failure(AiFailureKind.cancelled)));
    expect(closed, isTrue);
    expect(seen.whereType<AiCompleted>(), isEmpty);
  });

  test('pre-cancelled request consumes no quota; deadline aborts stalled transport', () async {
    final transport = _Transport([]);
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    cancel.cancel();
    await expectLater(gateway.generate(request(openRouter), cancel).toList(),
      throwsA(_failure(AiFailureKind.cancelled)));
    expect(transport.requests, isEmpty);
    var aborted = false;
    final stalled = _Transport([(_, token) {
      final pending = Completer<AiWireResponse>();
      token.onCancel(() {
        aborted = true;
        pending.completeError(const AiFailure(AiFailureKind.cancelled));
      });
      return pending.future;
    }]);
    await expectLater(ProviderGateway(secrets: secrets, transport: stalled)
      .generate(request(openRouter, timeout: const Duration(milliseconds: 100)), AiCancellation())
      .toList(), throwsA(_failure(AiFailureKind.timeout)));
    expect(aborted, isTrue);
  });

  test('discovery filters free models and paginates Gemini text-generation models', () async {
    AiWireResponse models(Object data) => _response(jsonEncode(data),
      headers: {'content-type': 'application/json'});
    final transport = _Transport([
      (_, _) => models({'data': [
        {'id': 'vendor/paid'}, {'id': 'vendor/model:free', 'context_length': 8192},
        {'id': 'openrouter/free'},
      ]}),
      (_, _) => models({'models': [
        {'name': 'models/embed', 'supportedGenerationMethods': ['embedContent']},
        {'name': 'models/gemini-a', 'supportedGenerationMethods': ['generateContent'],
          'inputTokenLimit': 8192},
      ], 'nextPageToken': 'next'}),
      (_, _) => models({'models': [
        {'name': 'models/gemini-b', 'supportedGenerationMethods': ['generateContent']},
      ]}),
    ]);
    final gateway = ProviderGateway(secrets: secrets, transport: transport);
    expect((await gateway.discover(openRouter, cancel)).map((m) => m.id),
      ['openrouter/free', 'vendor/model:free']);
    expect((await gateway.discover(gemini, cancel)).map((m) => m.id),
      ['gemini-a', 'gemini-b']);
    expect(transport.requests.last.uri.queryParameters['pageToken'], 'next');
  });

  test('real HTTP transport refuses redirects instead of forwarding a request', () async {
    await HttpOverrides.runWithHttpOverrides(() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    var calls = 0;
    final subscription = server.listen((incoming) async {
      calls++;
      incoming.response.statusCode = 307;
      incoming.response.headers.set('location',
        'http://127.0.0.1:${server.port}/other');
      await incoming.response.close();
    });
    try {
      final profile = AiProfile(id: 'local', provider: AiProvider.custom, model: 'm',
        customBaseUrl: 'http://127.0.0.1:${server.port}/v1');
      await expectLater(ProviderGateway(secrets: secrets)
        .generate(request(profile), cancel).toList(),
        throwsA(_failure(AiFailureKind.invalidRequest)));
      expect(calls, 1);
    } finally {
      await subscription.cancel();
      await server.close(force: true);
    }
    }, _LoopbackHttpOverrides());
  });
}
