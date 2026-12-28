import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../application/ai_gateway.dart';

final class AiWireRequest {
  AiWireRequest({
    required this.method,
    required this.uri,
    required Map<String, String> headers,
    this.body,
  }) : headers = Map.unmodifiable(headers);
  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final String? body;
}

final class AiWireResponse {
  AiWireResponse({
    required this.status,
    required Map<String, String> headers,
    required this.body,
    required this.close,
  }) : headers = Map.unmodifiable({
    for (final entry in headers.entries) entry.key.toLowerCase(): entry.value,
  });
  final int status;
  final Map<String, String> headers;
  final Stream<List<int>> body;
  final void Function() close;
}

abstract interface class AiTransport {
  Future<AiWireResponse> send(AiWireRequest request, AiCancellation cancellation);
}

/// Dedicated client per request: aborting one generation cannot close another.
/// Redirects are disabled to prevent credentials or prompts being forwarded.
final class HttpAiTransport implements AiTransport {
  HttpAiTransport({http.Client Function()? clientFactory})
      : _clientFactory = clientFactory ?? http.Client.new;
  final http.Client Function() _clientFactory;

  @override
  Future<AiWireResponse> send(AiWireRequest request, AiCancellation cancellation) async {
    cancellation.check();
    final client = _clientFactory();
    final abort = Completer<void>();
    var closed = false;
    void Function()? remove;
    void close() {
      if (closed) return;
      closed = true;
      remove?.call();
      if (!abort.isCompleted) abort.complete();
      client.close();
    }
    remove = cancellation.onCancel(close);
    try {
      final wire = http.AbortableRequest(request.method, request.uri,
        abortTrigger: abort.future)
        ..followRedirects = false
        ..headers.addAll(request.headers);
      if (request.body != null) wire.bodyBytes = utf8.encode(request.body!);
      final response = await client.send(wire);
      cancellation.check();
      return AiWireResponse(status: response.statusCode, headers: response.headers,
        body: response.stream, close: close);
    } catch (_) {
      close();
      cancellation.check();
      throw const AiFailure(AiFailureKind.network, retryable: true);
    }
  }
}

/// A byte ceiling applies before UTF-8 decoding so a malicious or broken
/// endpoint cannot stream an unbounded line into the parser.
Stream<List<int>> boundedBody(Stream<List<int>> source, int limit) async* {
  var count = 0;
  await for (final bytes in source) {
    count += bytes.length;
    if (count > limit) throw const AiFailure(AiFailureKind.protocol);
    yield bytes;
  }
}

/// SSE parser handles UTF-8 split across packets, CRLF, comments, multiple
/// data lines and a final frame without an empty-line delimiter.
Stream<String> sseData(Stream<List<int>> source) async* {
  final data = <String>[];
  await for (final line in utf8.decoder.bind(
    boundedBody(source, 8 * 1024 * 1024),
  ).transform(const LineSplitter())) {
    if (line.isEmpty) {
      if (data.isNotEmpty) {
        yield data.join('\n');
        data.clear();
      }
    } else if (line == 'data') {
      data.add('');
    } else if (line.startsWith('data:')) {
      var value = line.substring(5);
      if (value.startsWith(' ')) value = value.substring(1);
      data.add(value);
    }
  }
  if (data.isNotEmpty) yield data.join('\n');
}
