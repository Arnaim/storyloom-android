import 'dart:convert';
import 'dart:typed_data';

import 'scenario_definition.dart';

/// A portable artwork attachment. Bytes are copied and never read from a path.
/// Header and container checks bound the canvas before a UI decodes pixels;
/// they deliberately do not replace the platform image decoder or check CRCs.
final class ScenarioAsset {
  factory ScenarioAsset({
    required String id,
    required String mimeType,
    required Iterable<int> bytes,
  }) {
    _requireAssetId(id);
    if (!_mimeTypes.contains(mimeType)) {
      throw const FormatException('Artwork must be PNG, JPEG, or WebP.');
    }
    final copy = <int>[];
    for (final byte in bytes) {
      if (copy.length == maxBytes) {
        throw const FormatException('Artwork exceeds the two MiB limit.');
      }
      if (byte < 0 || byte > 255) {
        throw const FormatException('Artwork contains an invalid byte.');
      }
      copy.add(byte);
    }
    final data = Uint8List.fromList(copy).asUnmodifiableView();
    final (width, height) = switch (mimeType) {
      'image/png' => _pngDimensions(data),
      'image/jpeg' => _jpegDimensions(data),
      'image/webp' => _webpDimensions(data),
      _ => throw const FormatException('Unsupported artwork format.'),
    };
    _requireDimensions(width, height);
    return ScenarioAsset._(id, mimeType, data, width, height);
  }

  const ScenarioAsset._(
    this.id,
    this.mimeType,
    this.bytes,
    this.width,
    this.height,
  );

  static const maxBytes = 2 * 1024 * 1024;
  static const maxDimension = 4096;
  static const _mimeTypes = {'image/png', 'image/jpeg', 'image/webp'};

  final String id;
  final String mimeType;
  final Uint8List bytes;
  final int width;
  final int height;

  Map<String, Object?> toJson() => {
    'id': id,
    'mimeType': mimeType,
    'data': base64Encode(bytes),
  };

  factory ScenarioAsset.fromJson(Object? value) {
    if (value is! Map ||
        value.length != 3 ||
        !value.containsKey('id') ||
        !value.containsKey('mimeType') ||
        !value.containsKey('data')) {
      throw const FormatException('Invalid artwork attachment fields.');
    }
    final id = value['id'];
    final mimeType = value['mimeType'];
    final data = value['data'];
    if (id is! String || mimeType is! String || data is! String) {
      throw const FormatException('Invalid artwork attachment values.');
    }
    if (data.length > 4 * ((maxBytes + 2) ~/ 3)) {
      throw const FormatException('Artwork exceeds the two MiB limit.');
    }
    Uint8List decoded;
    try {
      decoded = base64Decode(data);
    } on FormatException {
      throw const FormatException('Invalid base64 artwork attachment data.');
    }
    if (base64Encode(decoded) != data) {
      throw const FormatException('Artwork data must be canonical base64.');
    }
    return ScenarioAsset(id: id, mimeType: mimeType, bytes: decoded);
  }
}

/// Only explicit artwork fields are interpreted as references. Prose and
/// authored facts are never searched for path-like strings or rewritten.
abstract final class ScenarioArtwork {
  static const assetPrefix = 'scenario-asset:';
  static const _logo = 'assets/branding/logo.png';
  static final _cover = RegExp(r'^assets/covers/scenario(0[1-9]|1[0-6])\.jpg$');
  static final _legacyCover = RegExp(r'^assets/covers/scenario([1-9])\.jpg$');

  static void validateReference(Object? reference) {
    if (reference == null || reference == '') {
      return;
    }
    if (reference is! String) {
      throw const FormatException('Artwork reference must be a string.');
    }
    if (resolveBundled(reference) != null) {
      return;
    }
    if (reference.startsWith(assetPrefix)) {
      _requireAssetId(reference.substring(assetPrefix.length));
      return;
    }
    throw const FormatException(
      'Artwork must use a known bundled image or a scenario-asset ID. '
      'Create a portable authoring copy for local or remote artwork.',
    );
  }

  /// Legacy spelling is resolved for display only. The authored reference is
  /// retained in the scenario and in every exported package.
  static String? resolveBundled(String reference) {
    if (reference == _logo ||
        _cover.firstMatch(reference)?.end == reference.length) {
      return reference;
    }
    final legacy = _legacyCover.firstMatch(reference);
    if (legacy != null && legacy.end == reference.length) {
      return 'assets/covers/scenario0${legacy.group(1)}.jpg';
    }
    return null;
  }

  static Set<String> referencedAssetIds(ScenarioDefinition scenario) {
    final result = <String>{};
    void add(Object? reference) {
      validateReference(reference);
      if (reference is String && reference.startsWith(assetPrefix)) {
        result.add(reference.substring(assetPrefix.length));
      }
    }

    add(scenario.source['cover_art']);
    add(scenario.source['background_art']);
    for (final entity in [...scenario.actors, ...scenario.locations]) {
      add(entity.source['image']);
    }
    for (final field in ['npcs', 'locations']) {
      final retained = scenario.source[field];
      if (retained == null) {
        continue;
      }
      if (retained is! List) {
        throw const FormatException('Invalid retained artwork entity list.');
      }
      for (final entity in retained) {
        if (entity is! Map) {
          throw const FormatException('Invalid retained artwork entity.');
        }
        add(entity['image']);
      }
    }
    return Set.unmodifiable(result);
  }
}

final _assetId = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$');

void _requireAssetId(String id) {
  if (_assetId.firstMatch(id)?.end != id.length || id.contains('..')) {
    throw const FormatException('Invalid portable artwork ID.');
  }
}

Never _badImage() =>
    throw const FormatException('Invalid artwork image header.');

void _requireDimensions(int width, int height) {
  if (width < 1 ||
      height < 1 ||
      width > ScenarioAsset.maxDimension ||
      height > ScenarioAsset.maxDimension) {
    throw const FormatException(
      'Artwork canvas must be between 1 and 4096 pixels.',
    );
  }
}

int _be16(List<int> data, int offset) => (data[offset] << 8) | data[offset + 1];
int _be32(List<int> data, int offset) =>
    (data[offset] << 24) |
    (data[offset + 1] << 16) |
    (data[offset + 2] << 8) |
    data[offset + 3];
int _le16(List<int> data, int offset) => data[offset] | (data[offset + 1] << 8);
int _le24(List<int> data, int offset) =>
    data[offset] | (data[offset + 1] << 8) | (data[offset + 2] << 16);
int _le32(List<int> data, int offset) =>
    data[offset] |
    (data[offset + 1] << 8) |
    (data[offset + 2] << 16) |
    (data[offset + 3] << 24);

bool _matches(List<int> data, int offset, List<int> signature) {
  if (offset < 0 || offset + signature.length > data.length) {
    return false;
  }
  for (var i = 0; i < signature.length; i++) {
    if (data[offset + i] != signature[i]) {
      return false;
    }
  }
  return true;
}

String _fourCc(List<int> data, int offset) =>
    String.fromCharCodes(data.sublist(offset, offset + 4));

(int, int) _pngDimensions(List<int> data) {
  if (!_matches(data, 0, [137, 80, 78, 71, 13, 10, 26, 10]) ||
      data.length < 45 ||
      _be32(data, 8) != 13 ||
      _fourCc(data, 12) != 'IHDR') {
    _badImage();
  }
  final width = _be32(data, 16);
  final height = _be32(data, 20);
  _requireDimensions(width, height);
  final depths = switch (data[25]) {
    0 => const {1, 2, 4, 8, 16},
    2 || 4 || 6 => const {8, 16},
    3 => const {1, 2, 4, 8},
    _ => const <int>{},
  };
  if (!depths.contains(data[24]) ||
      data[26] != 0 ||
      data[27] != 0 ||
      data[28] > 1) {
    _badImage();
  }
  var offset = 8;
  var imageData = false;
  var chunks = 0;
  while (offset + 12 <= data.length) {
    if (++chunks > 4096) {
      _badImage();
    }
    final size = _be32(data, offset);
    final type = _fourCc(data, offset + 4);
    if (size > data.length - offset - 12 || (type == 'IHDR' && offset != 8)) {
      _badImage();
    }
    if (type == 'acTL' || type == 'fcTL' || type == 'fdAT') {
      throw const FormatException('Animated artwork is not supported.');
    }
    if (type == 'IDAT') {
      imageData = true;
    }
    offset += 12 + size;
    if (type == 'IEND') {
      if (size != 0 || !imageData || offset != data.length) {
        _badImage();
      }
      return (width, height);
    }
  }
  _badImage();
}

(int, int) _jpegDimensions(List<int> data) {
  if (data.length < 4 ||
      !_matches(data, 0, [0xff, 0xd8]) ||
      !_matches(data, data.length - 2, [0xff, 0xd9])) {
    _badImage();
  }
  const frameMarkers = {
    0xc0,
    0xc1,
    0xc2,
    0xc3,
    0xc5,
    0xc6,
    0xc7,
    0xc9,
    0xca,
    0xcb,
    0xcd,
    0xce,
    0xcf,
  };
  var offset = 2;
  (int, int)? dimensions;
  while (offset < data.length - 2) {
    if (data[offset++] != 0xff) {
      _badImage();
    }
    while (offset < data.length && data[offset] == 0xff) {
      offset++;
    }
    if (offset >= data.length) {
      _badImage();
    }
    final marker = data[offset++];
    if (marker == 0 || marker == 0xd8 || marker == 0xd9) {
      _badImage();
    }
    if (marker == 0x01 || (marker >= 0xd0 && marker <= 0xd7)) {
      continue;
    }
    if (offset + 2 > data.length) {
      _badImage();
    }
    final size = _be16(data, offset);
    if (size < 2 || size > data.length - offset - 2) {
      _badImage();
    }
    if (frameMarkers.contains(marker)) {
      if (size < 8 || dimensions != null) {
        _badImage();
      }
      final channels = data[offset + 7];
      if (data[offset + 2] != 8 ||
          channels < 1 ||
          channels > 4 ||
          size != 8 + 3 * channels) {
        _badImage();
      }
      dimensions = (_be16(data, offset + 5), _be16(data, offset + 3));
      _requireDimensions(dimensions.$1, dimensions.$2);
    }
    if (marker == 0xda) {
      if (dimensions == null || size < 6) {
        _badImage();
      }
      return dimensions;
    }
    offset += size;
  }
  _badImage();
}

(int, int) _webpDimensions(List<int> data) {
  if (data.length < 20 ||
      _fourCc(data, 0) != 'RIFF' ||
      _fourCc(data, 8) != 'WEBP' ||
      _le32(data, 4) + 8 != data.length) {
    _badImage();
  }
  var offset = 12;
  (int, int)? dimensions;
  (int, int)? canvas;
  var chunks = 0;
  while (offset + 8 <= data.length) {
    if (++chunks > 4096) {
      _badImage();
    }
    final type = _fourCc(data, offset);
    final size = _le32(data, offset + 4);
    final start = offset + 8;
    if (size > data.length - start || start + size + (size & 1) > data.length) {
      _badImage();
    }
    if (size.isOdd && data[start + size] != 0) {
      _badImage();
    }
    if (type == 'VP8X') {
      if (offset != 12 ||
          size != 10 ||
          (data[start] & 0xc1) != 0 ||
          _le24(data, start + 1) != 0) {
        _badImage();
      }
      if ((data[start] & 0x02) != 0) {
        throw const FormatException('Animated artwork is not supported.');
      }
      canvas = (_le24(data, start + 4) + 1, _le24(data, start + 7) + 1);
      _requireDimensions(canvas.$1, canvas.$2);
    } else if (type == 'VP8 ') {
      if (dimensions != null ||
          size < 10 ||
          (data[start] & 1) != 0 ||
          !_matches(data, start + 3, [0x9d, 0x01, 0x2a])) {
        _badImage();
      }
      dimensions = (
        _le16(data, start + 6) & 0x3fff,
        _le16(data, start + 8) & 0x3fff,
      );
    } else if (type == 'VP8L') {
      if (dimensions != null || size < 5 || data[start] != 0x2f) {
        _badImage();
      }
      final bits = _le32(data, start + 1);
      if ((bits >> 29) != 0) {
        _badImage();
      }
      dimensions = ((bits & 0x3fff) + 1, ((bits >> 14) & 0x3fff) + 1);
    } else if (type == 'ANIM' || type == 'ANMF') {
      throw const FormatException('Animated artwork is not supported.');
    }
    offset = start + size + (size & 1);
  }
  if (offset != data.length ||
      dimensions == null ||
      (canvas != null && canvas != dimensions)) {
    _badImage();
  }
  _requireDimensions(dimensions.$1, dimensions.$2);
  return dimensions;
}
