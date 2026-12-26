import 'dart:convert';
import 'dart:io';

import 'package:Kelivo/shared/utils/save_file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

// Fail immediately if exporting regresses to reading the entire source.
class _UnbufferedFile implements File {
  _UnbufferedFile(this.file);

  final File file;

  @override
  String get path => file.path;

  @override
  Future<File> copy(String newPath) => file.copy(newPath);

  @override
  Future<Uint8List> readAsBytes() => throw StateError('Whole-file read');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('app.file_save');
  late Directory temp;
  late File source;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('save_file_picker_test_');
    source = await File(p.join(temp.path, '报告.txt')).writeAsString('hello 世界');
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await temp.delete(recursive: true);
  });

  test('Android sends the source path without a byte payload', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'saveFileFromPath');
          expect(call.arguments, {
            'sourcePath': source.path,
            'fileName': '报告.txt',
          });
          return true;
        });
    expect(
      await saveHostFileWithPicker(file: _UnbufferedFile(source)),
      '报告.txt',
    );
  });

  test('Android preserves trailing spaces in the source and name', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final picked = await Directory(p.join(temp.path, 'picked')).create();
    final selected = await File(
      p.join(picked.path, '报告.txt '),
    ).writeAsString('selected');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          expect(call.arguments, {
            'sourcePath': selected.path,
            'fileName': '报告.txt ',
          });
          expect(
            await File(call.arguments['sourcePath'] as String).readAsString(),
            'selected',
          );
          return true;
        });
    expect(
      await saveHostFileWithPicker(file: _UnbufferedFile(selected)),
      '报告.txt ',
    );
    expect(await source.readAsString(), 'hello 世界');
  });

  for (final outcome in ['saved', 'cancelled', 'failed']) {
    test(
      'Android custom name passes the requested name when $outcome',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              expect(call.arguments, {
                'sourcePath': source.path,
                'fileName': '重命名.txt',
              });
              if (outcome == 'failed') {
                throw PlatformException(code: 'save_failed');
              }
              return outcome == 'saved';
            });
        final save = saveHostFileWithPicker(
          file: _UnbufferedFile(source),
          fileName: '重命名.txt',
        );
        if (outcome == 'failed') {
          await expectLater(save, throwsA(isA<PlatformException>()));
        } else {
          expect(await save, outcome == 'saved' ? '重命名.txt' : null);
        }
        expect(await source.readAsString(), 'hello 世界');
      },
    );
  }

  test('Android exports bytes and removes the temporary source', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    late String sourcePath;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'saveFileFromPath');
          sourcePath = call.arguments['sourcePath'] as String;
          expect(call.arguments['fileName'], 'export.txt');
          expect(await File(sourcePath).readAsString(), 'exported 世界');
          return true;
        });

    expect(
      await saveBytesWithPicker(
        bytes: utf8.encode('exported 世界'),
        fileName: 'export.txt',
      ),
      'export.txt',
    );
    expect(await Directory(p.dirname(sourcePath)).exists(), isFalse);
  });
}
