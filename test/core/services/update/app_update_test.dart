import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:Kelivo/core/database/business_migration_engine.dart';
import 'package:Kelivo/core/database/business_startup_gate.dart';
import 'package:Kelivo/core/providers/update_provider.dart';
import 'package:Kelivo/core/services/update/update_manifest.dart';
import 'package:Kelivo/core/services/update/update_downloader.dart';
import 'package:Kelivo/core/services/update/update_installer.dart';
import 'package:Kelivo/core/services/update/update_source.dart';

import '../../../support/business_test_harness.dart';

final manifestJson = {
  'version': '1.3.7',
  'build': 89,
  'date': '2026-11-22',
  'notes': {
    'en': [
      {
        'title': 'New',
        'items': ['Groups'],
      },
    ],
    'zh': [
      {
        'items': ['分组'],
      },
    ],
  },
};
final release = UpdateManifest.fromJson(manifestJson);
final urls = release.packageUrls(
  const UpdatePlatform(UpdateTarget.android, arch: 'arm64-v8a'),
);

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final FutureOr<ResponseBody> Function(RequestOptions) respond;
  final requests = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    requests.add(options);
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

UpdateHttp _network(_Adapter adapter) =>
    UpdateHttp(Dio()..httpClientAdapter = adapter);
ResponseBody body(
  String text, [
  int code = 200,
  Map<String, List<String>> headers = const {},
]) => ResponseBody.fromString(text, code, headers: headers);

class _Installer extends UpdateInstaller {
  bool auto = true;
  void Function()? preparing;
  File? opened;
  Uri? link;
  bool canOpenPackage = true;
  bool canOpenLink = true;
  ProcessException? launchError;

  @override
  Future<bool> canInstall(UpdatePlatform platform) async => auto;

  @override
  Future<bool> openPackage(File package) async {
    opened = package;
    preparing?.call();
    if (launchError case final error?) throw error;
    return canOpenPackage;
  }

  @override
  Future<bool> openLink(Uri url) async {
    link = url;
    return canOpenLink;
  }
}

class _LockedPartial extends UpdateDownloader {
  _LockedPartial(super.http, {required super.cacheRoot});
  @override
  Future<void> discardPartial(File file) async =>
      throw const FileSystemException('File is in use');
}

class _LockedPackage extends UpdateDownloader {
  _LockedPackage(super.http, {required super.cacheRoot});
  bool locked = true;
  @override
  Future<void> removePackage(File file, {bool mustRemove = false}) async {
    if (locked && mustRemove) {
      throw const FileSystemException('Update package is locked');
    }
    await super.removePackage(file, mustRemove: mustRemove);
  }
}

UpdateProvider _androidUpdate(
  UpdateHttp http,
  Directory directory, {
  UpdateInstaller? installer,
  UpdateDownloader? downloader,
}) => UpdateProvider(
  source: UpdateSource(http),
  downloader:
      downloader ?? UpdateDownloader(http, cacheRoot: () async => directory),
  installer: installer ?? _Installer(),
  detectPlatform: () async =>
      const UpdatePlatform(UpdateTarget.android, arch: 'arm64-v8a'),
);

void version(String value) => PackageInfo.setMockInitialValues(
  appName: 'Kelivo',
  packageName: 'kelivo',
  version: value,
  buildNumber: '88',
  buildSignature: '',
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'public manifest round trip, optional section titles and numeric versions',
    () {
      final copy = UpdateManifest.fromJson(release.toJson());
      expect(copy.notes['zh']!.single.title, isNull);
      expect(copy.notes['en']!.single.items, ['Groups']);
      expect(
        UpdateManifest.compareVersions('1.10.0', '1.9.99'),
        greaterThan(0),
      );
      expect(UpdateManifest.compareVersions('1.3', '1.3.0'), 0);
      for (final bad in ['1.3.8/elsewhere', 'beta', '1.3.7+99', '-1.2.3']) {
        expect(
          () => UpdateManifest.fromJson({...manifestJson, 'version': bad}),
          throwsFormatException,
        );
      }
      expect(
        () => UpdateManifest.fromJson({'latest': manifestJson}),
        throwsFormatException,
      );
      expect(
        () => UpdateManifest.fromJson({...manifestJson, 'build': 0}),
        throwsFormatException,
      );
    },
  );
  test('selects Android APKs and the external release page', () {
    for (final abi in ['arm64-v8a', 'armeabi-v7a', 'x86_64']) {
      expect(
        release.filename(UpdatePlatform(UpdateTarget.android, arch: abi)),
        'Kelivo_android_1.3.7+89_$abi.apk',
      );
    }
    expect(
      release.filename(const UpdatePlatform(UpdateTarget.releasePage)),
      isNull,
    );
    expect(urls.map((u) => u.scheme), ['https', 'https']);
    expect(urls.last.host, 'github.com');
    expect(
      urls.first.pathSegments.last,
      'Kelivo_android_1.3.7+89_arm64-v8a.apk',
    );
  });

  test('newer and equal manifest versions need no store lookup', () async {
    final adapter = _Adapter((_) => body(jsonEncode(manifestJson)));
    final source = UpdateSource(_network(adapter));
    final newer = await source.check('1.3.5');
    expect(newer.available!.version, '1.3.7');
    final same = await source.check('1.3.7');
    expect(same.available, isNull);
    expect(same.current!.version, '1.3.7');
    expect(adapter.requests.map((r) => r.uri.host), [
      'kelivo.psycheas.top',
      'kelivo.psycheas.top',
    ]);
  });

  test(
    'HEAD follows secure redirects, falls back for missing mirrored assets, rejects missing size',
    () async {
      final adapter = _Adapter(
        (o) => switch (o.uri.host) {
          'kelivo.psycheas.top' => body('', 404),
          'github.com' => body('', 302, {
            'location': ['https://cdn.example/file'],
          }),
          _ => body('', 200, {
            'content-length': ['12'],
          }),
        },
      );
      expect(await UpdateSource(_network(adapter)).packageSize(urls), 12);
      expect(adapter.requests.map((o) => o.method), ['HEAD', 'HEAD', 'HEAD']);
      expect(
        UpdateSource(_network(_Adapter((_) => body('')))).packageSize(urls),
        throwsA(isA<HttpException>()),
      );
      expect(
        UpdateSource(
          _network(
            _Adapter(
              (_) => body('', 302, {
                'location': ['http://cdn.example/file'],
              }),
            ),
          ),
        ).packageSize(urls),
        throwsFormatException,
      );
    },
  );

  late Directory temp;
  late File file, part;
  setUp(() async {
    temp = await Directory.systemTemp.createTemp('kelivo-update-test-');
    file = File('${temp.path}/update.apk');
    part = File('${file.path}.part');
  });
  tearDown(() async => temp.delete(recursive: true));

  for (final closeAt in ['live', 'permission', 'file']) {
    test('Android update avoids a stale installer during $closeAt', () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.6');
      final http = _network(
        _Adapter(
          (options) => options.uri.path == '/release.json'
              ? body(jsonEncode(manifestJson))
              : options.method == 'HEAD'
              ? body('', 200, {
                  'content-length': ['6'],
                })
              : body('abcdef'),
        ),
      );
      final installer = _Installer();
      final update = UpdateProvider(
        source: UpdateSource(http),
        downloader: UpdateDownloader(http, cacheRoot: () async => temp),
        installer: installer,
        detectPlatform: () async =>
            const UpdatePlatform(UpdateTarget.android, arch: 'arm64-v8a'),
      );
      await update.checkForUpdates();
      expect(update.phase, UpdatePhase.available);
      await update.download();
      expect(update.phase, UpdatePhase.ready);
      final gate = Completer<void>();
      final installing = update.confirmInstall(() async {
        await gate.future;
        final launch = update.install();
        if (closeAt == 'file') update.dispose();
        await launch;
      });
      if (closeAt == 'permission') update.dispose();
      gate.complete();
      await installing;
      if (closeAt == 'live') {
        update.dispose();
        expect(installer.opened, isNotNull);
        expect(await installer.opened!.readAsString(), 'abcdef');
      } else {
        expect(installer.opened, isNull);
      }
    });
  }

  for (final scenario in ['redirect', 'skip', 'badlength', 'oversize']) {
    test(
      'Android update releases stalled $scenario without cancelling fallback',
      () async {
        final input = StreamController<Uint8List>();
        final parent = CancelToken();
        var count = 0;
        final adapter = _Adapter((options) {
          if (++count > 1) return body('abcdef');
          if (scenario == 'oversize') input.add(Uint8List(7));
          return switch (scenario) {
            'redirect' => ResponseBody(
              input.stream,
              302,
              headers: {
                'location': ['https://fixture.example/apk'],
              },
            ),
            'skip' => ResponseBody(input.stream, 404),
            'badlength' => ResponseBody(
              input.stream,
              200,
              headers: {
                'content-length': ['8'],
              },
            ),
            _ => ResponseBody(input.stream, 200),
          };
        });
        try {
          final pending = UpdateDownloader(_network(adapter)).download(
            urls: release.packageUrls(
              const UpdatePlatform(UpdateTarget.android, arch: 'arm64-v8a'),
            ),
            file: file,
            total: 6,
            cancel: parent,
            onProgress: (_) {},
          );
          if (scenario == 'redirect' || scenario == 'skip') {
            expect(await (await pending).readAsString(), 'abcdef');
            expect(count, 2);
          } else {
            await expectLater(pending, throwsFormatException);
            expect(await file.exists(), isFalse);
          }
          expect(parent.isCancelled, isFalse);
          await pumpEventQueue();
          expect(input.hasListener, isFalse);
        } finally {
          unawaited(input.close());
        }
      },
    );
  }

  test('Android update cancels body when opening partial fails', () async {
    final input = StreamController<Uint8List>();
    final adapter = _Adapter((_) => ResponseBody(input.stream, 200));
    final target = File('${temp.path}/absent/fixture.apk');
    try {
      await expectLater(
        UpdateDownloader(_network(adapter)).download(
          urls: release.packageUrls(
            const UpdatePlatform(UpdateTarget.android, arch: 'arm64-v8a'),
          ),
          file: target,
          total: 6,
          cancel: CancelToken(),
          onProgress: (_) {},
        ),
        throwsA(isA<FileSystemException>()),
      );
      await pumpEventQueue();
      expect(input.hasListener, isFalse);
    } finally {
      unawaited(input.close());
    }
  });

  Future<File> fetch(
    _Adapter adapter, {
    CancelToken? cancel,
    void Function(int)? progress,
  }) => UpdateDownloader(_network(adapter)).download(
    urls: urls,
    file: file,
    total: 6,
    cancel: cancel ?? CancelToken(),
    onProgress: progress ?? (_) {},
  );
  test(
    'interruption retains bytes and valid range resumes without duplication',
    () async {
      await expectLater(
        fetch(_Adapter((_) => body('abc'))),
        throwsFormatException,
      );
      expect(await file.exists(), false);
      expect(await part.readAsString(), 'abc');
      final resume = _Adapter((o) {
        expect(o.headers['range'], 'bytes=3-');
        return body('def', 206, {
          'content-range': ['bytes 3-5/6'],
          'content-length': ['3'],
        });
      });
      expect(await (await fetch(resume)).readAsString(), 'abcdef');
      expect(await part.exists(), false);
    },
  );
  test(
    'a 200 ignoring Range truncates the partial; a 416 retries without Range',
    () async {
      for (final rejected in [false, true]) {
        await part.writeAsString('old');
        final a = _Adapter(
          (o) => rejected && o.headers.containsKey('range')
              ? body('', 416)
              : body('abcdef'),
        );
        await fetch(a);
        expect(await file.readAsString(), 'abcdef');
        expect(a.requests.length, rejected ? 2 : 1);
        await file.delete();
      }
    },
  );
  test(
    'wrong ranges, lengths and oversized bodies never promote the partial',
    () async {
      for (final response in [
        body('def', 206, {
          'content-range': ['bytes 1-3/6'],
        }),
        body('def', 206, {
          'content-range': ['bytes 3-5/8'],
        }),
        body('abcdef', 200, {
          'content-length': ['2'],
        }),
        body('abcdefg'),
      ]) {
        await part.writeAsString('abc');
        await expectLater(fetch(_Adapter((_) => response)), throwsA(anything));
        expect(await file.exists(), false);
      }
    },
  );
  test('mirror HTML fallback applies to GET and preserves Range', () async {
    await part.writeAsString('abc');
    final a = _Adapter(
      (o) => o.uri.host == urls.first.host
          ? body('unavailable', 200, {
              'content-type': ['text/html'],
            })
          : body('def', 206, {
              'content-range': ['bytes 3-5/6'],
            }),
    );
    expect(await (await fetch(a)).readAsString(), 'abcdef');
    expect(a.requests.last.headers['range'], 'bytes=3-');
  });
  test(
    'provider checks, restores offline, installs an APK, and consumes the update once',
    () async {
      final business = await createBusinessTestHarness();
      version('1.3.6');
      final a = _Adapter(
        (o) => o.uri.path == '/release.json'
            ? body(jsonEncode(manifestJson))
            : o.method == 'HEAD'
            ? body('', 200, {
                'content-length': ['6'],
              })
            : body('abcdef'),
      );
      final http = _network(a);
      final installer = _Installer();
      UpdateProvider provider() => UpdateProvider(
        source: UpdateSource(http),
        downloader: UpdateDownloader(http, cacheRoot: () async => temp),
        installer: installer,
        detectPlatform: () async =>
            const UpdatePlatform(UpdateTarget.android, arch: 'arm64-v8a'),
      );
      Future<UpdateProvider> launch() async {
        await BusinessStartupGate.migrateAndLoad(
          repository: business.repository,
          legacyPreferences:
              await SharedPreferencesLegacyBusinessPreferences.open(),
        );
        final update = provider();
        await update.initialize();
        return update;
      }

      final first = await launch();
      await first.checkForUpdates();
      expect(first.phase, UpdatePhase.available);
      expect(a.requests.map((o) => o.method), ['GET', 'HEAD']);
      await first.skip();
      await first.checkForUpdates();
      expect(first.visible, false);
      await first.checkForUpdates(manual: true);
      expect(first.visible, true);
      await first.download();
      expect(first.phase, UpdatePhase.ready);
      first.dispose();
      final count = a.requests.length;
      final second = await launch();
      expect(second.phase, UpdatePhase.ready);
      expect(a.requests.length, count);
      await second.install();
      expect(installer.opened, isNotNull);
      expect(await installer.opened!.readAsString(), 'abcdef');
      expect(second.openFailed, isFalse);
      second.dispose();
      version('1.3.7');
      final updated = await launch();
      expect(updated.installed!.version, '1.3.7');
      expect(updated.previousVersion, '1.3.6');
      expect(
        await (await updated.downloader.package(
          release.filename(updated.platform)!,
        )).exists(),
        false,
      );
      updated.dispose();
      final again = await launch();
      expect(again.installed!.toJson(), release.toJson());
      expect(again.previousVersion, isNull);
      expect(again.visible, isFalse);
      expect(a.requests.length, count);
      again.dispose();
    },
  );
  test(
    'a matching check caches notes for a fresh install without announcing an upgrade',
    () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.7');
      final adapter = _Adapter((_) => body(jsonEncode(manifestJson)));
      final http = _network(adapter);
      final installer = _Installer()..canOpenLink = false;
      final first = _androidUpdate(http, temp, installer: installer);
      await first.initialize();
      expect(await first.openInstalledRelease(), isFalse);
      expect(first.openFailed, isFalse);
      expect(
        installer.link.toString(),
        'https://github.com/Chevey339/kelivo/releases/tag/v1.3.7',
      );
      expect(adapter.requests, isEmpty);
      await first.checkForUpdates(manual: true);
      expect(first.check, UpdateCheck.current);
      expect(first.openFailed, isFalse);
      expect(first.release, isNull);
      expect(first.installed!.toJson(), release.toJson());
      expect(first.previousVersion, isNull);
      first.dispose();

      final offline = _androidUpdate(http, temp);
      await offline.initialize();
      expect(offline.installed!.toJson(), release.toJson());
      expect(offline.previousVersion, isNull);
      expect(adapter.requests.single.uri.path, '/release.json');
      offline.dispose();

      version('1.3.8');
      final newer = _androidUpdate(http, temp);
      await newer.initialize();
      expect(newer.installed, isNull);
      await newer.checkForUpdates();
      expect(newer.installed, isNull);
      expect(newer.previousVersion, isNull);
      expect(newer.visible, isFalse);
      newer.dispose();
    },
  );
  test('corrupt cached notes do not hide a new release', () async {
    SharedPreferences.setMockInitialValues({'kelivo_update_installed': '{'});
    version('1.3.6');
    final http = _network(_Adapter((_) => body(jsonEncode(manifestJson))));
    final update = UpdateProvider(
      source: UpdateSource(http),
      detectPlatform: () async =>
          const UpdatePlatform(UpdateTarget.releasePage),
    );
    addTearDown(update.dispose);
    await update.checkForUpdates();
    expect(update.installed, isNull);
    expect(update.previousVersion, isNull);
    expect(update.check, UpdateCheck.found);
    expect(update.release!.version, '1.3.7');
  });
  test(
    'cancelled transfer returns to available and an unavailable installer stays failed',
    () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.6');
      final started = Completer<void>(), finish = Completer<void>();
      var first = true;
      final a = _Adapter((o) async {
        if (o.uri.path == '/release.json') {
          return body(jsonEncode(manifestJson));
        }
        if (o.method == 'HEAD') {
          return body('', 200, {
            'content-length': ['6'],
          });
        }
        if (first) {
          first = false;
          started.complete();
          await finish.future;
        }
        return body('abcdef');
      });
      final http = _network(a);
      final u = UpdateProvider(
        source: UpdateSource(http),
        downloader: UpdateDownloader(http, cacheRoot: () async => temp),
        installer: _Installer()..auto = false,
        detectPlatform: () async =>
            const UpdatePlatform(UpdateTarget.android, arch: 'arm64-v8a'),
      );
      await u.checkForUpdates();
      final downloading = u.download();
      await started.future;
      expect(u.phase, UpdatePhase.downloading);
      u.cancelDownload();
      finish.complete();
      await downloading;
      expect(u.phase, UpdatePhase.available);
      expect(u.received, 0);
      await u.download();
      expect(u.phase, UpdatePhase.failed);
    },
  );
  test(
    'Android APK opens after mirror fallback and retains opener errors',
    () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.6');
      var mirrored = false;
      final adapter = _Adapter((o) {
        if (o.uri.path == '/release.json') {
          return body(jsonEncode(manifestJson));
        }
        expect(
          o.uri.pathSegments.last,
          'Kelivo_android_1.3.7+89_arm64-v8a.apk',
        );
        if (!mirrored) return body('', 404);
        if (o.method == 'HEAD') {
          return body('', 200, {
            'content-length': ['6'],
          });
        }
        return o.uri.host == 'kelivo.psycheas.top'
            ? body('', 404)
            : body('abcdef');
      });
      final http = _network(adapter);
      final installer = _Installer();
      final u = UpdateProvider(
        source: UpdateSource(http),
        downloader: UpdateDownloader(http, cacheRoot: () async => temp),
        installer: installer,
        detectPlatform: () async =>
            const UpdatePlatform(UpdateTarget.android, arch: 'arm64-v8a'),
      );
      addTearDown(u.dispose);
      await u.checkForUpdates();
      expect(u.external, true);
      await u.openRelease();
      expect(
        installer.link.toString(),
        'https://kelivo.psycheas.top/downloads',
      );
      mirrored = true;
      await u.checkForUpdates(manual: true);
      expect(u.external, false);
      await u.download();
      expect(u.phase, UpdatePhase.ready);
      await u.install();
      expect(await installer.opened!.readAsString(), 'abcdef');
      expect(u.openFailed, false);
      installer.canOpenPackage = false;
      await u.install();
      expect(u.openFailed, true);
      installer.canOpenPackage = true;
      installer.launchError = const ProcessException('open', []);
      await u.install();
      expect(u.openFailed, true);
      expect(await installer.opened!.readAsString(), 'abcdef');
    },
  );

  test(
    'missing optional assets open the release page and become downloadable after the mirror catches up',
    () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.6');
      var available = false;
      final http = _network(
        _Adapter(
          (o) => o.uri.path == '/release.json'
              ? body(jsonEncode(manifestJson))
              : available
              ? body('', 200, {
                  'content-length': ['6'],
                })
              : body('', 404),
        ),
      );
      final u = UpdateProvider(
        source: UpdateSource(http),
        downloader: UpdateDownloader(http, cacheRoot: () async => temp),
        detectPlatform: () async =>
            const UpdatePlatform(UpdateTarget.android, arch: 'arm64-v8a'),
      );
      await u.checkForUpdates();
      expect(u.phase, UpdatePhase.available);
      expect(u.external, true);
      available = true;
      await u.checkForUpdates(manual: true);
      expect(u.external, false);
      expect(u.total, 6);
    },
  );
  test(
    'rechecking a republished asset discards partial or complete bytes when its size changes',
    () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.6');
      var size = 6;
      var content = 'old';
      final ranges = <String?>[];
      final http = _network(
        _Adapter((o) {
          if (o.uri.path == '/release.json') {
            return body(jsonEncode(manifestJson));
          }
          if (o.method == 'HEAD') {
            return body('', 200, {
              'content-length': ['$size'],
            });
          }
          ranges.add(o.headers['range'] as String?);
          return body(content);
        }),
      );
      final u = _androidUpdate(http, temp);
      await u.checkForUpdates();
      await u.download();
      expect(u.phase, UpdatePhase.failed);
      final file = await u.downloader.package(release.filename(u.platform)!);
      expect(await File('${file.path}.part').length(), 3);
      size = 7;
      content = 'newdata';
      await u.checkForUpdates();
      expect(u.phase, UpdatePhase.available);
      expect(await File('${file.path}.part').exists(), false);
      await u.download();
      expect(await file.readAsString(), content);
      expect(ranges, [null, null]);
      size = 8;
      await u.checkForUpdates(manual: true);
      expect(u.phase, UpdatePhase.available);
      expect(await file.exists(), false);
    },
  );
  test(
    'a restored partial can resume during startup revalidation and the next check honors withdrawal',
    () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.6');
      final entered = Completer<void>(), finish = Completer<void>();
      var calls = 0, bytes = 0;
      final http = _network(
        _Adapter((o) async {
          if (o.uri.path == '/release.json') {
            calls++;
            if (calls == 2) {
              entered.complete();
              await finish.future;
            }
            return body(
              jsonEncode(
                calls == 1
                    ? manifestJson
                    : {...manifestJson, 'version': '1.3.6'},
              ),
            );
          }
          if (o.method == 'HEAD') {
            return body('', 200, {
              'content-length': ['6'],
            });
          }
          bytes++;
          return bytes == 1
              ? body('abc')
              : body('def', 206, {
                  'content-range': ['bytes 3-5/6'],
                });
        }),
      );
      final first = _androidUpdate(http, temp);
      await first.checkForUpdates();
      await first.download();
      first.dispose();
      final next = _androidUpdate(http, temp);
      await next.initialize();
      expect(next.phase, UpdatePhase.failed);
      final check = next.checkForUpdates();
      await entered.future;
      await next.download();
      final file = await next.downloader.package(
        release.filename(next.platform)!,
      );
      expect(await file.readAsString(), 'abcdef');
      finish.complete();
      await check;
      expect(next.phase, UpdatePhase.ready);
      expect(await file.exists(), true);
      await next.checkForUpdates();
      expect(next.visible, false);
      expect(await file.exists(), false);
    },
  );
  test(
    'an offline recheck keeps the ready package available for installation',
    () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.6');
      var offline = false;
      final http = _network(
        _Adapter((o) {
          if (offline) throw const SocketException('Offline');
          if (o.uri.path == '/release.json') {
            return body(jsonEncode(manifestJson));
          }
          if (o.method == 'HEAD') {
            return body('', 200, {
              'content-length': ['6'],
            });
          }
          return body('abcdef');
        }),
      );
      final u = _androidUpdate(http, temp);
      await u.checkForUpdates();
      await u.download();
      u.dispose();
      final returning = _androidUpdate(http, temp);
      await returning.initialize();
      offline = true;
      await returning.checkForUpdates();
      expect(returning.check, UpdateCheck.failed);
      expect(returning.phase, UpdatePhase.ready);
      expect(
        await (await returning.downloader.package(
          release.filename(returning.platform)!,
        )).length(),
        6,
      );
    },
  );
  test(
    'an APK opener failure retains the package for a successful retry',
    () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.6');
      var gets = 0;
      final http = _network(
        _Adapter((o) {
          if (o.uri.path == '/release.json') {
            return body(jsonEncode(manifestJson));
          }
          if (o.method == 'HEAD') {
            return body('', 200, {
              'content-length': ['6'],
            });
          }
          gets++;
          return body('usable');
        }),
      );
      final installer = _Installer()
        ..preparing = () {
          throw const ProcessException('open', [], 'busy', 1);
        };
      final u = _androidUpdate(http, temp, installer: installer);
      await u.checkForUpdates();
      await u.download();
      await u.install();
      final file = await u.downloader.package(release.filename(u.platform)!);
      expect(u.openFailed, true);
      expect(u.phase, UpdatePhase.ready);
      expect(await file.readAsString(), 'usable');
      await u.install();
      expect(gets, 1);
      installer.preparing = null;
      await u.install();
      expect(u.openFailed, false);
      expect(await installer.opened!.readAsString(), 'usable');
    },
  );

  test(
    'a locked partial cannot strand a cancelled transfer in the downloading state',
    () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.6');
      final entered = Completer<void>(), wait = Completer<void>();
      final http = _network(
        _Adapter((o) async {
          if (o.uri.path == '/release.json') {
            return body(jsonEncode(manifestJson));
          }
          if (o.method == 'HEAD') {
            return body('', 200, {
              'content-length': ['6'],
            });
          }
          if (!entered.isCompleted) {
            entered.complete();
            await wait.future;
          }
          return body('abcdef');
        }),
      );
      final u = _androidUpdate(
        http,
        temp,
        downloader: _LockedPartial(http, cacheRoot: () async => temp),
      );
      await u.checkForUpdates();
      final download = u.download();
      await entered.future;
      u.cancelDownload();
      wait.complete();
      await download;
      expect(u.phase, UpdatePhase.failed);
      await u.download();
      expect(u.phase, UpdatePhase.ready);
    },
  );
  test(
    'a locked superseded file loses installation eligibility before cleanup and stays revoked on restart',
    () async {
      SharedPreferences.setMockInitialValues({});
      version('1.3.6');
      var size = 6;
      final http = _network(
        _Adapter((o) {
          if (o.uri.path == '/release.json') {
            return body(jsonEncode(manifestJson));
          }
          if (o.method == 'HEAD') {
            return body('', 200, {
              'content-length': ['$size'],
            });
          }
          return body(size == 6 ? 'oldpkg' : 'updated');
        }),
      );
      final downloader = _LockedPackage(http, cacheRoot: () async => temp);
      final installer = _Installer();
      final first = _androidUpdate(
        http,
        temp,
        downloader: downloader,
        installer: installer,
      );
      await first.checkForUpdates();
      await first.download();
      expect(first.phase, UpdatePhase.ready);
      size = 7;
      await first.checkForUpdates(manual: true);
      expect(first.phase, UpdatePhase.failed);
      expect(first.invalidPackage, true);
      expect(first.total, 7);
      await first.install();
      expect(installer.opened, isNull);
      first.dispose();
      final next = _androidUpdate(
        http,
        temp,
        downloader: downloader,
        installer: installer,
      );
      await next.initialize();
      expect(next.phase, UpdatePhase.failed);
      expect(next.total, 7);
      await next.install();
      expect(installer.opened, isNull);
      downloader.locked = false;
      await next.download();
      expect(next.phase, UpdatePhase.ready);
      expect(next.invalidPackage, false);
      final package = await downloader.package(
        release.filename(next.platform)!,
      );
      expect(await package.readAsString(), 'updated');
    },
  );
}
