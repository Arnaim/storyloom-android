import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../application/ai_gateway.dart';
import '../../application/ai_usage.dart';
import 'ai_bounds.dart';

/// Only bounded counters/reservations/cooldowns live in this preferences key.
/// Missing data starts empty; corrupted data never silently resets a quota.
final class SharedAiUsageStore implements AiUsageStore {
  const SharedAiUsageStore(this.preferences);
  static const key = 'storyloom.v2.ai.usage';
  static const maxBytes = 64 * 1024;
  final SharedPreferences preferences;

  @override
  Future<AiUsageState> load() async {
    try {
      final raw = preferences.getString(key);
      if (raw == null) return AiUsageState();
      return AiUsageState.fromJson(
        decodeBoundedAiJson(
          raw,
          maxBytes: maxBytes,
          maxDepth: 6,
          maxNodes: 4096,
        ),
      );
    } catch (_) {
      throw const AiFailure(AiFailureKind.usageStore);
    }
  }

  @override
  Future<void> save(AiUsageState state) async {
    try {
      final encoded = jsonEncode(state.toJson());
      if (encoded.length > maxBytes ||
          aiUtf8Length(encoded) > maxBytes ||
          !await preferences.setString(key, encoded)) {
        throw const AiFailure(AiFailureKind.usageStore);
      }
    } catch (_) {
      throw const AiFailure(AiFailureKind.usageStore);
    }
  }
}
