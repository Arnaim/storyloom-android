import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../application/ai_gateway.dart';
import 'ai_bounds.dart';

/// Separate v2 namespace; no legacy credential reads or silent migration.
final class SecureAiSecretStore implements AiSecretStore {
  SecureAiSecretStore({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
          );

  final FlutterSecureStorage _storage;
  String _key(AiProfile profile) =>
      'storyloom.v2.ai.secret.${profile.credentialScope}';

  @override
  Future<String?> read(AiProfile profile) async {
    try {
      return await _storage.read(key: _key(profile));
    } catch (_) {
      throw const AiFailure(AiFailureKind.credentialStore);
    }
  }

  @override
  Future<void> write(AiProfile profile, String key) async {
    final value = normalizeAiCredential(profile, key);
    try {
      await _storage.write(key: _key(profile), value: value);
    } catch (_) {
      throw const AiFailure(AiFailureKind.credentialStore);
    }
  }

  @override
  Future<void> delete(AiProfile profile) async {
    try {
      await _storage.delete(key: _key(profile));
    } catch (_) {
      throw const AiFailure(AiFailureKind.credentialStore);
    }
  }
}

/// Metadata only. The caller must explicitly save or delete credentials using
/// the secret store; switching the active model does not rotate credentials.
final class AiProfileStore {
  static const _key = 'storyloom.v2.ai.profiles';
  final SharedPreferences _preferences;
  AiProfileStore(this._preferences);

  List<AiProfile> load() {
    final raw = _preferences.getString(_key);
    if (raw == null) return const [];
    final values = decodeBoundedAiJson(
      raw,
      maxBytes: 64 * 1024,
      maxDepth: 4,
      maxNodes: 512,
    );
    if (values is! List || values.length > 16) {
      throw const FormatException('Invalid profile metadata');
    }
    final result = values.map(AiProfile.fromJson).toList();
    if (result.map((p) => p.id).toSet().length != result.length) {
      throw const FormatException('Duplicate profile IDs');
    }
    return List.unmodifiable(result);
  }

  Future<void> save(Iterable<AiProfile> profiles) async {
    final values = profiles.take(17).toList();
    if (values.length > 16 ||
        values.map((p) => p.id).toSet().length != values.length) {
      throw const FormatException('Duplicate profile IDs');
    }
    final encoded = jsonEncode(values.map((p) => p.toJson()).toList());
    if (aiUtf8Length(encoded) > 64 * 1024) {
      throw const FormatException('Profile metadata exceeds its limit');
    }
    final saved = await _preferences.setString(_key, encoded);
    if (!saved) throw const AiFailure(AiFailureKind.credentialStore);
  }
}
