import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:Kelivo/core/models/environment_state.dart';
import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/sandbox/guest_scripts.dart';
import 'package:Kelivo/core/services/sandbox/mirror_service.dart';
import 'package:Kelivo/core/services/sandbox/mirror_speed_test.dart';

import '../../../support/business_test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('applyAptMirror golden', () {
    expect(
      GuestScripts.applyAptMirror(
        'https://mirrors.tuna.tsinghua.edu.cn/ubuntu-ports',
        'arm64',
      ),
      'set -e\n'
      'if [ -f /etc/apt/sources.list ]; then\n'
      '  mv /etc/apt/sources.list /etc/apt/sources.list.kelivo-bak\n'
      'fi\n'
      'set -e\n'
      'mkdir -p "\$(dirname /etc/apt/sources.list.d/ubuntu.sources)"\n'
      "cat > /etc/apt/sources.list.d/ubuntu.sources <<'EOF'\n"
      'Types: deb\n'
      'URIs: https://mirrors.tuna.tsinghua.edu.cn/ubuntu-ports\n'
      'Suites: noble noble-updates noble-security\n'
      'Components: main universe\n'
      'Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg\n'
      'EOF\n',
    );
  });

  test('applyApkMirror / applyPipMirror / applyNpmMirror goldens', () {
    expect(
      GuestScripts.applyApkMirror(
        'https://mirrors.tuna.tsinghua.edu.cn/alpine',
        'latest-stable',
      ),
      'set -e\n'
      'mkdir -p "\$(dirname /etc/apk/repositories)"\n'
      "cat > /etc/apk/repositories <<'EOF'\n"
      'https://mirrors.tuna.tsinghua.edu.cn/alpine/latest-stable/main\n'
      'https://mirrors.tuna.tsinghua.edu.cn/alpine/latest-stable/community\n'
      'EOF\n',
    );
    expect(
      GuestScripts.applyPipMirror('https://pypi.tuna.tsinghua.edu.cn/simple'),
      'set -e\n'
      'mkdir -p "\$(dirname /etc/pip.conf)"\n'
      "cat > /etc/pip.conf <<'EOF'\n"
      '[global]\n'
      'index-url = https://pypi.tuna.tsinghua.edu.cn/simple\n'
      'trusted-host = pypi.tuna.tsinghua.edu.cn\n'
      'EOF\n',
    );
    expect(
      GuestScripts.applyNpmMirror('https://registry.npmmirror.com'),
      'set -e\n'
      'mkdir -p "\$(dirname /root/.npmrc)"\n'
      "cat > /root/.npmrc <<'EOF'\n"
      'registry=https://registry.npmmirror.com\n'
      'EOF\n',
    );
  });

  test('rejects command substitution and quotes', () {
    expect(
      () => GuestScripts.applyPipMirror(r'https://evil.example/$(whoami)'),
      throwsArgumentError,
    );
    expect(
      () => GuestScripts.applyNpmMirror("https://evil.example/foo';rm"),
      throwsArgumentError,
    );
    expect(
      () =>
          GuestScripts.applyAptMirror('https://evil.example/"quoted"', 'arm64'),
      throwsArgumentError,
    );
    expect(
      () => GuestScripts.applyApkMirror('ftp://example.com/alpine', 'v3.21'),
      throwsArgumentError,
    );
  });

  for (final distro in ['ubuntu', 'debian']) {
    test(
      '$distro mirror replaces the legacy list and preserves other sources',
      () async {
        final dir = await Directory.systemTemp.createTemp(
          'kelivo_apt_sources_',
        );
        addTearDown(() => dir.delete(recursive: true));
        final apt = await Directory(
          '${dir.path}/etc/apt/sources.list.d',
        ).create(recursive: true);
        final legacy = File('${dir.path}/etc/apt/sources.list');
        await legacy.writeAsString('old system source');
        final thirdParty = File('${apt.path}/custom.list');
        await thirdParty.writeAsString('keep third party source');
        final script = GuestScripts.applyAptMirror(
          'https://mirror.test/${distro == 'debian' ? 'debian' : 'ubuntu-ports'}',
          'arm64',
          distro: distro,
          codename: distro == 'debian' ? 'trixie' : 'jammy',
        ).replaceAll('/etc/', './etc/');
        await _runSh(script, dir);
        await _runSh(script, dir);
        expect(await legacy.exists(), isFalse);
        expect(
          await File('${legacy.path}.kelivo-bak').readAsString(),
          'old system source',
        );
        expect(await thirdParty.readAsString(), 'keep third party source');
        final contents = await File(
          '${apt.path}/$distro.sources',
        ).readAsString();
        expect(
          contents,
          contains(distro == 'debian' ? 'trixie-security' : 'jammy-security'),
        );
        if (distro == 'debian') {
          expect(contents, contains('https://mirror.test/debian-security/'));
        }
        expect(contents, isNot(contains('noble')));
      },
    );
  }

  for (final category in [MirrorCategory.apt, MirrorCategory.pip]) {
    test(
      '${category.name} applies and restores the official guest file',
      () async {
        final dir = await Directory.systemTemp.createTemp('kelivo_mirrors_');
        addTearDown(() => dir.delete(recursive: true));
        final env = EnvironmentProvider(
          preferences: createBusinessTestPreferences(),
        );
        addTearDown(env.dispose);
        await env.loaded;
        final mirrors = MirrorService(
          env: env,
          speedTest: MirrorSpeedTest(),
          runInGuest: (script) async {
            await _runSh(script.replaceAll('/etc/', './etc/'), dir);
            return 0;
          },
        );
        final apt = category == MirrorCategory.apt;
        final file = File(
          '${dir.path}/etc/${apt ? 'apt/sources.list.d/ubuntu.sources' : 'pip.conf'}',
        );
        final mirror = MirrorService.findEntry(
          category,
          id: '${category.name}.tuna',
        )!;
        await mirrors.restoreOfficial(category);
        final original = await file.readAsString();
        final official = MirrorService.officialEntry(category).baseUri;
        expect(original, contains(official.toString()));
        await mirrors.apply(category, mirror.baseUri);
        final applied = await file.readAsString();
        expect(applied, contains(mirror.baseUri.toString()));
        expect(applied, isNot(contains(official.toString())));
        expect(await File('${file.path}.bak').exists(), isFalse);
        expect(await File('${file.path}.kelivo-created').exists(), isFalse);
        expect(env.mirrors[category]?.mirrorId, mirror.id);
        await mirrors.restoreOfficial(category);
        expect(await file.readAsString(), original);
        expect(env.mirrors[category]?.useMirror, isFalse);
      },
    );
  }

  test(
    'source replacement writes official content even with an old backup',
    () async {
      final dir = await Directory.systemTemp.createTemp('kelivo_source_');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/repositories';
      await File(path).writeAsString('https://old-mirror.test/\n');
      await File('$path.bak').writeAsString('https://another-mirror.test/\n');
      await _runSh(
        GuestScripts.writeFile(
          path: './repositories',
          body: 'https://official.test/\n',
        ),
        dir,
      );
      expect(await File(path).readAsString(), 'https://official.test/\n');
      await _runSh(
        GuestScripts.writeFile(
          path: './repositories',
          body: 'https://new-mirror.test/\n',
        ),
        dir,
      );
      expect(await File(path).readAsString(), 'https://new-mirror.test/\n');
    },
  );
}

Future<void> _runSh(String script, Directory dir) async {
  const gitSh = r'C:\Program Files\Git\bin\sh.exe';
  final result = await Process.run(
    Platform.isWindows && File(gitSh).existsSync() ? gitSh : 'sh',
    ['-c', script],
    workingDirectory: dir.path,
  );
  expect(
    result.exitCode,
    0,
    reason: 'stderr: ${result.stderr}\nstdout: ${result.stdout}',
  );
}
