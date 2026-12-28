import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// A file explicitly returned by a chooser. The UI never opens an authored
/// artwork path or converts an imported string into a file/network resource.
final class ScenarioPickedFile {
  const ScenarioPickedFile({
    required this.name,
    required this.openRead,
    this.declaredSize,
  });

  final String name;
  final int? declaredSize;
  final Stream<List<int>> Function() openRead;
}

/// Injectable chooser boundary. Null/false always means cancellation and
/// does not authorize a different file, destination, or fallback operation.
abstract interface class ScenarioFileAccess {
  Future<ScenarioPickedFile?> pickScenario();
  Future<ScenarioPickedFile?> pickArtwork();
  Future<bool> saveScenario({
    required String fileName,
    required Uint8List bytes,
  });
}

final class NativeScenarioFileAccess implements ScenarioFileAccess {
  const NativeScenarioFileAccess();

  Future<ScenarioPickedFile?> _pick({required bool artwork}) async {
    final file = await FilePicker.pickFile(
      dialogTitle: artwork
          ? 'Choose scenario artwork'
          : 'Choose a scenario file',
      // Android document providers can label our custom extension as binary.
      // The bounded scenario codec validates every selected document's bytes.
      type: artwork ? FileType.custom : FileType.any,
      allowedExtensions: artwork ? ['png', 'jpg', 'jpeg', 'webp'] : null,
    );
    if (file == null) {
      return null;
    }
    return ScenarioPickedFile(
      name: file.name,
      declaredSize: file.lengthSync(),
      openRead: file.readAsByteStream,
    );
  }

  @override
  Future<ScenarioPickedFile?> pickScenario() => _pick(artwork: false);

  @override
  Future<ScenarioPickedFile?> pickArtwork() => _pick(artwork: true);

  @override
  Future<bool> saveScenario({
    required String fileName,
    required Uint8List bytes,
  }) async =>
      await FilePicker.saveFile(
        dialogTitle: 'Save scenario package',
        fileName: fileName,
        mimeType: 'application/json',
        bytes: bytes,
      ) !=
      null;
}

/// Counts every streamed chunk before copying it. A small or absent reported
/// size cannot bypass the bound, and an overflow cancels the subscription.
Future<Uint8List> readScenarioFile(
  ScenarioPickedFile file, {
  required int maxBytes,
}) async {
  if (maxBytes < 1) {
    throw ArgumentError.value(maxBytes, 'maxBytes');
  }
  final declared = file.declaredSize;
  if (declared != null && (declared < 0 || declared > maxBytes)) {
    throw const FormatException(
      'The selected file exceeds the permitted size.',
    );
  }
  final result = BytesBuilder();
  var size = 0;
  await for (final chunk in file.openRead()) {
    if (chunk.length > maxBytes - size) {
      throw const FormatException(
        'The selected file exceeds the permitted size.',
      );
    }
    for (final byte in chunk) {
      if (byte < 0 || byte > 255) {
        throw const FormatException(
          'The selected file contains invalid bytes.',
        );
      }
    }
    size += chunk.length;
    result.add(chunk);
  }
  return result.takeBytes();
}
