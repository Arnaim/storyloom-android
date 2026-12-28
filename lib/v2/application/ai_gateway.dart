import 'dart:convert';

import '../domain/json_value.dart';

enum AiProvider { gemini, openRouter, groq, deepSeek, custom }
enum AiRole { system, user, assistant }
enum AiTask { narration, extraction, summary, character, connectionTest }
enum AiOutput { text, jsonObject }
enum AiFailureKind {
  cancelled, timeout, network, authentication, permission, rateLimited,
  unavailable, invalidRequest, unsupported, policy, truncated, protocol,
  empty, budget, credentialStore,
}

/// Deliberately excludes raw response bodies, URLs containing query strings,
/// prompts and credentials. Safe for UI diagnostics.
final class AiFailure implements Exception {
  const AiFailure(this.kind, {this.status, this.retryAfter, this.retryable = false});
  final AiFailureKind kind;
  final int? status;
  final Duration? retryAfter;
  final bool retryable;

  @override
  String toString() => 'AI request failed: ${kind.name}';
}

/// The caller owns a token for one request. Cancellation is synchronous and
/// listeners can be removed, so successful requests leave no pending hooks.
final class AiCancellation {
  bool _cancelled = false;
  final Set<void Function()> _listeners = {};
  bool get isCancelled => _cancelled;

  void Function() onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
      return () {};
    }
    _listeners.add(listener);
    return () { _listeners.remove(listener); };
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    final listeners = List.of(_listeners);
    _listeners.clear();
    for (final listener in listeners) {
      listener();
    }
  }

  void check() {
    if (_cancelled) throw const AiFailure(AiFailureKind.cancelled);
  }
}

/// No credentials are allowed in profile metadata. Provider and model are
/// independent: a slash in a model ID must never change its destination.
final class AiProfile {
  AiProfile({
    required String id,
    required this.provider,
    required String model,
    String? customBaseUrl,
    this.supportsJson = false,
    this.includeStreamUsage = false,
    this.freeOnly = false,
  }) : id = requireText(id, 'profile ID'),
       model = _model(provider, model),
       base = _base(provider, customBaseUrl) {
    if (!RegExp(r'^[A-Za-z0-9_.-]{1,80}$').hasMatch(id)) {
      throw const FormatException('Invalid profile ID');
    }
    if (freeOnly && (provider != AiProvider.openRouter || !isKnownFreeModel)) {
      throw const FormatException('Free-only requires an OpenRouter free model');
    }
  }

  final String id;
  final AiProvider provider;
  final String model;
  final Uri base;
  final bool supportsJson;
  final bool includeStreamUsage;
  final bool freeOnly;

  bool get isKnownFreeModel => provider == AiProvider.openRouter &&
      (model == 'openrouter/free' || model.endsWith(':free'));

  bool get permitsCredential => base.scheme == 'https';

  /// Endpoint-bound secret namespace. Changing provider or host/path cannot
  /// accidentally send a previously saved credential to the new endpoint.
  String get credentialScope => base64Url.encode(utf8.encode(
    canonicalJson([id, provider.name, base.toString()]),
  ));

  static String _model(AiProvider provider, String input) {
    var value = requireText(input.trim(), 'model');
    if (provider == AiProvider.gemini && value.startsWith('models/')) {
      value = value.substring(7);
    }
    if (value.length > 250 || !RegExp(r'^[A-Za-z0-9._:/-]+$').hasMatch(value) ||
        value.contains('..') ||
        (provider == AiProvider.gemini && !RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(value))) {
      throw const FormatException('Invalid model ID');
    }
    return value;
  }

  static Uri _base(AiProvider provider, String? custom) {
    if (provider != AiProvider.custom && custom != null) {
      throw const FormatException('Built-in provider endpoint cannot be overridden');
    }
    final raw = switch (provider) {
      AiProvider.gemini => 'https://generativelanguage.googleapis.com/v1beta',
      AiProvider.openRouter => 'https://openrouter.ai/api/v1',
      AiProvider.groq => 'https://api.groq.com/openai/v1',
      AiProvider.deepSeek => 'https://api.deepseek.com/v1',
      AiProvider.custom => requireText(custom, 'custom endpoint'),
    };
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty ||
        uri.userInfo.isNotEmpty || uri.hasQuery || uri.hasFragment) {
      throw const FormatException('Invalid API endpoint');
    }
    final loopback = const ['localhost', '127.0.0.1', '::1'].contains(uri.host);
    if (uri.scheme != 'https' &&
        !(provider == AiProvider.custom && uri.scheme == 'http' && loopback)) {
      throw const FormatException('HTTPS required (local unauthenticated loopback excepted)');
    }
    var path = uri.path.replaceFirst(RegExp(r'/+$'), '');
    if (path.endsWith('/chat/completions')) {
      path = path.substring(0, path.length - '/chat/completions'.length);
    }
    return uri.replace(path: path);
  }

  Map<String, Object?> toJson() => {
    'id': id, 'provider': provider.name, 'model': model,
    if (provider == AiProvider.custom) 'customBaseUrl': base.toString(),
    'supportsJson': supportsJson, 'includeStreamUsage': includeStreamUsage,
    'freeOnly': freeOnly,
  };

  factory AiProfile.fromJson(Object? value) {
    final data = jsonObject(value);
    return AiProfile(
      id: requireText(data['id'], 'profile ID'),
      provider: AiProvider.values.byName(requireText(data['provider'], 'provider')),
      model: requireText(data['model'], 'model'),
      customBaseUrl: data['customBaseUrl'] as String?,
      supportsJson: data['supportsJson'] as bool? ?? false,
      includeStreamUsage: data['includeStreamUsage'] as bool? ?? false,
      freeOnly: data['freeOnly'] as bool? ?? false,
    );
  }
}

final class AiMessage {
  AiMessage(this.role, String text) : text = requireText(text, 'message');
  final AiRole role;
  final String text;
}

final class AiRequest {
  AiRequest({
    required String id,
    required this.profile,
    required this.task,
    required Iterable<AiMessage> messages,
    this.output = AiOutput.text,
    this.maxOutputTokens = 1024,
    this.inputTokenBudget = 8000,
    this.temperature = 0.8,
    this.timeout = const Duration(seconds: 90),
    this.maxAttempts = 1,
  }) : id = requireText(id, 'request ID'),
       messages = List.unmodifiable(messages) {
    if (this.messages.isEmpty || this.messages.last.role != AiRole.user ||
        maxOutputTokens < 1 || maxOutputTokens > 32768 ||
        inputTokenBudget < 1 || inputTokenBudget > 1000000 ||
        !temperature.isFinite || temperature < 0 || temperature > 2 ||
        timeout <= Duration.zero || timeout > const Duration(minutes: 5) ||
        maxAttempts < 1 || maxAttempts > 3) {
      throw const FormatException('Invalid AI request limits or messages');
    }
    var seenDialogue = false;
    for (final message in this.messages) {
      if (message.role == AiRole.system && seenDialogue) {
        throw const FormatException('System messages must precede dialogue');
      }
      if (message.role != AiRole.system) seenDialogue = true;
    }
  }

  final String id;
  final AiProfile profile;
  final AiTask task;
  final List<AiMessage> messages;
  final AiOutput output;
  final int maxOutputTokens;
  final int inputTokenBudget;
  final double temperature;
  final Duration timeout;
  final int maxAttempts;

  /// Heuristic, not provider tokenization. No additional token-count API call.
  int get estimatedInputTokens => messages.fold(0, (sum, message) =>
    sum + (utf8.encode(message.text).length + 2) ~/ 3 + 8);
}

final class AiUsage {
  const AiUsage({this.inputTokens, this.outputTokens, this.totalTokens});
  final int? inputTokens;
  final int? outputTokens;
  final int? totalTokens;
}

sealed class AiStreamEvent {
  const AiStreamEvent();
}

final class AiDelta extends AiStreamEvent {
  const AiDelta(this.text);
  final String text;
}

final class AiCompleted extends AiStreamEvent {
  const AiCompleted({
    required this.text, required this.usage, required this.attempts,
    required this.estimatedInputTokens,
  });
  final String text;
  final AiUsage usage;
  final int attempts;
  final int estimatedInputTokens;
}

final class AiModel {
  const AiModel({required this.id, this.contextTokens, this.outputTokens,
    this.knownFree = false, this.supportsJson = false});
  final String id;
  final int? contextTokens;
  final int? outputTokens;
  final bool knownFree;
  final bool supportsJson;
}

abstract interface class AiGateway {
  /// Exactly one completion on success. Failure is a typed stream error;
  /// deltas are provisional and must never be persisted as accepted turns.
  Stream<AiStreamEvent> generate(AiRequest request, AiCancellation cancellation);
  Future<List<AiModel>> discover(AiProfile profile, AiCancellation cancellation);
}

abstract interface class AiSecretStore {
  Future<String?> read(AiProfile profile);
  Future<void> write(AiProfile profile, String key);
  Future<void> delete(AiProfile profile);
}
