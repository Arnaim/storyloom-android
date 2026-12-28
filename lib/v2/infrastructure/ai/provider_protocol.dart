import 'dart:convert';
import 'dart:io';

import '../../application/ai_gateway.dart';
import '../../domain/json_value.dart';
import 'ai_bounds.dart';
import 'ai_transport.dart';

Uri _endpoint(AiProfile profile, String suffix, [Map<String, String>? query]) =>
    profile.base.replace(
      path: '${profile.base.path}/$suffix',
      queryParameters: query,
    );

Map<String, String> _headers(AiProfile profile, String? secret) => {
  'Accept': 'application/json, text/event-stream',
  'Content-Type': 'application/json',
  if (secret != null && secret.isNotEmpty)
    if (profile.provider == AiProvider.gemini)
      'x-goog-api-key': secret
    else
      'Authorization': 'Bearer $secret',
  if (profile.provider == AiProvider.openRouter) 'X-Title': 'Storyloom',
};

AiWireRequest generationRequest(AiRequest request, String? secret) {
  final profile = request.profile;
  final Map<String, Object?> body;
  final Uri uri;
  if (profile.provider == AiProvider.gemini) {
    uri = _endpoint(profile, 'models/${profile.model}:streamGenerateContent', {
      'alt': 'sse',
    });
    final system = request.messages
        .where((m) => m.role == AiRole.system)
        .map((m) => m.text)
        .join('\n\n');
    body = {
      if (system.isNotEmpty)
        'systemInstruction': {
          'parts': [
            {'text': system},
          ],
        },
      'contents': [
        for (final m in request.messages.where((m) => m.role != AiRole.system))
          {
            'role': m.role == AiRole.assistant ? 'model' : 'user',
            'parts': [
              {'text': m.text},
            ],
          },
      ],
      'generationConfig': {
        'temperature': request.temperature,
        'maxOutputTokens': request.maxOutputTokens,
        if (request.output == AiOutput.jsonObject)
          'responseMimeType': 'application/json',
      },
    };
  } else {
    uri = _endpoint(profile, 'chat/completions');
    body = {
      'model': profile.model,
      'messages': [
        for (final m in request.messages)
          {'role': m.role.name, 'content': m.text},
      ],
      'stream': true,
      'temperature': request.temperature,
      'max_tokens': request.maxOutputTokens,
      if (profile.includeStreamUsage) 'stream_options': {'include_usage': true},
      if (request.output == AiOutput.jsonObject)
        'response_format': {'type': 'json_object'},
    };
  }
  final encoded = jsonEncode(body);
  if (encoded.length > AiLimits.maxRequestBytes ||
      aiUtf8Length(encoded) > AiLimits.maxRequestBytes) {
    throw const AiFailure(AiFailureKind.budget);
  }
  return AiWireRequest(
    method: 'POST',
    uri: uri,
    headers: _headers(profile, secret),
    body: encoded,
  );
}

AiWireRequest modelsRequest(
  AiProfile profile,
  String? secret, {
  String? page,
}) => AiWireRequest(
  method: 'GET',
  uri: _endpoint(profile, 'models', page == null ? null : {'pageToken': page}),
  headers: _headers(profile, secret),
);

int? _count(Object? value) {
  if (value == null) return null;
  if (value is! int || value < 0 || value > AiLimits.maxReportedTokens) {
    throw const AiFailure(AiFailureKind.protocol);
  }
  return value;
}

Map<String, Object?> _map(Object? value) =>
    value == null ? const {} : jsonObject(value);

List<Object?> _list(Object? value) =>
    value == null ? const [] : requireList(value, 'provider list');

AiUsage _mergeUsage(AiUsage old, AiUsage next) => AiUsage(
  inputTokens: next.inputTokens ?? old.inputTokens,
  outputTokens: next.outputTokens ?? old.outputTokens,
  totalTokens: next.totalTokens ?? old.totalTokens,
);

AiFailure statusFailure(
  int status,
  Map<String, String> headers, {
  DateTime? now,
}) {
  final raw = headers['retry-after']?.trim();
  Duration? retryAfter;
  if (raw != null) {
    final instant = (now ?? DateTime.now()).toUtc();
    final remaining = DateTime.utc(
      9999,
      12,
      31,
      23,
      59,
      59,
      999,
    ).difference(instant);
    final maximum = remaining.isNegative ? Duration.zero : remaining;
    if (raw.length <= 128 && RegExp(r'^[0-9]+$').hasMatch(raw)) {
      final seconds = raw.length <= 20 ? int.tryParse(raw) : null;
      // Saturate before Duration's microsecond conversion can overflow.
      // A valid long delay is never reduced to a short retry window.
      retryAfter = seconds == null || seconds > maximum.inSeconds
          ? maximum
          : Duration(seconds: seconds);
    } else {
      try {
        if (raw.length > 128) throw const FormatException();
        final delay = HttpDate.parse(raw).difference(instant);
        retryAfter = delay.isNegative
            ? Duration.zero
            : delay > maximum
            ? maximum
            : delay;
      } catch (_) {
        // Unknown retry-after is not permission to hammer the endpoint.
        retryAfter = const Duration(days: 1);
      }
    }
  }
  if (status == 401) {
    return AiFailure(AiFailureKind.authentication, status: status);
  }
  if (status == 403) return AiFailure(AiFailureKind.permission, status: status);
  if (status == 429) {
    return AiFailure(
      AiFailureKind.rateLimited,
      status: status,
      retryAfter: retryAfter,
      retryable: true,
    );
  }
  if (status == 404 || status == 405 || status == 501) {
    return AiFailure(AiFailureKind.unsupported, status: status);
  }
  if (status == 408 || status >= 500 && status <= 599) {
    return AiFailure(
      AiFailureKind.unavailable,
      status: status,
      retryAfter: retryAfter,
      retryable: true,
    );
  }
  return AiFailure(AiFailureKind.invalidRequest, status: status);
}

AiFailure _providerError(Object? error) {
  final data = _map(error);
  final status = data['code'];
  final code =
      '${data['status'] ?? ''} ${data['type'] ?? ''} ${data['code'] ?? ''}'
          .toUpperCase();
  if (code.contains('CONTENT_FILTER') ||
      code.contains('SAFETY') ||
      code.contains('POLICY') ||
      code.contains('PROHIBITED_CONTENT')) {
    return const AiFailure(AiFailureKind.policy);
  }
  if (code.contains('RESOURCE_EXHAUSTED') || code.contains('RATE_LIMIT')) {
    return const AiFailure(AiFailureKind.rateLimited, retryable: true);
  }
  if (status is int && status >= 400 && status <= 599) {
    return statusFailure(status, const {});
  }
  if (code.contains('UNAUTHENTICATED') || code.contains('INVALID_API_KEY')) {
    return const AiFailure(AiFailureKind.authentication);
  }
  return const AiFailure(AiFailureKind.protocol);
}

/// Recognize explicit policy errors in a non-stream HTTP error response.
/// Never expose untrusted error messages or infer a policy block from prose.
AiFailure? policyFailureFromBody(String body, int status) {
  try {
    final error = decodeBoundedAiObject(body, maxBytes: 64 * 1024)['error'];
    if (error == null) return null;
    if (_providerError(error).kind == AiFailureKind.policy) {
      return AiFailure(AiFailureKind.policy, status: status);
    }
  } catch (_) {
    // A malformed error body must not hide the original HTTP status.
  }
  return null;
}

/// Stateful decoder for one attempt only. A finish signal is mandatory;
/// receiving HTTP 200 or a partial sentence is not success.
final class ProviderStreamDecoder {
  ProviderStreamDecoder(this.provider);
  final AiProvider provider;
  var _stopped = false;
  var _done = false;
  AiUsage usage = const AiUsage();
  bool get done => _done;

  String accept(String frame) {
    if (frame.trim().isEmpty) return '';
    if (frame.trim() == '[DONE]') {
      if (provider == AiProvider.gemini || !_stopped) {
        throw const AiFailure(AiFailureKind.truncated);
      }
      _done = true;
      return '';
    }
    final data = decodeBoundedAiObject(frame);
    if (data['error'] != null) throw _providerError(data['error']);
    return provider == AiProvider.gemini ? _gemini(data) : _openAi(data);
  }

  String _openAi(Map<String, Object?> data) {
    final rawUsage = _map(data['usage']);
    usage = _mergeUsage(
      usage,
      AiUsage(
        inputTokens: _count(rawUsage['prompt_tokens']),
        outputTokens: _count(rawUsage['completion_tokens']),
        totalTokens: _count(rawUsage['total_tokens']),
      ),
    );
    final choices = _list(data['choices']);
    if (choices.isEmpty) return '';
    if (choices.length != 1) throw const AiFailure(AiFailureKind.protocol);
    final choice = jsonObject(choices.single);
    if (choice['index'] != null && choice['index'] != 0) {
      throw const AiFailure(AiFailureKind.protocol);
    }
    final delta = _map(choice['delta']);
    if (delta['refusal'] != null && delta['refusal'] != '') {
      throw const AiFailure(AiFailureKind.policy);
    }
    if (delta['tool_calls'] != null || delta['function_call'] != null) {
      throw const AiFailure(AiFailureKind.unsupported);
    }
    final text = delta['content'];
    if (text != null && text is! String) {
      throw const AiFailure(AiFailureKind.protocol);
    }
    if (_stopped && text is String && text.isNotEmpty) {
      throw const AiFailure(AiFailureKind.protocol);
    }
    final finish = choice['finish_reason'];
    if (finish != null) _finish(finish, gemini: false);
    // Ignore reasoning_content and all other private/internal fields.
    return text as String? ?? '';
  }

  String _gemini(Map<String, Object?> data) {
    final feedback = _map(data['promptFeedback']);
    final block = feedback['blockReason'];
    if (block != null && block != 'BLOCK_REASON_UNSPECIFIED') {
      throw const AiFailure(AiFailureKind.policy);
    }
    final rawUsage = _map(data['usageMetadata']);
    usage = _mergeUsage(
      usage,
      AiUsage(
        inputTokens: _count(rawUsage['promptTokenCount']),
        outputTokens: _count(rawUsage['candidatesTokenCount']),
        totalTokens: _count(rawUsage['totalTokenCount']),
      ),
    );
    final candidates = _list(data['candidates']);
    if (candidates.isEmpty) return '';
    if (candidates.length != 1) throw const AiFailure(AiFailureKind.protocol);
    final candidate = jsonObject(candidates.single);
    final alreadyStopped = _stopped;
    final finish = candidate['finishReason'];
    if (finish != null && finish != 'FINISH_REASON_UNSPECIFIED') {
      _finish(finish, gemini: true);
    }
    final parts = _list(_map(candidate['content'])['parts']);
    final output = StringBuffer();
    for (final part in parts.map(jsonObject)) {
      if (part['thought'] == true) continue;
      if (part['functionCall'] != null || part['functionResponse'] != null) {
        throw const AiFailure(AiFailureKind.unsupported);
      }
      final text = part['text'];
      if (text != null && text is! String) {
        throw const AiFailure(AiFailureKind.protocol);
      }
      if (text is String) output.write(text);
    }
    if (alreadyStopped && output.isNotEmpty) {
      throw const AiFailure(AiFailureKind.protocol);
    }
    return output.toString();
  }

  void _finish(Object finish, {required bool gemini}) {
    if (finish == (gemini ? 'STOP' : 'stop')) {
      _stopped = true;
    } else if (finish == (gemini ? 'MAX_TOKENS' : 'length')) {
      throw const AiFailure(AiFailureKind.truncated);
    } else if (const {
      'SAFETY',
      'RECITATION',
      'BLOCKLIST',
      'PROHIBITED_CONTENT',
      'SPII',
      'IMAGE_SAFETY',
      'content_filter',
    }.contains(finish)) {
      throw const AiFailure(AiFailureKind.policy);
    } else {
      throw const AiFailure(AiFailureKind.unsupported);
    }
  }

  void verifyComplete() {
    if (!_stopped) throw const AiFailure(AiFailureKind.truncated);
  }
}

final class ModelPage {
  const ModelPage(this.models, this.nextPage);
  final List<AiModel> models;
  final String? nextPage;
}

ModelPage decodeModels(AiProfile profile, String body) {
  final json = decodeBoundedAiObject(body, maxBytes: AiLimits.maxResponseBytes);
  if (json['error'] != null) throw _providerError(json['error']);
  final gemini = profile.provider == AiProvider.gemini;
  final rows = requireList(json[gemini ? 'models' : 'data'], 'models');
  if (rows.length > AiLimits.maxModels) {
    throw const AiFailure(AiFailureKind.protocol);
  }
  final models = <AiModel>[];
  for (final row in rows.map(jsonObject)) {
    if (gemini &&
        !_list(row['supportedGenerationMethods']).contains('generateContent')) {
      continue;
    }
    final rawId = requireText(row[gemini ? 'name' : 'id'], 'model ID');
    final id = gemini && rawId.startsWith('models/')
        ? rawId.substring(7)
        : rawId;
    final match = RegExp(gemini ? r'^[A-Za-z0-9._-]+$' : r'^[A-Za-z0-9._:/-]+$')
        .firstMatch(id);
    if (id.length > 250 ||
        id.contains('..') ||
        match == null ||
        match.end != id.length) {
      throw const AiFailure(AiFailureKind.protocol);
    }
    final free =
        profile.provider == AiProvider.openRouter &&
        (id.endsWith(':free') || id == 'openrouter/free');
    if (profile.freeOnly && !free) continue;
    final parameters = _list(row['supported_parameters']);
    models.add(
      AiModel(
        id: id,
        knownFree: free,
        contextTokens: _count(
          row[gemini ? 'inputTokenLimit' : 'context_length'],
        ),
        outputTokens: _count(row['outputTokenLimit']),
        supportsJson: parameters.contains('response_format'),
      ),
    );
  }
  final next = gemini ? json['nextPageToken'] : null;
  if (next != null &&
      (next is! String ||
          next.length > AiLimits.maxPageTokenChars ||
          next.contains(RegExp(r'[\x00-\x1f\x7f]')))) {
    throw const AiFailure(AiFailureKind.protocol);
  }
  return ModelPage(models, next as String?);
}
