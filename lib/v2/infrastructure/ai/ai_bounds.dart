import 'dart:convert';

import '../../application/ai_gateway.dart';
import '../../domain/json_value.dart';

final class _JsonContainer {
  _JsonContainer({required bool object})
    : keys = object ? <String>{} : null,
      expectsKey = object;
  final Set<String>? keys;
  bool expectsKey;
}

/// Scan before decoding, then inspect iteratively before recursive freezing.
/// This bounds provider-controlled nesting and allocations; exceptions never
/// retain rejected text or a provider's error message.
Object? decodeBoundedAiJson(
  String source, {
  required int maxBytes,
  int maxDepth = 32,
  int maxNodes = 100000,
}) {
  try {
    if (source.length > maxBytes || aiUtf8Length(source) > maxBytes) {
      throw const FormatException();
    }
    var depth = 0, syntaxNodes = 0, stringStart = 0;
    var quoted = false, escaped = false;
    var keyString = false;
    final containers = <_JsonContainer>[];
    for (var index = 0; index < source.length; index++) {
      final unit = source.codeUnitAt(index);
      if (quoted) {
        if (escaped) {
          escaped = false;
        } else if (unit == 92) {
          escaped = true;
        } else if (unit == 34) {
          quoted = false;
          if (keyString) {
            final key =
                jsonDecode(source.substring(stringStart, index + 1)) as String;
            if (!containers.last.keys!.add(key)) throw const FormatException();
            containers.last.expectsKey = false;
          }
        }
        continue;
      }
      if (unit == 34) {
        quoted = true;
        stringStart = index;
        keyString = containers.isNotEmpty && containers.last.expectsKey;
        syntaxNodes++;
      } else if (unit == 123 || unit == 91) {
        depth++;
        containers.add(_JsonContainer(object: unit == 123));
        syntaxNodes++;
        if (depth > maxDepth) throw const FormatException();
      } else if (unit == 125 || unit == 93) {
        depth--;
        if (depth < 0 || (containers.last.keys != null) != (unit == 125)) {
          throw const FormatException();
        }
        containers.removeLast();
      } else if (unit == 44) {
        syntaxNodes++;
        if (containers.isNotEmpty && containers.last.keys != null) {
          containers.last.expectsKey = true;
        }
      }
      if (syntaxNodes > maxNodes) throw const FormatException();
    }
    if (depth != 0 || quoted) throw const FormatException();
    final value = jsonDecode(source);
    final pending = <Object?>[value];
    var nodes = 0;
    while (pending.isNotEmpty) {
      if (++nodes > maxNodes) throw const FormatException();
      final item = pending.removeLast();
      if (item is String) {
        aiUtf8Length(item);
      } else if (item is Map) {
        pending.addAll(item.keys);
        pending.addAll(item.values);
      } else if (item is List) {
        pending.addAll(item);
      } else if (item is double && !item.isFinite) {
        throw const FormatException();
      }
    }
    return value;
  } catch (_) {
    throw const AiFailure(AiFailureKind.protocol);
  }
}

Map<String, Object?> decodeBoundedAiObject(
  String source, {
  int maxBytes = AiLimits.maxFrameBytes,
}) {
  final decoded = decodeBoundedAiJson(source, maxBytes: maxBytes);
  if (decoded is! Map) throw const AiFailure(AiFailureKind.protocol);
  return jsonObject(decoded);
}
