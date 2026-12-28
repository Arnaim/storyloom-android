import 'dart:async';
import 'dart:convert';

import '../../application/ai_gateway.dart';
import 'ai_bounds.dart';
import 'ai_transport.dart';
import 'provider_protocol.dart';

/// No provider SDK, fallback service, implicit model switch or hidden API call.
/// All outbound destinations derive from the explicitly selected profile.
final class ProviderGateway implements AiGateway {
  ProviderGateway({required this.secrets, AiTransport? transport})
    : _transport = transport ?? HttpAiTransport();

  final AiSecretStore secrets;
  final AiTransport _transport;

  Future<String?> _credential(
    AiProfile profile,
    AiCancellation cancellation,
  ) async {
    final secret = await _interrupt(secrets.read(profile), cancellation);
    if (secret != null && secret.length > AiLimits.maxCredentialChars) {
      throw const AiFailure(AiFailureKind.invalidRequest);
    }
    final key = secret?.trim();
    if (key == null || key.isEmpty) {
      if (profile.provider != AiProvider.custom) {
        throw const AiFailure(AiFailureKind.authentication);
      }
      return null;
    }
    return normalizeAiCredential(profile, secret!);
  }

  @override
  Stream<AiStreamEvent> generate(
    AiRequest request,
    AiCancellation cancellation,
  ) async* {
    cancellation.check();
    if (request.estimatedInputTokens > request.inputTokenBudget) {
      throw const AiFailure(AiFailureKind.budget);
    }
    if (request.output == AiOutput.jsonObject &&
        !request.profile.supportsJson) {
      throw const AiFailure(AiFailureKind.unsupported);
    }
    final scope = _Deadline(cancellation, request.timeout);
    try {
      final key = await _credential(request.profile, scope.token);
      for (var attempt = 1; attempt <= request.maxAttempts; attempt++) {
        var emitted = false;
        try {
          await for (final event in _attempt(
            request,
            key,
            scope.token,
            attempt,
          )) {
            scope.token.check();
            if (event is AiDelta) emitted = true;
            yield event;
          }
          return;
        } catch (error) {
          final failure = scope.classify(error);
          if (emitted || !failure.retryable || attempt == request.maxAttempts) {
            throw failure;
          }
          // Default is one request. Optional bounded same-profile retry only
          // before any visible output. Long rate-limit waits belong to the UI.
          final delay =
              failure.retryAfter ?? Duration(milliseconds: 400 * attempt);
          if (delay > const Duration(seconds: 10)) throw failure;
          await _interrupt(Future<void>.delayed(delay), scope.token);
        }
      }
    } catch (error) {
      throw scope.classify(error);
    } finally {
      scope.close();
    }
  }

  Stream<AiStreamEvent> _attempt(
    AiRequest request,
    String? key,
    AiCancellation token,
    int attempt,
  ) async* {
    token.check();
    AiWireResponse? response;
    StreamIterator<String>? iterator;
    try {
      final opened = await _interrupt<AiWireResponse>(
        _transport.send(generationRequest(request, key), token),
        token,
      );
      response = opened;
      if (opened.status < 200 || opened.status >= 300) {
        throw await _httpFailure(opened, token);
      }
      final type = opened.headers['content-type']?.toLowerCase();
      if (type != null && !type.contains('text/event-stream')) {
        throw const AiFailure(AiFailureKind.protocol);
      }
      final decoder = ProviderStreamDecoder(request.profile.provider);
      final output = StringBuffer();
      iterator = StreamIterator(sseData(opened.body));
      while (await _interrupt(iterator.moveNext(), token)) {
        token.check();
        final delta = decoder.accept(iterator.current);
        if (delta.isNotEmpty) {
          if (delta.length > AiLimits.maxOutputChars - output.length) {
            throw const AiFailure(AiFailureKind.protocol);
          }
          output.write(delta);
          yield AiDelta(delta);
        }
        if (decoder.done) break;
      }
      token.check();
      decoder.verifyComplete();
      final text = output.toString();
      if (text.trim().isEmpty) throw const AiFailure(AiFailureKind.empty);
      if (request.output == AiOutput.jsonObject) {
        // This only validates the requested shape. M3 validates the domain
        // schema and never treats a partial or malformed object as committed.
        decodeBoundedAiObject(text, maxBytes: AiLimits.maxRequestBytes);
      }
      yield AiCompleted(
        text: text,
        usage: decoder.usage,
        attempts: attempt,
        estimatedInputTokens: request.estimatedInputTokens,
      );
    } finally {
      response?.close();
      // Closing transport first aborts any pending read. A malicious/faulty
      // injected transport must not hold cancellation hostage.
      if (iterator != null) {
        unawaited(iterator.cancel().catchError((Object _) {}));
      }
    }
  }

  @override
  Future<List<AiModel>> discover(
    AiProfile profile,
    AiCancellation cancellation,
  ) async {
    final scope = _Deadline(cancellation, const Duration(seconds: 45));
    try {
      final key = await _credential(profile, scope.token);
      final results = <String, AiModel>{};
      final seenPages = <String>{};
      String? page;
      var remainingBytes = AiLimits.maxResponseBytes;
      for (var i = 0; i < AiLimits.maxDiscoveryPages; i++) {
        if (remainingBytes <= 0) throw const AiFailure(AiFailureKind.protocol);
        final response = await _interrupt(
          _transport.send(modelsRequest(profile, key, page: page), scope.token),
          scope.token,
        );
        try {
          if (response.status < 200 || response.status >= 300) {
            throw await _httpFailure(response, scope.token);
          }
          final bytes = await _interrupt(
            collectBoundedBody(response.body, remainingBytes),
            scope.token,
          );
          remainingBytes -= bytes.length;
          final decoded = decodeModels(profile, utf8.decode(bytes));
          for (final model in decoded.models) {
            results[model.id] = model;
            if (results.length > AiLimits.maxModels) {
              throw const AiFailure(AiFailureKind.protocol);
            }
          }
          page = decoded.nextPage;
          if (page == null || page.isEmpty) {
            final sorted = results.values.toList()
              ..sort((a, b) {
                if (a.knownFree != b.knownFree) return a.knownFree ? -1 : 1;
                return a.id.compareTo(b.id);
              });
            scope.token.check();
            return List.unmodifiable(sorted);
          }
          if (!seenPages.add(page)) {
            throw const AiFailure(AiFailureKind.protocol);
          }
        } finally {
          response.close();
        }
      }
      throw const AiFailure(AiFailureKind.protocol);
    } catch (error) {
      throw scope.classify(error);
    } finally {
      scope.close();
    }
  }
}

Future<AiFailure> _httpFailure(
  AiWireResponse response,
  AiCancellation token,
) async {
  final base = statusFailure(response.status, response.headers);
  if (const {400, 403, 422}.contains(response.status)) {
    try {
      final bytes = await _interrupt(
        collectBoundedBody(response.body, 64 * 1024),
        token,
      );
      return policyFailureFromBody(utf8.decode(bytes), response.status) ?? base;
    } catch (_) {
      token.check();
    }
  }
  return base;
}

Future<T> _interrupt<T>(Future<T> work, AiCancellation token) {
  final interrupted = Completer<T>();
  final remove = token.onCancel(() {
    if (!interrupted.isCompleted) {
      interrupted.completeError(const AiFailure(AiFailureKind.cancelled));
    }
  });
  return Future.any([work, interrupted.future]).whenComplete(remove);
}

/// A single deadline across credential lookup, network, streaming and retries.
final class _Deadline {
  _Deadline(this.parent, Duration timeout) {
    _unlink = parent.onCancel(token.cancel);
    _timer = Timer(timeout, () {
      _timedOut = true;
      token.cancel();
    });
  }
  final AiCancellation parent;
  final AiCancellation token = AiCancellation();
  late final Timer _timer;
  late final void Function() _unlink;
  bool _timedOut = false;

  AiFailure classify(Object error) {
    if (parent.isCancelled) return const AiFailure(AiFailureKind.cancelled);
    if (_timedOut || error is TimeoutException) {
      return const AiFailure(AiFailureKind.timeout);
    }
    if (error is AiFailure) return error;
    if (error is FormatException ||
        error is TypeError ||
        error is ArgumentError) {
      return const AiFailure(AiFailureKind.protocol);
    }
    return const AiFailure(AiFailureKind.network, retryable: true);
  }

  void close() {
    _timer.cancel();
    _unlink();
    token.cancel();
  }
}
