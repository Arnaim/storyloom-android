import 'dart:convert';

/// Deeply immutable, canonical JSON. Reject non-JSON values rather than
/// silently serializing mutable objects or lossy numeric values.
Object? freezeJson(Object? value) {
  if (value == null || value is String || value is bool || value is int) {
    return value;
  }
  if (value is double && value.isFinite) return value;
  if (value is List) {
    return List<Object?>.unmodifiable(value.map(freezeJson));
  }
  if (value is Map) {
    final keys = value.keys.map((key) {
      if (key is! String) throw const FormatException('Non-string JSON key');
      return key;
    }).toList()..sort();
    return Map<String, Object?>.unmodifiable({
      for (final key in keys) key: freezeJson(value[key]),
    });
  }
  throw const FormatException('Unsupported JSON value');
}

Map<String, Object?> jsonObject(Object? value) {
  if (value is! Map) throw const FormatException('Expected JSON object');
  return freezeJson(value) as Map<String, Object?>;
}

String canonicalJson(Object? value) => jsonEncode(freezeJson(value));

Map<String, Object?> decodeObject(String value) => jsonObject(jsonDecode(value));

String requireText(Object? value, String field) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing or invalid $field');
  }
  return value;
}

int requireInt(Object? value, String field, {int min = 0}) {
  if (value is! int || value < min) {
    throw FormatException('Invalid $field');
  }
  return value;
}

List<Object?> requireList(Object? value, String field) {
  if (value is! List) throw FormatException('Invalid $field');
  return List<Object?>.unmodifiable(value);
}
