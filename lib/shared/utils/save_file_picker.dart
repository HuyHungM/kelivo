import 'dart:io';

import 'package:path/path.dart' as p;

import '../../core/services/native_file_save.dart';

/// Saves an existing file without loading its contents into Dart memory.
/// Returns the suggested name, or null when the picker is cancelled.
Future<String?> saveHostFileWithPicker({
  required File file,
  String? fileName,
  String? dialogTitle,
}) async {
  final name = fileName ?? p.basename(file.path);
  final saved = await NativeFileSave.saveFileFromPath(
    sourcePath: file.path,
    fileName: name,
    dialogTitle: dialogTitle,
  );
  return saved ? name : null;
}

/// Saves bytes through the native picker and removes the temporary source.
Future<String?> saveBytesWithPicker({
  required List<int> bytes,
  required String fileName,
  String? dialogTitle,
}) async {
  final staging = await Directory.systemTemp.createTemp('kelivo_file_export_');
  try {
    final source = await File(
      p.join(staging.path, 'source'),
    ).writeAsBytes(bytes, flush: true);
    return await saveHostFileWithPicker(
      file: source,
      fileName: fileName,
      dialogTitle: dialogTitle,
    );
  } finally {
    await staging.delete(recursive: true);
  }
}
