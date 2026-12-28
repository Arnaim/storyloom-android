import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/infrastructure/ai/ai_transport.dart';
import 'package:storyloom/v2/infrastructure/ai/provider_gateway.dart';
import 'package:storyloom/v2/infrastructure/ai/provider_protocol.dart';
import 'package:storyloom/v2/infrastructure/ai/secure_ai_settings.dart';

final class _Secrets implements AiSecretStore {
  String? value = 'fake-key';
  @override
  Future<String?> read(AiProfile profile) async => value;
  @override
  Future<void> write(AiProfile profile, String key) async {
    value = key;
  }

  @override
  Future<void> delete(AiProfile profile) async {
    value = null;
  }
}

final class _Transport implements AiTransport {
  final replies = <AiWireResponse>[];
  final requests = <AiWireRequest>[];
  @override
  Future<AiWireResponse> send(
    AiWireRequest request,
    AiCancellation cancellation,
  ) async {
    requests.add(request);
    return replies.removeAt(0);
  }
}

AiWireResponse _response(String body, {void Function()? close}) =>
    AiWireResponse(
      status: 200,
      headers: const {'content-type': 'text/event-stream'},
      body: Stream.value(utf8.encode(body)),
      close: close ?? () {},
    );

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
String _stop() => _frame({
  'choices': [
    {'index': 0, 'delta': {}, 'finish_reason': 'stop'},
  ],
});

TypeMatcher<AiFailure> _failure(AiFailureKind kind) =>
    isA<AiFailure>().having((failure) => failure.kind, 'kind', kind);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final profile = AiProfile(
    id: 'hardening',
    provider: AiProvider.openRouter,
    model: 'openrouter/free',
  );
  final gemini = AiProfile(
    id: 'google',
    provider: AiProvider.gemini,
    model: 'gemini-model',
  );
  late _Secrets secrets;
  late _Transport transport;
  late ProviderGateway gateway;

  AiRequest request({List<AiMessage>? messages, int attempts = 1}) => AiRequest(
    id: 'bounded-request',
    profile: profile,
    task: AiTask.narration,
    messages: messages ?? [AiMessage(AiRole.user, 'Continue.')],
    inputTokenBudget: 1000000,
    maxAttempts: attempts,
  );

  setUp(() {
    secrets = _Secrets();
    transport = _Transport();
    gateway = ProviderGateway(secrets: secrets, transport: transport);
  });

  test(
    'oversized messages, message counts and malformed Unicode fail locally',
    () {
      expect(
        () => AiMessage(AiRole.user, 'x' * (AiLimits.maxMessageBytes + 1)),
        throwsFormatException,
      );
      expect(
        () => request(
          messages: List.generate(
            AiLimits.maxMessages + 1,
            (_) => AiMessage(AiRole.user, 'x'),
          ),
        ),
        throwsFormatException,
      );
      expect(() => AiMessage(AiRole.user, '\ud800'), throwsFormatException);
      expect(() => AiMessage(AiRole.user, '\udc00'), throwsFormatException);
      expect(AiMessage(AiRole.user, '🌙').utf8Bytes, 4);
      expect(transport.requests, isEmpty);
    },
  );

  test(
    'serialized request expansion is bounded before transport entry',
    () async {
      final content = '\u0001' * (AiLimits.maxRequestBytes ~/ 6 + 1);
      await expectLater(
        gateway
            .generate(
              request(messages: [AiMessage(AiRole.user, content)]),
              AiCancellation(),
            )
            .toList(),
        throwsA(_failure(AiFailureKind.budget)),
      );
      expect(transport.requests, isEmpty);
    },
  );

  test('credential controls, non-ASCII values and oversized keys never reach transport', () async {
    final secure = SecureAiSecretStore();
    for (final key in [
      'key\u0000tail',
      'key\ttail',
      'key\u007ftail',
      'key\r\ntail',
      'non-ascii-☀',
      'x' * (AiLimits.maxCredentialChars + 1),
    ]) {
      secrets.value = key;
      await expectLater(
        gateway.generate(request(), AiCancellation()).toList(),
        throwsA(_failure(AiFailureKind.invalidRequest)),
      );
      // Validation happens before platform secure-storage I/O as well.
      await expectLater(
        secure.write(profile, key),
        throwsA(_failure(AiFailureKind.invalidRequest)),
      );
    }
    expect(transport.requests, isEmpty);
  });

  test(
    'custom endpoint length and hidden controls fail before URI construction',
    () {
      for (final endpoint in [
        'https://example.com/${'a' * 2048}',
        'https://example.com/hidden\tpath',
        'https://example.com/a b',
      ]) {
        expect(
          () => AiProfile(
            id: 'custom',
            provider: AiProvider.custom,
            model: 'm',
            customBaseUrl: endpoint,
          ),
          throwsFormatException,
        );
      }
      expect(
        () => AiProfile(
          id: 'profile\n',
          provider: AiProvider.openRouter,
          model: 'm',
        ),
        throwsFormatException,
      );
      expect(
        () => AiProfile.fromJson({
          ...profile.toJson(),
          'apiKey': 'PRIVATE_METADATA_KEY',
        }),
        throwsFormatException,
      );
    },
  );

  test(
    'SSE rejects an oversized unterminated line and closes exactly once',
    () async {
      var closes = 0;
      transport.replies.add(
        _response(
          'data: ${'x' * AiLimits.maxFrameBytes}',
          close: () => closes++,
        ),
      );
      await expectLater(
        gateway.generate(request(attempts: 3), AiCancellation()).toList(),
        throwsA(_failure(AiFailureKind.protocol)),
      );
      expect(closes, 1);
      expect(transport.requests, hasLength(1));
    },
  );

  test(
    'multiline SSE frame is bounded across individually small lines',
    () async {
      final part = 'x' * (AiLimits.maxFrameBytes ~/ 2);
      final source = Stream.value(utf8.encode('data: $part\ndata: $part\n\n'));
      await expectLater(
        sseData(source).toList(),
        throwsA(_failure(AiFailureKind.protocol)),
      );
    },
  );

  test('deep provider JSON and unpaired escaped Unicode fail without raw diagnostics', () async {
    for (final frame in [
      'data: {"choices":[],"unknown":${'[' * 1000}0${']' * 1000}}\n\n',
      r'data: {"choices":[],"private":"\ud800"}'
          '\n\n',
    ]) {
      transport.replies.add(_response(frame));
      await expectLater(
        gateway.generate(request(), AiCancellation()).toList(),
        throwsA(
          _failure(AiFailureKind.protocol).having(
            (failure) => failure.toString(),
            'safe message',
            isNot(contains('private')),
          ),
        ),
      );
    }
  });

  test(
    'duplicate provider keys including escaped equivalents fail closed',
    () async {
      for (final body in [
        'data: {"choices":[],"choices":[]}\n\n',
        r'data: {"choices":[],"usage":{"total_tokens":7,"total_\u0074okens":0}}'
            '\n\n',
      ]) {
        transport.replies.add(_response(body));
        await expectLater(
          gateway.generate(request(), AiCancellation()).toList(),
          throwsA(_failure(AiFailureKind.protocol)),
        );
      }
    },
  );

  test('decoded output is capped inside the gateway before an excessive delta escapes', () async {
    final chunk = 'x' * (64 * 1024);
    transport.replies.add(
      _response('${List.filled(17, _delta(chunk)).join()}${_stop()}'),
    );
    var characters = 0;
    var completions = 0;
    Future<void> consume() async {
      await for (final event in gateway.generate(
        request(attempts: 3),
        AiCancellation(),
      )) {
        if (event is AiDelta) characters += event.text.length;
        if (event is AiCompleted) completions++;
      }
    }

    await expectLater(consume(), throwsA(_failure(AiFailureKind.protocol)));
    expect(characters, AiLimits.maxOutputChars);
    expect(completions, 0);
    expect(transport.requests, hasLength(1));
  });

  test(
    'reported counts reject negative, fractional and unbounded values',
    () async {
      for (final value in [-1, 1.5, AiLimits.maxReportedTokens + 1]) {
        transport.replies.add(
          _response(
            _frame({
              'choices': [],
              'usage': {'total_tokens': value},
            }),
          ),
        );
        await expectLater(
          gateway.generate(request(), AiCancellation()).toList(),
          throwsA(_failure(AiFailureKind.protocol)),
        );
      }
    },
  );

  test(
    'model discovery rejects oversized catalogs and unsafe identifiers',
    () async {
      for (final rows in [
        [
          {'id': 'x' * 251},
        ],
        [
          {'id': 'model\n'},
        ],
        List.generate(
          AiLimits.maxModels + 1,
          (index) => {'id': 'model-$index'},
        ),
      ]) {
        transport.replies.add(_response(jsonEncode({'data': rows})));
        await expectLater(
          gateway.discover(profile, AiCancellation()),
          throwsA(_failure(AiFailureKind.protocol)),
        );
      }
    },
  );

  test('discovery response ceiling is shared across all pages', () async {
    var closes = 0;
    final page = jsonEncode({
      'models': [],
      'nextPageToken': 'next',
      'padding': 'x' * (AiLimits.maxResponseBytes ~/ 2 + 1000),
    });
    transport.replies.addAll([
      _response(page, close: () => closes++),
      _response(page, close: () => closes++),
    ]);
    await expectLater(
      gateway.discover(gemini, AiCancellation()),
      throwsA(_failure(AiFailureKind.protocol)),
    );
    expect(transport.requests, hasLength(2));
    expect(closes, 2);
  });

  test(
    'oversized pagination token is rejected without a follow-up request',
    () async {
      transport.replies.add(
        _response(
          jsonEncode({
            'models': [],
            'nextPageToken': 'x' * (AiLimits.maxPageTokenChars + 1),
          }),
        ),
      );
      await expectLater(
        gateway.discover(gemini, AiCancellation()),
        throwsA(_failure(AiFailureKind.protocol)),
      );
      expect(transport.requests, hasLength(1));
    },
  );

  test(
    'Retry-After handles dates, elapsed dates and bounded invalid delays',
    () {
      final now = DateTime.utc(2026, 12, 28, 12);
      expect(
        statusFailure(429, {'retry-after': '120'}, now: now).retryAfter,
        const Duration(minutes: 2),
      );
      expect(
        statusFailure(429, {'retry-after': '172800'}, now: now).retryAfter,
        const Duration(days: 2),
      );
      expect(
        statusFailure(429, {
          'retry-after': HttpDate.format(now.add(const Duration(days: 20))),
        }, now: now).retryAfter,
        const Duration(days: 20),
      );
      final overflowDelay = statusFailure(429, {
        'retry-after': '999999999999999999999999',
      }, now: now).retryAfter!;
      expect(overflowDelay.isNegative, isFalse);
      expect(
        now.add(overflowDelay),
        DateTime.utc(9999, 12, 31, 23, 59, 59, 999),
      );
      expect(
        statusFailure(429, {
          'retry-after': HttpDate.format(now.add(const Duration(minutes: 3))),
        }, now: now).retryAfter,
        const Duration(minutes: 3),
      );
      expect(
        statusFailure(429, {
          'retry-after': HttpDate.format(
            now.subtract(const Duration(minutes: 3)),
          ),
        }, now: now).retryAfter,
        Duration.zero,
      );
      for (final raw in ['invalid', '-1']) {
        expect(
          statusFailure(429, {'retry-after': raw}, now: now).retryAfter,
          const Duration(days: 1),
        );
      }
    },
  );
}
