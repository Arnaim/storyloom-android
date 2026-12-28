import 'dart:convert';

import 'adventure_backup.dart';
import 'json_value.dart';
import 'scenario_package.dart';

final class AdventureBackupCodec {
  const AdventureBackupCodec();

  static const maxBytes = AdventureBackupLimits.maxBytes;

  String encode(AdventureBackup backup) {
    final data = backup.toJson();
    checkBoundedJson(data, maxBytes: maxBytes,
      maxDepth: AdventureBackupLimits.maxDepth, maxNodes: AdventureBackupLimits.maxNodes);
    return canonicalJson(data);
  }

  AdventureBackup decode(String text) {
    try {
      return AdventureBackup.fromJson(parseBoundedJson(text,
        maxBytes: maxBytes, maxDepth: AdventureBackupLimits.maxDepth,
        maxNodes: AdventureBackupLimits.maxNodes));
    } on FormatException {
      throw const FormatException('Invalid or unsupported adventure backup, or a backup limit was exceeded.');
    } on ArgumentError {
      throw const FormatException('Invalid adventure backup value.');
    } on TypeError {
      throw const FormatException('Invalid adventure backup field type.');
    } on StateError {
      throw const FormatException('Invalid adventure backup history.');
    }
  }

  AdventureBackup decodeBytes(List<int> bytes) {
    if (bytes.length > maxBytes) {
      throw const FormatException('Adventure backup exceeds the 32 MiB limit.');
    }
    for (final byte in bytes) {
      if (byte < 0 || byte > 255) {
        throw const FormatException('Adventure backup must contain valid UTF-8.');
      }
    }
    String text;
    try {
      text = utf8.decode(bytes, allowMalformed: false);
    } on FormatException {
      throw const FormatException('Adventure backup must contain valid UTF-8.');
    }
    return decode(text);
  }
}
