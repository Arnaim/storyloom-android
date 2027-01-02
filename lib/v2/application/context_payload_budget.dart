import '../domain/json_value.dart';
import 'ai_gateway.dart';

/// Exact accounting under Storyloom's existing local token heuristic.
/// Canonical JSON object fields are independent serialized fragments. Only
/// the changed field is encoded for each packing attempt. Unchanged cast,
/// rules, current action and other fields are not repeatedly serialized.
final class ContextPayloadBudget {
  ContextPayloadBudget({
    required this.system,
    required this.inputTokenBudget,
    required Map<String, Object?> requiredFields,
  }) {
    if (system.role != AiRole.system || inputTokenBudget < 1) {
      throw const FormatException('Invalid narration budget');
    }
    for (final entry in requiredFields.entries) {
      if (!trySet(entry.key, entry.value)) {
        throw const AiFailure(AiFailureKind.budget);
      }
    }
    if (!_fits(_payloadBytes, inputTokenBudget)) {
      throw const AiFailure(AiFailureKind.budget);
    }
  }

  final AiMessage system;
  final int inputTokenBudget;
  final _fields = <String, ({String json, int bytes})>{};
  int _payloadBytes = 2; // braces

  int _estimate(int bytes) =>
      estimateAiMessageTokens(system.utf8Bytes) + estimateAiMessageTokens(bytes);

  int get estimatedInputTokens => _estimate(_payloadBytes);

  bool _fits(int bytes, int ceiling) =>
      bytes <= AiLimits.maxMessageBytes &&
      bytes + system.utf8Bytes <= AiLimits.maxRequestBytes &&
      _estimate(bytes) <= ceiling &&
      _estimate(bytes) <= inputTokenBudget;

  /// Atomically replace or add a single field, or leave the previous
  /// serialized snapshot untouched. Caller-owned lists may be mutated and
  /// rolled back without changing an already accepted fragment.
  bool trySet(String key, Object? value, {int? ceiling}) {
    final json = '${canonicalJson(key)}:${canonicalJson(value)}';
    final bytes = aiUtf8Length(json);
    final old = _fields[key];
    final comma = old == null && _fields.isNotEmpty ? 1 : 0;
    final next = _payloadBytes + bytes - (old?.bytes ?? 0) + comma;
    if (!_fits(next, ceiling ?? inputTokenBudget)) return false;
    _fields[key] = (json: json, bytes: bytes);
    _payloadBytes = next;
    return true;
  }

  /// Same fields and exact byte count as canonicalPayload, but place the
  /// conversation and current player intent last instead of alphabetically.
  String get narrationPayload {
    const tail = ['recentTurns', 'storyNote', 'rewriteDirection', 'action', 'roleplaySegments'];
    final keys = _fields.keys.where((key) => !tail.contains(key)).toList()..sort();
    keys.addAll(tail.where(_fields.containsKey));
    return '{${keys.map((key) => _fields[key]!.json).join(',')}}';
  }

  String get canonicalPayload {
    final keys = _fields.keys.toList()..sort();
    return '{${keys.map((key) => _fields[key]!.json).join(',')}}';
  }
}
