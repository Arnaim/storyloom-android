import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../domain/adventure_backup.dart';
import 'scenario_file_access.dart';

/// Only an explicitly selected source/destination is used. Cancelled chooser
/// actions have no fallback path and never authorize clipboard/cloud copies.
abstract interface class AdventureBackupFiles {
  Future<ScenarioPickedFile?> pickBackup();
  Future<bool> saveBackup({required String fileName, required Uint8List bytes});
}

final class NativeAdventureBackupFiles implements AdventureBackupFiles {
  const NativeAdventureBackupFiles();

  @override
  Future<ScenarioPickedFile?> pickBackup() async {
    final file = await FilePicker.pickFile(
      dialogTitle: 'Choose an adventure backup',
      // Custom backup extensions may have a generic MIME type on Android.
      // Selection grants no trust: the bounded backup codec checks the bytes.
      type: FileType.any,
    );
    if (file == null) return null;
    return ScenarioPickedFile(
      name: file.name,
      declaredSize: file.lengthSync(),
      openRead: file.readAsByteStream,
    );
  }

  @override
  Future<bool> saveBackup({
    required String fileName,
    required Uint8List bytes,
  }) async =>
      await FilePicker.saveFile(
        dialogTitle: 'Save adventure backup',
        fileName: fileName,
        mimeType: 'application/json',
        bytes: bytes,
      ) !=
      null;
}

AdventureBackup _decode(Uint8List bytes) =>
    const AdventureBackupCodec().decodeBytes(bytes);

Uint8List _encode(AdventureBackup backup) => Uint8List.fromList(
  utf8.encode(const AdventureBackupCodec().encode(backup)),
);

/// Parsing, graph validation and JSON encoding run outside the native UI
/// isolate. SQLite access remains with its one runtime owner.
Future<AdventureBackup> decodeAdventureBackup(Uint8List bytes) =>
    compute(_decode, bytes, debugLabel: 'adventure-backup-validate');

Future<Uint8List> encodeAdventureBackup(AdventureBackup backup) =>
    compute(_encode, backup, debugLabel: 'adventure-backup-encode');
