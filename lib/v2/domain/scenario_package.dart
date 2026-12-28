import 'dart:convert';

import 'json_value.dart';
import 'scenario_assets.dart';
import 'scenario_definition.dart';
import 'scenario_validation.dart';

/// A complete, portable authoring revision. Runtime adventures, provider
/// settings, and external image paths are not part of this format.
final class ScenarioPackage {
  factory ScenarioPackage({
    required ScenarioDefinition scenario,
    Iterable<ScenarioAsset> assets = const [],
  }) => ScenarioPackage._validated(
    const ScenarioValidator().requireValid(scenario),
    assets,
  );

  const ScenarioPackage._(this.scenario, this.assets);

  static const format = 'storyloom.scenario';
  static const formatVersion = 1;
  static const maxAssets = 64;
  static const maxAssetBytes = 8 * 1024 * 1024;

  final ScenarioDefinition scenario;
  final List<ScenarioAsset> assets;

  static ScenarioPackage _validated(
    ScenarioDefinition scenario,
    Iterable<ScenarioAsset> assets,
  ) {
    final copy = <ScenarioAsset>[];
    final ids = <String>{};
    var total = 0;
    for (final asset in assets) {
      if (copy.length == maxAssets) {
        throw const FormatException(
          'A scenario supports at most 64 artwork assets.',
        );
      }
      if (!ids.add(asset.id)) {
        throw const FormatException('Duplicate artwork attachment ID.');
      }
      total += asset.bytes.length;
      if (total > maxAssetBytes) {
        throw const FormatException(
          'Scenario artwork exceeds the eight MiB limit.',
        );
      }
      copy.add(asset);
    }
    final references = ScenarioArtwork.referencedAssetIds(scenario);
    if (!ids.containsAll(references)) {
      throw const FormatException(
        'A referenced artwork attachment is missing.',
      );
    }
    if (!references.containsAll(ids)) {
      throw const FormatException(
        'The package includes unused artwork attachments.',
      );
    }
    copy.sort((left, right) => left.id.compareTo(right.id));
    return ScenarioPackage._(scenario, List.unmodifiable(copy));
  }

  Map<String, Object?> toJson() => {
    'format': format,
    'version': formatVersion,
    'scenario': scenario.toJson(),
    'assets': assets.map((asset) => asset.toJson()).toList(),
  };

  factory ScenarioPackage.fromJson(Object? value) {
    _PackageJsonBudget().check(value);
    if (value is! Map ||
        value.length != 4 ||
        !value.containsKey('format') ||
        !value.containsKey('version') ||
        !value.containsKey('scenario') ||
        !value.containsKey('assets')) {
      throw const FormatException('Expected a standalone scenario package.');
    }
    if (value['format'] != format ||
        value['version'] is! int ||
        value['version'] != formatVersion) {
      throw const FormatException(
        'Unsupported scenario package format or version.',
      );
    }
    final rawAssets = value['assets'];
    if (rawAssets is! List || rawAssets.length > maxAssets) {
      throw const FormatException('Invalid scenario artwork attachment list.');
    }
    final definition = const ScenarioValidator().requireValid(
      value['scenario'],
    );
    return ScenarioPackage._validated(
      definition,
      rawAssets.map(ScenarioAsset.fromJson),
    );
  }
}

final class ScenarioPackageCodec {
  const ScenarioPackageCodec();

  static const maxBytes = 16 * 1024 * 1024;
  // One envelope level plus its fields and all 64 asset objects fit outside
  // the independently validated scenario's 32-level / 100000-node budget.
  static const maxDepth = 33;
  static const maxNodes = 100512;

  String encode(ScenarioPackage package) {
    final value = package.toJson();
    _PackageJsonBudget().check(value);
    return canonicalJson(value);
  }

  ScenarioPackage decode(String text) => ScenarioPackage.fromJson(
    _parseScenarioJson(text, maxBytes, maxDepth, maxNodes),
  );

  ScenarioPackage decodeBytes(List<int> bytes) {
    if (bytes.length > maxBytes) {
      throw const FormatException('Scenario package exceeds the 16 MiB limit.');
    }
    for (final byte in bytes) {
      if (byte < 0 || byte > 255) {
        throw const FormatException('Invalid UTF-8 scenario package bytes.');
      }
    }
    String text;
    try {
      text = utf8.decode(bytes, allowMalformed: false);
    } on FormatException {
      throw const FormatException('Scenario package must contain valid UTF-8.');
    }
    return decode(text);
  }
}

/// Shared parser for package and explicit standalone legacy import. Bounds
/// apply before recursive freezing or model construction, including decoded
/// duplicate object keys such as "id" and "\u0069d". The result is raw JSON;
/// callers must still validate the appropriate document schema.
Object? parseScenarioJson(
  String text, {
  int maxBytes = ScenarioValidator.maxDocumentBytes,
}) => _parseScenarioJson(
  text,
  maxBytes,
  ScenarioValidator.maxJsonDepth,
  ScenarioValidator.maxJsonNodes,
);

Object? _parseScenarioJson(
  String text,
  int maxBytes,
  int maxDepth,
  int maxNodes,
) {
  if (maxBytes < 1 || maxBytes > ScenarioPackageCodec.maxBytes) {
    throw ArgumentError.value(maxBytes, 'maxBytes', 'Invalid JSON byte limit.');
  }
  return parseBoundedJson(
    text,
    maxBytes: maxBytes,
    maxDepth: maxDepth,
    maxNodes: maxNodes,
  );
}

/// Shared strict parser for portable scenario and adventure documents. The
/// caller selects a smaller budget and validates its own envelope afterwards.
/// These limits are checked before model construction or recursive freezing.
Object? parseBoundedJson(
  String text, {
  required int maxBytes,
  required int maxDepth,
  required int maxNodes,
}) {
  _checkBounds(maxBytes, maxDepth, maxNodes);
  _utf8Length(text, maxBytes);
  return _BoundedJsonParser(text, maxBytes, maxDepth, maxNodes).parse();
}

/// Applies the same structural/encoded-size budget to programmatic JSON.
void checkBoundedJson(
  Object? value, {
  required int maxBytes,
  required int maxDepth,
  required int maxNodes,
}) {
  _checkBounds(maxBytes, maxDepth, maxNodes);
  _PackageJsonBudget(maxBytes, maxDepth, maxNodes).check(value);
}

void _checkBounds(int bytes, int depth, int nodes) {
  if (bytes < 1 || bytes > 32 * 1024 * 1024 ||
      depth < 1 || depth > 40 || nodes < 1 || nodes > 1000000) {
    throw ArgumentError('Invalid portable JSON budget.');
  }
}

int _utf8Length(String value, int limit) {
  if (value.length > limit) {
    throw const FormatException('Scenario JSON exceeds its byte limit.');
  }
  var length = 0;
  for (var i = 0; i < value.length; i++) {
    final unit = value.codeUnitAt(i);
    if (unit < 0x80) {
      length++;
    } else if (unit < 0x800) {
      length += 2;
    } else if (unit >= 0xd800 && unit <= 0xdbff) {
      if (++i >= value.length) {
        throw const FormatException('Scenario JSON contains invalid Unicode.');
      }
      final low = value.codeUnitAt(i);
      if (low < 0xdc00 || low > 0xdfff) {
        throw const FormatException('Scenario JSON contains invalid Unicode.');
      }
      length += 4;
    } else if (unit >= 0xdc00 && unit <= 0xdfff) {
      throw const FormatException('Scenario JSON contains invalid Unicode.');
    } else {
      length += 3;
    }
    if (length > limit) {
      throw const FormatException('Scenario JSON exceeds its byte limit.');
    }
  }
  return length;
}

final class _BoundedJsonParser {
  _BoundedJsonParser(this.text, this.maxBytes, this.maxDepth, this.maxNodes);

  final String text;
  final int maxBytes;
  final int maxDepth;
  final int maxNodes;
  int offset = 0;
  int nodes = 0;

  Never _invalid() => throw const FormatException('Malformed scenario JSON.');

  Object? parse() {
    final result = _value(0);
    _space();
    if (offset != text.length) {
      _invalid();
    }
    return result;
  }

  void _node() {
    if (++nodes > maxNodes) {
      throw const FormatException('Scenario JSON has too many values.');
    }
  }

  void _space() {
    while (offset < text.length) {
      final unit = text.codeUnitAt(offset);
      if (unit != 0x20 && unit != 0x09 && unit != 0x0a && unit != 0x0d) {
        return;
      }
      offset++;
    }
  }

  bool _take(int unit) {
    if (offset < text.length && text.codeUnitAt(offset) == unit) {
      offset++;
      return true;
    }
    return false;
  }

  Object? _value(int depth) {
    if (depth > maxDepth) {
      throw const FormatException('Scenario JSON exceeds its nesting limit.');
    }
    _node();
    _space();
    if (offset >= text.length) {
      _invalid();
    }
    return switch (text.codeUnitAt(offset)) {
      0x7b => _object(depth),
      0x5b => _array(depth),
      0x22 => _string(),
      0x74 => _literal('true', true),
      0x66 => _literal('false', false),
      0x6e => _literal('null', null),
      0x2d || >= 0x30 && <= 0x39 => _number(),
      _ => _invalid(),
    };
  }

  Map<String, Object?> _object(int depth) {
    offset++;
    _space();
    final result = <String, Object?>{};
    if (_take(0x7d)) {
      return result;
    }
    while (true) {
      _space();
      if (offset >= text.length || text.codeUnitAt(offset) != 0x22) {
        _invalid();
      }
      _node();
      final key = _string();
      if (result.containsKey(key)) {
        throw const FormatException(
          'Scenario JSON contains a duplicate object key.',
        );
      }
      _space();
      if (!_take(0x3a)) {
        _invalid();
      }
      result[key] = _value(depth + 1);
      _space();
      if (_take(0x7d)) {
        return result;
      }
      if (!_take(0x2c)) {
        _invalid();
      }
    }
  }

  List<Object?> _array(int depth) {
    offset++;
    _space();
    final result = <Object?>[];
    if (_take(0x5d)) {
      return result;
    }
    while (true) {
      result.add(_value(depth + 1));
      _space();
      if (_take(0x5d)) {
        return result;
      }
      if (!_take(0x2c)) {
        _invalid();
      }
    }
  }

  String _string() {
    final start = offset++;
    while (offset < text.length) {
      final unit = text.codeUnitAt(offset++);
      if (unit == 0x22) {
        String decoded;
        try {
          decoded = jsonDecode(text.substring(start, offset)) as String;
        } on FormatException {
          _invalid();
        }
        _utf8Length(decoded, maxBytes);
        return decoded;
      }
      if (unit < 0x20) {
        _invalid();
      }
      if (unit == 0x5c) {
        if (offset >= text.length) {
          _invalid();
        }
        offset++;
      }
    }
    _invalid();
  }

  Object? _literal(String token, Object? value) {
    if (!text.startsWith(token, offset)) {
      _invalid();
    }
    offset += token.length;
    return value;
  }

  bool _digit() =>
      offset < text.length &&
      text.codeUnitAt(offset) >= 0x30 &&
      text.codeUnitAt(offset) <= 0x39;

  num _number() {
    final start = offset;
    _take(0x2d);
    if (!_digit()) {
      _invalid();
    }
    if (!_take(0x30)) {
      while (_digit()) {
        offset++;
      }
    }
    var floating = false;
    if (_take(0x2e)) {
      floating = true;
      if (!_digit()) {
        _invalid();
      }
      while (_digit()) {
        offset++;
      }
    }
    if (_take(0x65) || _take(0x45)) {
      floating = true;
      if (!_take(0x2b)) {
        _take(0x2d);
      }
      if (!_digit()) {
        _invalid();
      }
      while (_digit()) {
        offset++;
      }
    }
    final token = text.substring(start, offset);
    final number = floating ? double.tryParse(token) : int.tryParse(token);
    if (number == null || !number.isFinite) {
      throw const FormatException('Scenario JSON number is out of range.');
    }
    return number;
  }
}

/// Programmatic fromJson callers receive the same depth/node/size protections
/// before any recursive freeze. Text callers additionally reject duplicate keys.
final class _PackageJsonBudget {
  _PackageJsonBudget([
    this.maxBytes = ScenarioPackageCodec.maxBytes,
    this.maxDepth = ScenarioPackageCodec.maxDepth,
    this.maxNodes = ScenarioPackageCodec.maxNodes,
  ]);

  final int maxBytes, maxDepth, maxNodes;
  int nodes = 0;
  int bytes = 0;

  void _node() {
    if (++nodes > maxNodes) {
      throw const FormatException('Scenario JSON has too many values.');
    }
  }

  void _add(int count) {
    bytes += count;
    if (bytes > maxBytes) {
      throw const FormatException('Scenario package exceeds the 16 MiB limit.');
    }
  }

  void _string(String value) {
    // UTF-8 validation happens before counting the extra JSON escaping bytes.
    _add(_utf8Length(value, maxBytes) + 2);
    for (final unit in value.codeUnits) {
      if (unit == 0x22 || unit == 0x5c) {
        _add(1);
      } else if (unit < 0x20) {
        _add(switch (unit) {
          0x08 || 0x09 || 0x0a || 0x0c || 0x0d => 1,
          _ => 5,
        });
      }
    }
  }

  void check(Object? value, [int depth = 0]) {
    if (depth > maxDepth) {
      throw const FormatException('Scenario JSON exceeds its nesting limit.');
    }
    _node();
    if (value == null) {
      _add(4);
    } else if (value is String) {
      _string(value);
    } else if (value is bool || value is int) {
      _add(value.toString().length);
    } else if (value is double && value.isFinite) {
      _add(jsonEncode(value).length);
    } else if (value is List) {
      _add(2);
      for (var i = 0; i < value.length; i++) {
        if (i > 0) {
          _add(1);
        }
        check(value[i], depth + 1);
      }
    } else if (value is Map) {
      _add(2);
      var first = true;
      for (final entry in value.entries) {
        if (entry.key is! String) {
          throw const FormatException(
            'Scenario JSON object keys must be strings.',
          );
        }
        if (!first) {
          _add(1);
        }
        first = false;
        _node();
        _string(entry.key as String);
        _add(1);
        check(entry.value, depth + 1);
      }
    } else {
      throw const FormatException(
        'Scenario package contains a non-JSON value.',
      );
    }
  }
}
