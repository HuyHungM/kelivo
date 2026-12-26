import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:Kelivo/features/workspace/widgets/files/file_browser_ops.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory temp;
  late Directory source;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('workspace_zip_test_');
    source = await Directory(p.join(temp.path, 'source')).create();
  });

  tearDown(() => temp.delete(recursive: true));

  test('ZIP round trips nested, empty and incompressible files', () async {
    final random = Random(1117);
    final bytes = Uint8List.fromList(
      List.generate(2 * 1024 * 1024 + 37, (_) => random.nextInt(256)),
    );
    await File(p.join(source.path, 'large.bin')).writeAsBytes(bytes);
    final nested = await Directory(p.join(source.path, '子目录')).create();
    await File(p.join(nested.path, '内容.txt')).writeAsString('hello 世界');
    await File(p.join(nested.path, 'empty')).create();
    // A link outside the workspace must not be followed into the export.
    final outside = await File(
      p.join(temp.path, 'private'),
    ).writeAsString('no');
    if (!Platform.isWindows) {
      await Link(p.join(source.path, 'link')).create(outside.path);
    }

    final dest = File(p.join(temp.path, 'output.zip'));
    await FileBrowserOps.zipDirectory(
      rootPath: source.path,
      source: source,
      dest: dest,
    );
    final archive = ZipDecoder().decodeBytes(
      await dest.readAsBytes(),
      verify: true,
    );
    expect(
      archive.files.map((file) => file.name),
      unorderedEquals(['large.bin', '子目录/内容.txt', '子目录/empty']),
    );
    expect(archive.findFile('large.bin')!.content, bytes);
    expect(utf8.decode(archive.findFile('子目录/内容.txt')!.content), 'hello 世界');
    expect(archive.findFile('子目录/empty')!.content, isEmpty);
    expect(
      temp.listSync().whereType<Directory>().map((dir) => p.basename(dir.path)),
      ['source'],
    );
  });

  test('empty source produces a valid empty ZIP', () async {
    final dest = await FileBrowserOps.zipDirectory(
      rootPath: source.path,
      source: source,
      dest: File(p.join(temp.path, 'empty.zip')),
    );
    expect(ZipDecoder().decodeBytes(await dest.readAsBytes()).files, isEmpty);
  });

  test('rejects a destination inside the source before writing', () async {
    final file = await File(
      p.join(source.path, 'keep.txt'),
    ).writeAsString('keep');
    await expectLater(
      FileBrowserOps.zipDirectory(
        rootPath: source.path,
        source: source,
        dest: file,
      ),
      throwsStateError,
    );
    expect(await file.readAsString(), 'keep');
  });

  test(
    'hides and rejects directories that resolve outside the browser root',
    () async {
      final outside = await Directory(p.join(temp.path, 'outside')).create();
      await File(p.join(outside.path, 'private.txt')).writeAsString('secret');
      final link = Link(p.join(source.path, 'escape'));
      await link.create(outside.path);

      final entries = await FileBrowserOps.listDir(
        source,
        rootPath: source.path,
        showHidden: true,
        sort: FileBrowserSortField.name,
        ascending: true,
      );
      expect(entries.map((entry) => entry.name), isNot(contains('escape')));
      await expectLater(
        FileBrowserOps.listDir(
          Directory(link.path),
          rootPath: source.path,
          showHidden: true,
          sort: FileBrowserSortField.name,
          ascending: true,
        ),
        throwsStateError,
      );

      await expectLater(
        FileBrowserOps.createFile(
          rootPath: source.path,
          parent: Directory(link.path),
          name: 'created.txt',
        ),
        throwsStateError,
      );
      expect(File(p.join(outside.path, 'created.txt')).existsSync(), isFalse);
    },
  );

  test(
    'rejects a ZIP source root that is a symlink outside the browser root',
    () async {
      final outside = await Directory(p.join(temp.path, 'outside')).create();
      await File(p.join(outside.path, 'private.txt')).writeAsString('secret');
      final link = Link(p.join(source.path, 'outside'));
      await link.create(outside.path);
      final dest = File(p.join(temp.path, 'outside-source.zip'));

      await expectLater(
        FileBrowserOps.zipDirectory(
          rootPath: source.path,
          source: Directory(link.path),
          dest: dest,
        ),
        throwsStateError,
      );
      expect(dest.existsSync(), isFalse);
    },
  );

  test('opens only aliases to an authorized mount root', () async {
    final mount = await Directory(p.join(temp.path, 'mount')).create();
    final nested = await Directory(p.join(mount.path, 'nested')).create();
    await File(p.join(nested.path, 'note.txt')).writeAsString('mount');
    final nestedLink = Link(p.join(source.path, 'nested-link'));
    final fileLink = Link(p.join(source.path, 'file-link'));
    await Link(p.join(source.path, 'mount-link')).create(mount.path);
    await nestedLink.create(nested.path);
    await fileLink.create(p.join(nested.path, 'note.txt'));

    final entries = await FileBrowserOps.listDir(
      source,
      rootPath: source.path,
      mountRoots: [mount.path],
      showHidden: true,
      sort: FileBrowserSortField.name,
      ascending: true,
    );
    expect(entries.map((entry) => entry.name), ['mount-link']);
    expect(
      (await FileBrowserOps.listDir(
        source,
        rootPath: source.path,
        mountRoots: [mount.path],
        showHidden: true,
        sort: FileBrowserSortField.name,
        ascending: true,
        directoriesOnly: true,
      )).map((entry) => entry.name),
      isEmpty,
    );

    final children = await FileBrowserOps.listDir(
      Directory(p.join(source.path, 'mount-link', 'nested')),
      rootPath: source.path,
      mountRoots: [mount.path],
      showHidden: true,
      sort: FileBrowserSortField.name,
      ascending: true,
    );
    expect(children.map((entry) => entry.name), ['note.txt']);

    final zip = await FileBrowserOps.zipDirectory(
      rootPath: source.path,
      mountRoots: [mount.path],
      source: Directory(p.join(source.path, 'mount-link')),
      dest: File(p.join(temp.path, 'mount.zip')),
    );
    expect(
      ZipDecoder()
          .decodeBytes(await zip.readAsBytes())
          .files
          .map((f) => f.name),
      ['nested/note.txt'],
    );

    await expectLater(
      FileBrowserOps.listDir(
        Directory(nestedLink.path),
        rootPath: source.path,
        mountRoots: [mount.path],
        showHidden: true,
        sort: FileBrowserSortField.name,
        ascending: true,
      ),
      throwsStateError,
    );
  });

  test('failed export removes its partial ZIP and scratch directory', () async {
    final dest = File(p.join(temp.path, 'failed.zip'));
    await expectLater(
      FileBrowserOps.zipDirectory(
        rootPath: source.path,
        source: Directory(p.join(source.path, 'missing')),
        dest: dest,
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(await dest.exists(), isFalse);
    expect(temp.listSync().map((entity) => p.basename(entity.path)), [
      'source',
    ]);
  });
}
