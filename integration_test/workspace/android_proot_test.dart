import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mcp_client/mcp_client.dart' as mcp;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:Kelivo/core/database/app_database.dart';
import 'package:Kelivo/core/database/business_preferences.dart';
import 'package:Kelivo/core/database/business_repository.dart';
import 'package:Kelivo/core/models/environment_state.dart';
import 'package:Kelivo/core/models/workspace.dart';
import 'package:Kelivo/core/models/workspace_binding.dart';
import 'package:Kelivo/core/providers/environment_provider.dart';
import 'package:Kelivo/core/services/conversation_tool_permissions.dart';
import 'package:Kelivo/core/services/mcp/workspace_stdio_command.dart';
import 'package:Kelivo/core/services/mcp/workspace_stdio_transport.dart';
import 'package:Kelivo/core/services/sandbox/android_proot_runtime.dart';
import 'package:Kelivo/core/services/sandbox/channel_pty_session.dart';
import 'package:Kelivo/core/services/sandbox/environment_installer.dart';
import 'package:Kelivo/core/services/sandbox/mirror_service.dart';
import 'package:Kelivo/core/services/sandbox/mirror_speed_test.dart';
import 'package:Kelivo/core/services/sandbox/mobile_workspace_bootstrap.dart';
import 'package:Kelivo/core/services/sandbox/workspace_channel.dart';
import 'package:Kelivo/core/services/workspace/workspace_paths.dart';
import 'package:Kelivo/core/services/workspace/workspace_runtime.dart';
import 'package:Kelivo/core/services/workspace/workspace_tools_service.dart';
import 'package:Kelivo/features/workspace/terminal/terminal_session_manager.dart';
import 'package:Kelivo/utils/app_directories.dart';
import 'package:Kelivo/utils/mcp_structured_image.dart';

import '../../test/support/workspace_test_access.dart';

const _suiteTimeout = Timeout(Duration(minutes: 20));
const _cleanupTimeout = Duration(seconds: 10);
const _replacementChar = '\uFFFD';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  if (!Platform.isAndroid) {
    testWidgets(
      'android proot suite is Android-only',
      (tester) async {},
      skip: true,
    );
    return;
  }

  late _Harness h;

  setUpAll(() async {
    h = await _Harness.open();
  });

  testWidgets('1 probe reports supported ABI and proot', (tester) async {
    await tester.pump();
    final probe = await h.channel.probe();
    _log(
      'PROBE supported=${probe.supported} abi=${probe.abi} '
      'proot=${probe.prootPath} loader=${probe.loaderPath} '
      'reason=${probe.reason}',
    );
    expect(
      probe.supported,
      isTrue,
      reason: probe.reason ?? 'probe unsupported',
    );
    expect(probe.abi, anyOf('armeabi-v7a', 'arm64-v8a', 'x86_64'));
    expect(probe.prootPath, isNotNull);
    expect(File(probe.prootPath!).existsSync(), isTrue);
  }, timeout: _suiteTimeout);

  testWidgets('2 freeSpace is greater than 1 GiB', (tester) async {
    await tester.pump();
    final envDir = await AppDirectories.getEnvironmentDirectory();
    final space = await h.channel.freeSpace(envDir.path);
    _log(
      'FREE_SPACE freeBytes=${space.freeBytes} totalBytes=${space.totalBytes} '
      '(${(space.freeBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GiB free)',
    );
    expect(space.freeBytes, greaterThan(1024 * 1024 * 1024));
  }, timeout: _suiteTimeout);

  testWidgets('3 environment install reaches ready', (tester) async {
    await tester.pump();
    await h.ensureReady();
    expect(h.env.state.phase, EnvironmentPhase.ready);
    expect(
      File(p.join(h.installer.rootfsDir.path, kKelivoVersionFile)).existsSync(),
      isTrue,
    );
    _log(
      'INSTALL ready distro=${h.env.state.distro} version=${h.env.state.version} '
      'arch=${h.env.state.arch} mirror=${h.env.state.lastMirrorBase} '
      'seconds=${h.installSeconds} tarballBytes=${h.tarballBytes} '
      'alreadyInstalled=${h.alreadyInstalled}',
    );
  }, timeout: _suiteTimeout);

  testWidgets('4 runtime.status is ready for the Android guest', (
    tester,
  ) async {
    await tester.pump();
    expect(h.env.state.phase, EnvironmentPhase.ready);
    final status = await h.runtime.status();
    _log(
      'STATUS ready=${status.ready} '
      'engine=${status.engine} reason=${status.reason}',
    );
    expect(status.ready, isTrue);
    expect(status.engine, 'proot');
  }, timeout: _suiteTimeout);

  testWidgets('5 run uname/os-release/id/HOME/pwd in workspace', (
    tester,
  ) async {
    await tester.pump();
    final result = await h.run(
      'uname -a; cat /etc/os-release | head -3; id; echo HOME=\$HOME; pwd',
    );
    _log(
      'UNAME exit=${result.exit.exitCode} stdout:\n${result.stdout}\n'
      'stderr:\n${result.stderr}',
    );
    expect(result.exit.exitCode, 0);
    expect(result.stdout.toLowerCase(), contains('ubuntu'));
    expect(result.stdout, contains('Linux'));
    expect(
      result.stdout.trim().split('\n').last,
      WorkspacePaths.guestWorkspace,
    );
  }, timeout: _suiteTimeout);

  testWidgets('6 UTF-8 printf/touch/ls has no U+FFFD', (tester) async {
    await tester.pump();
    final result = await h.run("printf '中文\\n'; touch 中文名.txt; ls");
    _log('UTF8 exit=${result.exit.exitCode} stdout:\n${result.stdout}');
    expect(result.exit.exitCode, 0);
    expect(result.stdout, contains('中文'));
    expect(result.stdout, contains('中文名.txt'));
    expect(result.stdout, isNot(contains(_replacementChar)));
    expect(result.stderr, isNot(contains(_replacementChar)));
  }, timeout: _suiteTimeout);

  testWidgets('7 stderr and exit 7', (tester) async {
    await tester.pump();
    final result = await h.run('echo out; echo err 1>&2; exit 7');
    _log(
      'STDERR exit=${result.exit.exitCode} stdout=${result.stdout} '
      'stderr=${result.stderr}',
    );
    expect(result.stdout, contains('out'));
    expect(result.stderr, contains('err'));
    expect(result.exit.exitCode, 7);
  }, timeout: _suiteTimeout);

  testWidgets('8 DNS and apt-get update (report-only on timeout)', (
    tester,
  ) async {
    await tester.pump();
    final result = await h.run(
      'getent hosts deb.debian.org || nslookup ubuntu.com; '
      'apt-get update 2>&1 | tail -3',
      timeout: const Duration(minutes: 5),
    );
    _log(
      'APT timedOut=${result.exit.timedOut} exit=${result.exit.exitCode} '
      'durationMs=${result.exit.duration.inMilliseconds} '
      'stdout:\n${result.stdout}\nstderr:\n${result.stderr}',
    );
    if (result.exit.timedOut) {
      _log('APT_RESULT timeout — not failing the suite');
      return;
    }
    final combined = '${result.stdout}\n${result.stderr}';
    final reached =
        combined.contains('Get:') ||
        combined.contains('Hit:') ||
        combined.contains('Ign:') ||
        combined.contains('Reading package lists') ||
        combined.contains('address');
    _log('APT_RESULT reachedMirror=$reached');
  }, timeout: _suiteTimeout);

  testWidgets('9 timeout kills sleep 30.123', (tester) async {
    await tester.pump();
    final sw = Stopwatch()..start();
    final slept = await h.run(
      'sleep 30.123',
      timeout: const Duration(seconds: 2),
    );
    sw.stop();
    _log(
      'TIMEOUT durationMs=${sw.elapsedMilliseconds} '
      'eventMs=${slept.exit.duration.inMilliseconds} '
      'timedOut=${slept.exit.timedOut} cancelled=${slept.exit.cancelled}',
    );
    expect(sw.elapsed, lessThan(const Duration(seconds: 6)));
    expect(slept.exit.timedOut, isTrue);

    final check = await h.run(
      r'''ps -ef | grep -v grep | grep '[s]leep 30.123' || echo gone''',
    );
    _log('TIMEOUT_PGREP stdout=${check.stdout} stderr=${check.stderr}');
    expect(check.stdout, contains('gone'));
  }, timeout: _suiteTimeout);

  testWidgets('10 cancel kills process tree', (tester) async {
    await tester.pump();
    const runId = 'cancel-40-5';
    final sw = Stopwatch()..start();
    late final CommandExited exit;
    final sub = h.runtime
        .run(
          CommandRequest(
            runId: runId,
            command: "sh -c 'sleep 40.5 & wait'",
            cwd: WorkspacePaths.guestWorkspace,
            timeout: const Duration(seconds: 60),
            env: _guestEnv,
            mounts: h.paths.mounts,
          ),
        )
        .listen((event) {
          if (event is CommandExited) exit = event;
        });
    try {
      await Future.wait<void>([
        sub.asFuture<void>(),
        Future<void>.delayed(
          const Duration(seconds: 1),
          () => h.runtime.cancel(runId),
        ),
      ]).timeout(const Duration(seconds: 5));
      sw.stop();
    } finally {
      await sub.cancel();
    }
    _log(
      'CANCEL durationMs=${sw.elapsedMilliseconds} cancelled=${exit.cancelled} '
      'exit=${exit.exitCode}',
    );
    expect(sw.elapsed, lessThanOrEqualTo(const Duration(seconds: 5)));
    expect(exit.cancelled, isTrue);

    final check = await h.run(
      r'''ps -ef | grep -v grep | grep '[s]leep 40.5' || echo gone''',
    );
    _log('CANCEL_PGREP stdout=${check.stdout}');
    expect(check.stdout, contains('gone'));
  }, timeout: _suiteTimeout);

  testWidgets('11 PTY echo, resize, stty size, exit', (tester) async {
    await tester.pump();
    final (session, buffer) = await h.openPty(h.paths);
    await session.write(utf8.encode('echo PTY_OK_\$((6*7))\r'));
    await _waitUntil(
      () => buffer.toString().contains('PTY_OK_42'),
      timeout: const Duration(seconds: 20),
      label: 'PTY_OK_42',
      dump: buffer,
    );
    _log('PTY_ECHO ${_stripAnsi(buffer.toString())}');

    await session.resize(100, 40);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await session.write(utf8.encode('stty size\r'));
    await _waitUntil(
      () => RegExp(r'\b40\s+100\b').hasMatch(_stripAnsi(buffer.toString())),
      timeout: const Duration(seconds: 15),
      label: 'stty 40 100',
      dump: buffer,
    );
    _log('PTY_STTY ${_stripAnsi(buffer.toString())}');
  }, timeout: _suiteTimeout);

  testWidgets(
    '11a overlapping children and PTYs keep workspace, chat and tmp isolated',
    (tester) async {
      await tester.pump();
      final root = await h.root.createTemp('sessions_');
      addTearDown(() => root.delete(recursive: true));
      final skills = await Directory(p.join(root.path, 'skills')).create();
      final sessions = {
        for (final tag in ['a', 'b'])
          tag: WorkspacePaths.sandboxed(
            workspaceHostRoot: p.join(root.path, tag, 'workspace'),
            sessionHostDir: p.join(root.path, tag, 'chat'),
            skillsHostDir: skills.path,
          ),
      };
      await File(
        p.join(skills.path, 'host-skill.txt'),
      ).writeAsString('shared-skill');
      const tmp = '/tmp/shared.txt';
      for (final MapEntry(key: tag, value: paths) in sessions.entries) {
        await Directory(paths.workspaceHostRoot).create(recursive: true);
        await Directory(paths.tmpHostRoot).create(recursive: true);
        await File(
          p.join(paths.workspaceHostRoot, 'identity'),
        ).writeAsString('workspace-$tag');
        await File(
          p.join(paths.sessionHostDir, 'host-chat.txt'),
        ).writeAsString('chat-$tag');
        await authorizedHostFileTools(paths).writeFile(tmp, 'from-tool-$tag');
      }
      final ptys = {
        for (final entry in sessions.entries)
          entry.key: await h.openPty(entry.value),
      };

      Future<void> runChild(String tag, WorkspacePaths paths) async {
        final result = await h.run(
          '''
sh -ec '
  : > /chat/child-ready
  while [ ! -e /skills/release ]; do sleep 0.1; done
  pwd
  cat identity; echo
  cat /chat/host-chat.txt; echo
  cat /skills/host-skill.txt; echo
  cat $tmp; echo
  printf from-shell-$tag > $tmp
  cat /workspace/identity > /chat/child.txt
' & wait \$!
''',
          workspace: paths,
          timeout: const Duration(seconds: 90),
        );
        expect(result.exit.exitCode, 0, reason: result.stderr);
        expect(
          result.stdout,
          '/workspace\nworkspace-$tag\nchat-$tag\nshared-skill\nfrom-tool-$tag\n',
        );
      }

      Future<void> exercisePtys() async {
        // Both children must remain alive throughout both terminal writes.
        final ready = [
          for (final paths in sessions.values)
            File(p.join(paths.sessionHostDir, 'child-ready')),
        ];
        try {
          await _waitUntil(
            () => ready.every((file) => file.existsSync()),
            timeout: const Duration(seconds: 20),
            label: 'both child processes',
            dump: StringBuffer(ready),
          );
          for (final (session, _) in ptys.values) {
            await session
                .write(
                  utf8.encode(
                    'cat identity > /chat/pty.txt && printf "PTY:%s\\n" "\$(cat /chat/pty.txt)"\r',
                  ),
                )
                .timeout(_cleanupTimeout);
          }
          for (final MapEntry(key: tag, value: (_, buffer)) in ptys.entries) {
            final marker = 'PTY:workspace-$tag';
            await _waitUntil(
              () => buffer.toString().contains(marker),
              timeout: const Duration(seconds: 15),
              label: marker,
              dump: buffer,
            );
          }
        } finally {
          await File(p.join(skills.path, 'release')).create();
        }
      }

      await Future.wait<void>([
        for (final entry in sessions.entries) runChild(entry.key, entry.value),
        exercisePtys(),
      ]);
      expect(ptys['a']!.$2.toString(), isNot(contains('PTY:workspace-b')));
      expect(ptys['b']!.$2.toString(), isNot(contains('PTY:workspace-a')));
      for (final MapEntry(key: tag, value: paths) in sessions.entries) {
        for (final file in ['child.txt', 'pty.txt']) {
          expect(
            await File(p.join(paths.sessionHostDir, file)).readAsString(),
            'workspace-$tag',
          );
        }
        expect(
          await File(p.join(paths.tmpHostRoot, 'shared.txt')).readAsString(),
          'from-shell-$tag',
        );
        expect(
          (await authorizedHostFileTools(paths).readFile(tmp)).text,
          '     1|from-shell-$tag\n',
        );
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets('11b file tools enforce a read-only external mount', (
    tester,
  ) async {
    await tester.pump();
    final external = await h.root.createTemp('external_');
    addTearDown(() => external.delete(recursive: true));
    final marker = await File(
      p.join(external.path, 'identity'),
    ).writeAsString('original');
    const guest = '/mounts/notes';
    final files = authorizedHostFileTools(
      WorkspacePaths.sandboxed(
        workspaceHostRoot: h.paths.workspaceHostRoot,
        sessionHostDir: h.paths.sessionHostDir,
        skillsHostDir: h.paths.skillsHostDir,
        externalMounts: [
          Mount(host: external.path, guest: guest, readOnly: true),
        ],
      ),
    );
    expect((await files.readFile('$guest/identity')).text, '     1|original\n');
    await expectLater(
      files.writeFile('$guest/identity', 'changed'),
      throwsA(
        isA<ToolPermissionException>().having(
          (e) => e.code,
          'code',
          'mount_readonly',
        ),
      ),
    );
    expect(await marker.readAsString(), 'original');
  });

  testWidgets('11c GNU cp copies and overwrites in tmp and workspace', (
    tester,
  ) async {
    await tester.pump();
    final result = await h.run(r'''
set -e
cp --version
for base in /tmp /workspace; do
  dir=$(mktemp -d "$base/kelivo-cp-XXXXXX")
  printf 'old contents' > "$dir/src"
  cp "$dir/src" "$dir/dst"
  test "$(cat "$dir/dst")" = 'old contents'
  printf 'new contents' > "$dir/src"
  cp "$dir/src" "$dir/dst"
  test "$(cat "$dir/dst")" = 'new contents'
done
printf 'COPY_OK\n'
''');
    expect(result.exit.exitCode, 0, reason: result.stderr);
    expect(result.stdout, contains('GNU coreutils'));
    expect(result.stdout, endsWith('COPY_OK\n'));
  }, timeout: _suiteTimeout);

  testWidgets('11d 20 sequential execs succeed', (tester) async {
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      final result = await h.run('echo seq-$i && true');
      expect(result.exit.exitCode, 0, reason: 'seq $i: ${result.stderr}');
      expect(result.stdout, 'seq-$i\n');
    }
  }, timeout: _suiteTimeout);

  testWidgets('12 WorkspaceToolsService sandboxed file + shell + escape', (
    tester,
  ) async {
    await tester.pump();
    final runtimeProvider = WorkspaceRuntimeProvider()..register(h.runtime);
    addTearDown(runtimeProvider.dispose);
    final tools = WorkspaceToolsService(runtimeProvider: runtimeProvider);
    addTearDown(tools.registry.dispose);
    final now = DateTime.now().toUtc();
    final ctx = WorkspaceToolContext(
      workspace: Workspace(
        id: 'verify-android',
        name: 'verify-android',
        kind: WorkspaceKind.managed,
        createdAt: now,
        updatedAt: now,
      ),
      binding: const WorkspaceBinding(workspaceId: 'verify-android'),
      paths: h.paths,
      sessionDir: h.sessionDir,
      outputsDir: Directory(p.join(h.sessionDir.path, 'outputs')),
      conversationId: 'verify-android-conv',
      runtimeStatus: await h.runtime.status(),
      runtimeRegistered: true,
    );

    Map<String, dynamic> jsonOf(Object? raw) {
      final decoded = jsonDecode(ClientToolResult.fromHandler(raw).content);
      return Map<String, dynamic>.from(decoded as Map);
    }

    final written = await tools.handle(ctx, 'write_file', {
      'path': '/workspace/note.txt',
      'content': 'hello world',
    }, toolCallId: 'write-1');
    final writtenBody = jsonOf(written);
    _log('WRITE $writtenBody');
    expect(writtenBody['ok'], isTrue);
    expect(writtenBody['path'], '/workspace/note.txt');

    final read = await tools.handle(ctx, 'read_file', {
      'path': '/workspace/note.txt',
    }, toolCallId: 'read-1');
    final readText = ClientToolResult.fromHandler(read).content;
    _log('READ $readText');
    expect(readText, contains('hello world'));

    final edited = await tools.handle(ctx, 'edit_file', {
      'path': '/workspace/note.txt',
      'old_string': 'hello',
      'new_string': 'howdy',
    }, toolCallId: 'edit-1');
    final editedBody = jsonOf(edited);
    final editedMeta = WorkspaceToolMetadata.fromJson(
      ClientToolResult.fromHandler(edited).metadata!,
    );
    _log(
      'EDIT body=$editedBody added=${editedMeta.added} '
      'removed=${editedMeta.removed} strategy=${editedMeta.strategy} '
      'diff=${editedMeta.diff}',
    );
    expect(editedBody['ok'], isTrue);
    expect(editedBody['replacements'], 1);
    expect(editedMeta.diff, isNotNull);

    final listing = ClientToolResult.fromHandler(
      await tools.handle(ctx, 'list_dir', {
        'path': '/workspace',
      }, toolCallId: 'list-1'),
    ).content;
    _log('LIST_DIR $listing');
    expect(listing, contains('note.txt'));

    final glob = ClientToolResult.fromHandler(
      await tools.handle(ctx, 'glob', {
        'pattern': '**/*.txt',
        'path': '/workspace',
      }, toolCallId: 'glob-1'),
    ).content;
    _log('GLOB $glob');
    expect(glob, contains('note.txt'));

    final grep = ClientToolResult.fromHandler(
      await tools.handle(ctx, 'grep', {
        'pattern': 'howdy',
        'path': '/workspace',
      }, toolCallId: 'grep-1'),
    ).content;
    _log('GREP $grep');
    expect(grep, contains('howdy'));

    final shell = await tools.handle(ctx, 'shell', {
      'command': 'pwd && cat /workspace/note.txt',
    }, toolCallId: 'shell-1');
    final shellBody = jsonOf(shell);
    _log('SHELL $shellBody');
    expect(shellBody['exit_code'], 0);
    expect(shellBody['stdout'], contains('/workspace'));
    expect(shellBody['stdout'], contains('howdy world'));

    final escape = await tools.handle(ctx, 'write_file', {
      'path': '../escape',
      'content': 'nope',
    }, toolCallId: 'escape-1');
    final escapeBody = jsonOf(escape);
    _log('ESCAPE $escapeBody');
    expect(escapeBody['error'], 'path_error');
  }, timeout: _suiteTimeout);

  group('mirror guest files', () {
    testWidgets('13 MirrorService detect/apply/restore pip', (tester) async {
      await tester.pump();
      await h.ensureReady();

      final probesByCategory = <MirrorCategory, List<MirrorProbe>>{};
      for (final category in [
        MirrorCategory.apt,
        MirrorCategory.pip,
        MirrorCategory.npm,
      ]) {
        final probes = await h.mirrors.detect(category);
        probesByCategory[category] = probes;
        for (final probe in probes) {
          _log(
            'MIRROR ${category.name} ${probe.uri} '
            'latencyMs=${probe.latency?.inMilliseconds} error=${probe.error}',
          );
        }
      }

      try {
        await _assertPipMirrorRoundTrip(
          h,
          probesByCategory[MirrorCategory.pip]!,
        );
        await _assertAptMirrorRoundTrip(
          h,
          probesByCategory[MirrorCategory.apt]!,
        );
      } finally {
        try {
          await h.mirrors.restoreOfficial(MirrorCategory.pip);
        } finally {
          await h.mirrors.restoreOfficial(MirrorCategory.apt);
        }
      }
    }, timeout: _suiteTimeout);
  });

  testWidgets(
    '14 Android guest checks commands and exchanges MCP over raw pipes',
    (tester) async {
      await tester.pump();
      await h.ensureReady();
      expect((await h.runtime.status()).ready, isTrue);
      await expectLater(
        requireWorkspaceStdioCommand(
          runtime: h.runtime,
          command: 'kelivo-nonexistent-mcp-command',
          cwd: '/root',
          environment: const {},
          timeout: const Duration(seconds: 10),
          isCancelled: () => false,
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('kelivo-nonexistent-mcp-command'),
          ),
        ),
      );
      final transport = await WorkspaceStdioTransport.start(
        runtime: h.runtime,
        command: '/bin/sh',
        startupTimeout: const Duration(seconds: 15),
        arguments: [
          '-c',
          r'''
while IFS= read -r line; do
  id=$(printf '%s' "$line" | sed -n 's/.*"id":\([0-9][0-9]*\).*/\1/p')
  [ -n "$id" ] || continue
  case "$line" in
    *'"method":"initialize"'*) result='{"protocolVersion":"2025-03-26","capabilities":{"tools":{}},"serverInfo":{"name":"guest-test","version":"1"}}';;
    *'"method":"tools/list"'*) result='{"tools":[{"name":"echo","description":"Echo","inputSchema":{"type":"object"}}]}';;
    *'"method":"tools/call"'*) result='{"content":[{"type":"text","text":"guest pipe works"}]}';;
    *) result='{}';;
  esac
  printf '{"jsonrpc":"2.0","id":%s,"result":%s}\n' "$id" "$result"
done
''',
        ],
      );
      addTearDown(transport.close);
      final client = mcp.McpClient.createClient(
        mcp.McpClient.simpleConfig(
          name: 'stdio-test',
          version: '1',
          requestTimeout: const Duration(seconds: 15),
        ),
      );
      try {
        await client.connect(transport);
        expect(client.serverInfo?['name'], 'guest-test');
        expect((await client.listTools()).single.name, 'echo');
        expect(
          (await client.callTool('echo', {})).content.single.toJson()['text'],
          'guest pipe works',
        );
      } finally {
        client.dispose();
        await transport.onClose.timeout(const Duration(seconds: 15));
      }
    },
    timeout: _suiteTimeout,
  );

  testWidgets('15 cleanup owned workspace and session directories', (
    tester,
  ) async {
    await tester.pump();
    await h.workspaceDir.delete(recursive: true);
    await h.sessionDir.delete(recursive: true);
    expect(await h.workspaceDir.exists(), isFalse);
    expect(await h.sessionDir.exists(), isFalse);
  }, timeout: _suiteTimeout);
}

const Map<String, String> _guestEnv = {
  'HOME': '/root',
  'LANG': 'C.UTF-8',
  'PATH': '/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin',
  'TERM': 'dumb',
  'DEBIAN_FRONTEND': 'noninteractive',
};

class _RunResult {
  const _RunResult({
    required this.stdout,
    required this.stderr,
    required this.exit,
  });

  final String stdout;
  final String stderr;
  final CommandExited exit;
}

class _TestPaths extends PathProviderPlatform {
  _TestPaths(this.root);
  final Directory root;

  @override
  Future<String> getApplicationDocumentsPath() async => root.path;
  @override
  Future<String> getApplicationSupportPath() async => root.path;
  @override
  Future<String> getApplicationCachePath() async => p.join(root.path, 'cache');
  @override
  Future<String> getTemporaryPath() async => p.join(root.path, 'tmp');
}

class _Harness {
  _Harness({
    required this.root,
    required this.channel,
    required this.env,
    required this.installer,
    required this.runtime,
    required this.mirrors,
    required this.workspaceDir,
    required this.sessionDir,
    required this.paths,
  });

  final Directory root;
  final WorkspaceChannel channel;
  final EnvironmentProvider env;
  final EnvironmentInstaller installer;
  final AndroidProotRuntime runtime;
  final MirrorService mirrors;
  final Directory workspaceDir;
  final Directory sessionDir;
  final WorkspacePaths paths;

  bool alreadyInstalled = false;
  double? installSeconds;
  int? tarballBytes;
  int _runSeq = 0;

  static Future<_Harness> open() async {
    // Environment replacement stops every guest in the package. Use a fresh,
    // isolated application id even though the files below are test-owned.
    final package = (await PackageInfo.fromPlatform()).packageName;
    if (package.isEmpty ||
        package == 'com.psyche.kelivo' ||
        package == 'com.psyche.kelivo.test') {
      throw StateError(
        'PRoot integration requires an isolated test application id',
      );
    }
    final root = await Directory.systemTemp.createTemp('kelivo_proot_it_');
    addTearDown(() => root.delete(recursive: true));
    final previousPaths = PathProviderPlatform.instance;
    addTearDown(() => PathProviderPlatform.instance = previousPaths);
    PathProviderPlatform.instance = _TestPaths(root);
    // Recovery can rename an old rootfs. Check ownership before bootstrap.
    expect((await AppDirectories.getAppDataDirectory()).path, root.path);
    expect((await AppDirectories.getContentDirectory()).path, root.path);
    final environment = await AppDirectories.getEnvironmentDirectory();
    expect(environment.path, p.join(root.path, 'environment'));
    expect(await environment.list().isEmpty, isTrue);
    final db = AppDatabase.open(
      file: File(p.join(root.path, AppDatabase.databaseFileName)),
    );
    addTearDown(db.close);
    final preferences = BusinessPreferences(BusinessRepository(db));
    addTearDown(preferences.close);
    final env = EnvironmentProvider(preferences: preferences);
    addTearDown(env.dispose);
    await env.loaded;
    final stack = await createMobileWorkspaceStack(env: env);
    if (stack == null) {
      throw StateError('createMobileWorkspaceStack returned null on Android');
    }
    addTearDown(stack.dependencies.dispose);
    final installer = stack.manager as EnvironmentInstaller;
    expect(installer.rootfsDir.path, p.join(environment.path, 'rootfs'));
    addTearDown(installer.reset);
    addTearDown(() => stack.channel.keepScreenOn(false));
    await stack.channel.keepScreenOn(true);
    final runtime = stack.runtime as AndroidProotRuntime;
    final workspaceDir = await AppDirectories.workspaceFilesDir(
      'verify-android',
    );
    final sessionDir = await AppDirectories.sessionDir('verify-android-conv');
    final skillsDir = await AppDirectories.getSkillsDirectory();
    expect(
      workspaceDir.path,
      p.join(root.path, 'workspaces', 'verify-android', 'files'),
    );
    expect(
      sessionDir.path,
      p.join(root.path, 'sessions', 'verify-android-conv'),
    );
    expect(skillsDir.path, p.join(root.path, 'skills'));
    final paths = WorkspacePaths.sandboxed(
      workspaceHostRoot: workspaceDir.path,
      sessionHostDir: sessionDir.path,
      skillsHostDir: skillsDir.path,
    );
    await Directory(paths.tmpHostRoot).create(recursive: true);
    _log(
      'HARNESS workspace=${workspaceDir.path} session=${sessionDir.path} '
      'rootfs=${installer.rootfsDir.path} phase=${env.state.phase}',
    );
    return _Harness(
      root: root,
      channel: stack.channel,
      env: env,
      installer: installer,
      runtime: runtime,
      mirrors: stack.mirrors,
      workspaceDir: workspaceDir,
      sessionDir: sessionDir,
      paths: paths,
    );
  }

  Future<void> ensureReady() async {
    final versionFile = File(
      p.join(installer.rootfsDir.path, kKelivoVersionFile),
    );
    if (await versionFile.exists()) {
      alreadyInstalled = true;
      await installer.ensureInstalled();
      expect(env.state.phase, EnvironmentPhase.ready);
      await _recordTarballSize();
      _log(
        'INSTALL skipped; already on disk version=${env.state.version} '
        'mirror=${env.state.lastMirrorBase} tarballBytes=$tarballBytes',
      );
      return;
    }

    Future<void> once() async {
      var lastPrint = DateTime.fromMillisecondsSinceEpoch(0);
      EnvironmentPhase? lastPhase;
      await installer.install(
        onProgress: (state) {
          final now = DateTime.now();
          if (state.phase != lastPhase ||
              now.difference(lastPrint) >= const Duration(seconds: 3)) {
            lastPhase = state.phase;
            lastPrint = now;
            _log(
              'INSTALL ${state.phase.name} progress=${state.progress} '
              'bytes=${state.bytesDownloaded}/${state.bytesTotal} '
              'mirror=${state.lastMirrorBase}',
            );
          }
        },
      );
    }

    final sw = Stopwatch()..start();
    await once();
    if (env.state.phase == EnvironmentPhase.error &&
        env.state.errorMessage == EnvironmentError.network) {
      _log('INSTALL network error; retrying once');
      await once();
    }
    sw.stop();
    installSeconds = sw.elapsedMilliseconds / 1000.0;
    await _recordTarballSize();
    if (env.state.phase != EnvironmentPhase.ready) {
      throw TestFailure(
        'install did not reach ready: phase=${env.state.phase} '
        'error=${env.state.errorMessage} seconds=$installSeconds '
        'mirror=${env.state.lastMirrorBase}',
      );
    }
  }

  Future<void> _recordTarballSize() async {
    tarballBytes = env.state.bytesTotal;
    final downloads = installer.downloadsDir;
    if (!await downloads.exists()) return;
    await for (final entity in downloads.list()) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (name.contains('ubuntu-base') &&
          (name.endsWith('.tar.gz') || name.endsWith('.part'))) {
        tarballBytes = await entity.length();
        return;
      }
    }
  }

  Future<(PtySession, StringBuffer)> openPty(WorkspacePaths workspace) async {
    final session = await runtime.openPty(
      mounts: workspace.mounts,
      cwd: WorkspacePaths.guestWorkspace,
      env: kTerminalGuestEnv,
      cols: 80,
      rows: 24,
    );
    addTearDown(() async {
      try {
        await session.close().timeout(_cleanupTimeout);
      } finally {
        try {
          final code = await session.exitCode.timeout(_cleanupTimeout);
          _log('PTY_EXIT $code');
        } catch (_) {
          if (session is ChannelPtySession) {
            await session.detach().timeout(_cleanupTimeout);
          }
          rethrow;
        }
      }
    });
    final buffer = StringBuffer();
    final sub = const Utf8Decoder(
      allowMalformed: true,
    ).bind(session.output).listen(buffer.write);
    addTearDown(() => sub.cancel().timeout(_cleanupTimeout));
    return (session, buffer);
  }

  Future<_RunResult> run(
    String command, {
    Duration timeout = const Duration(seconds: 60),
    String? cwd,
    WorkspacePaths? workspace,
  }) async {
    final stdout = <int>[];
    final stderr = <int>[];
    CommandExited? exit;
    final sub = runtime
        .run(
          CommandRequest(
            runId: 'it-${++_runSeq}',
            command: command,
            cwd: cwd ?? WorkspacePaths.guestWorkspace,
            timeout: timeout,
            env: _guestEnv,
            mounts: (workspace ?? paths).mounts,
          ),
        )
        .listen((event) {
          switch (event) {
            case CommandStarted():
              break;
            case CommandOutput(:final kind, :final bytes):
              (kind == OutputStreamKind.stdout ? stdout : stderr).addAll(bytes);
            case CommandExited():
              exit = event;
          }
        });
    try {
      await sub.asFuture<void>().timeout(timeout + _cleanupTimeout);
    } finally {
      await sub.cancel().timeout(_cleanupTimeout);
    }
    final completed = exit;
    if (completed == null) {
      throw TestFailure('command produced no exit: $command');
    }
    return _RunResult(
      stdout: utf8.decode(stdout, allowMalformed: true),
      stderr: utf8.decode(stderr, allowMalformed: true),
      exit: completed,
    );
  }
}

Future<void> _waitUntil(
  bool Function() ready, {
  required Duration timeout,
  required String label,
  required StringBuffer dump,
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    if (ready()) return;
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }
  throw TestFailure(
    'timed out waiting for $label; output:\n${_stripAnsi(dump.toString())}',
  );
}

String _stripAnsi(String raw) {
  return raw.replaceAll(RegExp(r'\x1B\[[0-9;]*[A-Za-z]'), '');
}

void _log(String message) {
  // ignore: avoid_print
  print('VERIFY_ANDROID $message');
}

Uri _fastestMirror(
  List<MirrorProbe> probes, {
  required String label,
  bool Function(Uri uri)? prefer,
}) {
  final winner = probes.where((item) => item.latency != null).toList()
    ..sort((a, b) => a.latency!.compareTo(b.latency!));
  expect(winner, isNotEmpty, reason: 'no $label mirror responded');
  if (prefer != null) {
    for (final item in winner) {
      if (prefer(item.uri)) return item.uri;
    }
  }
  return winner.first.uri;
}

Future<String> _guestCat(_Harness h, String path) async {
  final result = await h.run('cat $path');
  expect(result.exit.exitCode, 0, reason: 'could not read $path');
  return result.stdout;
}

Future<bool> _guestExists(_Harness h, String path) async {
  final result = await h.run('test -f $path && echo PRESENT || echo ABSENT');
  expect(result.exit.exitCode, 0, reason: 'could not check $path');
  expect(result.stdout.trim(), anyOf('PRESENT', 'ABSENT'));
  return result.stdout.trim() == 'PRESENT';
}

Future<void> _assertPipMirrorRoundTrip(
  _Harness h,
  List<MirrorProbe> probes,
) async {
  expect(
    await _guestExists(h, '/etc/pip.conf'),
    isFalse,
    reason: 'fresh rootfs should have no /etc/pip.conf before apply',
  );

  // restoreOfficial writes the official source in place, just like apply.
  await h.mirrors.restoreOfficial(MirrorCategory.pip);
  final original = await _guestCat(h, '/etc/pip.conf');
  expect(
    original,
    '[global]\nindex-url = https://pypi.org/simple\ntrusted-host = pypi.org\n',
  );
  final pick = _fastestMirror(probes, label: 'pip');
  _log('PIP_APPLY $pick');
  await h.mirrors.apply(MirrorCategory.pip, pick);

  final applied = await _guestCat(h, '/etc/pip.conf');
  expect(applied, '[global]\nindex-url = $pick\ntrusted-host = ${pick.host}\n');
  expect(await _guestExists(h, '/etc/pip.conf.kelivo-created'), isFalse);
  expect(await _guestExists(h, '/etc/pip.conf.bak'), isFalse);
  expect(await _guestExists(h, '/root/.config/pip/pip.conf'), isFalse);
  expect(RegExp(r'index-url\s*=').allMatches(applied).length, 1);

  _log('PIP_APPLY_AGAIN $pick');
  await h.mirrors.apply(MirrorCategory.pip, pick);
  final again = await _guestCat(h, '/etc/pip.conf');
  expect(again, applied);
  expect(await _guestExists(h, '/etc/pip.conf.kelivo-created'), isFalse);
  expect(
    await _guestExists(h, '/etc/pip.conf.bak'),
    isFalse,
    reason: 'second apply must not back up our own pip.conf',
  );
  expect(await _guestExists(h, '/root/.config/pip/pip.conf'), isFalse);
  expect(RegExp(r'index-url\s*=').allMatches(again).length, 1);

  await h.mirrors.restoreOfficial(MirrorCategory.pip);
  expect(await _guestCat(h, '/etc/pip.conf'), original);
  expect(h.env.mirrors[MirrorCategory.pip]?.useMirror, isFalse);
  expect(await _guestExists(h, '/etc/pip.conf.kelivo-created'), isFalse);
  expect(await _guestExists(h, '/etc/pip.conf.bak'), isFalse);
}

Future<void> _assertAptMirrorRoundTrip(
  _Harness h,
  List<MirrorProbe> probes,
) async {
  await h.mirrors.restoreOfficial(MirrorCategory.apt);
  const sources = '/etc/apt/sources.list.d/ubuntu.sources';
  final original = await _guestCat(h, sources);
  expect(original.trim(), isNotEmpty, reason: '$sources missing before apply');
  final official = MirrorService.officialEntry(
    MirrorCategory.apt,
    arch: h.env.state.arch!,
  ).baseUri;
  expect(original, contains('URIs: $official\n'));

  final pick = _fastestMirror(
    probes,
    label: 'apt',
    prefer: (uri) => !uri.host.contains('ubuntu.com'),
  );
  _log('APT_APPLY $pick');
  await h.mirrors.apply(MirrorCategory.apt, pick);

  final applied = await _guestCat(h, sources);
  expect(applied, original.replaceFirst('URIs: $official\n', 'URIs: $pick\n'));
  expect(await _guestExists(h, '$sources.bak'), isFalse);
  expect(await _guestExists(h, '$sources.kelivo-created'), isFalse);

  await h.mirrors.restoreOfficial(MirrorCategory.apt);
  expect(h.env.mirrors[MirrorCategory.apt]?.useMirror, isFalse);
  expect(await _guestExists(h, '$sources.bak'), isFalse);
  expect(await _guestExists(h, '$sources.kelivo-created'), isFalse);
  final restored = await _guestCat(h, sources);
  expect(
    restored,
    original,
    reason: 'apt sources after restore:\n$restored\noriginal:\n$original',
  );
}
