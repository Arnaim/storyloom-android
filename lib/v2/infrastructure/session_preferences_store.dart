import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../application/ai_gateway.dart';
import '../application/session_preferences.dart';

/// A v2-only metadata namespace. This adapter never reads legacy preferences
/// or credentials and never writes an API key to SharedPreferences.
final class SharedSessionPreferencesStore implements SessionPreferencesStore {
  const SharedSessionPreferencesStore(this.preferences);

  static const key = 'storyloom.v2.reader.preferences';
  final SharedPreferences preferences;

  @override
  Future<SessionPreferences> load() async {
    try {
      final raw = preferences.getString(key);
      if (raw == null) return SessionPreferences();
      if (raw.length > 16 * 1024) {
        throw const FormatException('Saved preferences exceed their limit');
      }
      return SessionPreferences.fromJson(jsonDecode(raw));
    } catch (failure) {
      // Nested profile parsing and a wrong SharedPreferences value type can
      // throw cast/enum errors. Treat only malformed metadata as recoverable;
      // genuine storage failures must still reach startup's retry screen.
      if (failure is FormatException ||
          failure is ArgumentError ||
          failure is TypeError) {
        throw const FormatException('Saved preferences could not be read');
      }
      rethrow;
    }
  }

  @override
  Future<void> save(SessionPreferences value) async {
    final encoded = jsonEncode(value.toJson());
    if (!await preferences.setString(key, encoded)) {
      throw const AiFailure(AiFailureKind.credentialStore);
    }
  }
}
