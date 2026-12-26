import 'dart:math';

import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/api/opencode_free.dart';
import 'package:Kelivo/core/services/api/provider_request_headers.dart';
import 'package:flutter_test/flutter_test.dart';

const _native = 'ses_123456789abc0123456789ABCD';
final _format = RegExp(r'^ses_[0-9a-f]{12}[0-9A-Za-z]{14}$');

void main() {
  test('minting carries current time and a real same-millisecond counter', () {
    var now = DateTime.utc(2026, 12, 21);
    final sessions = OpenCodeFreeSessions(now: () => now, random: Random(7));
    final expectedRandom = Random(7);
    const alphabet =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
    for (var counter = 1; counter <= 3; counter++) {
      final id = sessions.resolve(conversationId: 'unrelated-$counter');
      expect(id, matches(_format));
      final decoded =
          (~int.parse(id.substring(4, 16), radix: 16)) & ((1 << 48) - 1);
      expect(decoded >> 12, now.millisecondsSinceEpoch & ((1 << 36) - 1));
      expect(decoded & 0xfff, counter);
      expect(
        id.substring(16),
        List.generate(
          14,
          (_) => alphabet[expectedRandom.nextInt(256) % 62],
        ).join(),
      );
    }
    now = now.add(const Duration(milliseconds: 1));
    final next = sessions.resolve(conversationId: 'next-timestamp');
    final decoded =
        (~int.parse(next.substring(4, 16), radix: 16)) & ((1 << 48) - 1);
    expect(decoded & 0xfff, 1);
  });

  test('conversations and anonymous ownership reuse without colliding', () {
    final sessions = OpenCodeFreeSessions(random: Random(1));
    final first = sessions.resolve(conversationId: 'c1');
    final anonymous = sessions.resolve();
    expect(sessions.resolve(conversationId: 'c1'), first);
    expect(sessions.resolve(conversationId: 'c2'), isNot(first));
    expect(sessions.resolve(conversationId: ' c1'), first);
    expect(sessions.resolve(), anonymous);
    expect(sessions.resolve(conversationId: '  '), anonymous);
    expect(anonymous, isNot(first));
  });

  test('two-hour idle expiry is refreshed independently on lookup', () {
    var now = DateTime.utc(2026, 12, 21);
    final sessions = OpenCodeFreeSessions(now: () => now, random: Random(2));
    final first = sessions.resolve(conversationId: 'c1');
    final idle = sessions.resolve(conversationId: 'idle');
    final anonymous = sessions.resolve();
    now = now.add(const Duration(hours: 1, minutes: 59));
    expect(sessions.resolve(conversationId: 'c1'), first);
    expect(sessions.resolve(), anonymous);
    now = now.add(const Duration(minutes: 1));
    expect(sessions.resolve(conversationId: 'c1'), first);
    expect(sessions.resolve(), anonymous);
    expect(sessions.resolve(conversationId: 'idle'), isNot(idle));
    now = now.add(const Duration(hours: 2));
    expect(sessions.resolve(conversationId: 'c1'), isNot(first));
    expect(sessions.resolve(), isNot(anonymous));
  });

  test('5000-entry LRU refreshes hits and excludes anonymous ownership', () {
    var now = DateTime.utc(2026, 12, 21);
    final sessions = OpenCodeFreeSessions(now: () => now, random: Random(3));
    final anonymous = sessions.resolve();
    final ids = <String>[];
    for (var i = 0; i < 5000; i++) {
      now = now.add(const Duration(milliseconds: 1));
      ids.add(sessions.resolve(conversationId: 'c$i'));
    }
    expect(sessions.resolve(conversationId: 'c0'), ids[0]);
    now = now.add(const Duration(milliseconds: 1));
    sessions.resolve(conversationId: 'overflow');
    expect(sessions.resolve(conversationId: 'c0'), ids[0]);
    expect(sessions.resolve(conversationId: 'c1'), isNot(ids[1]));
    expect(sessions.resolve(), anonymous);
  });

  test(
    'explicit native IDs remain caller-owned and never replace cached IDs',
    () {
      final sessions = OpenCodeFreeSessions(random: Random(4));
      final appOwned = sessions.resolve(conversationId: 'c1');
      expect(
        sessions.resolve(conversationId: 'c1', suppliedSession: _native),
        _native,
      );
      expect(sessions.resolve(suppliedSession: ' $_native '), _native);
      expect(sessions.resolve(conversationId: _native), _native);
      expect(sessions.forget(_native), isFalse);
      expect(sessions.resolve(conversationId: 'c1'), appOwned);
      expect(sessions.forget(appOwned), isTrue);
      final replacement = sessions.resolve(conversationId: 'c1');
      expect(replacement, isNot(appOwned));
      // A late rejection from another in-flight generation owns only its old ID.
      expect(sessions.forget(appOwned), isFalse);
      expect(sessions.resolve(conversationId: 'c1'), replacement);
    },
  );

  test(
    'anonymous invalidation cannot evict a conversation or its replacement',
    () {
      final sessions = OpenCodeFreeSessions(random: Random(5));
      final conversation = sessions.resolve(conversationId: 'c1');
      final anonymous = sessions.resolve();
      expect(sessions.forget(anonymous), isTrue);
      final replacement = sessions.resolve();
      expect(replacement, isNot(anonymous));
      expect(sessions.forget(anonymous), isFalse);
      expect(sessions.resolve(), replacement);
      expect(sessions.resolve(conversationId: 'c1'), conversation);
    },
  );

  test('invalid, oversized and injected native hints never enter headers', () {
    final sessions = OpenCodeFreeSessions(random: Random(6));
    final expected = sessions.resolve(conversationId: 'c1');
    for (final value in [
      '',
      'legacy-id',
      'ses_${'a' * 300}',
      _native.toUpperCase(),
      '$_native\r\nx-evil: yes',
      '\n$_native',
      '$_native\u0000',
    ]) {
      expect(
        sessions.resolve(conversationId: 'c1', suppliedSession: value),
        expected,
        reason: value,
      );
    }
  });

  test('official API allowlist is method, authority and path exact', () {
    for (final route in [
      ('GET', 'https://opencode.ai/inference/v1/models'),
      ('GET', 'https://OPENCODE.AI:443/inference/v1/models'),
      ('POST', 'https://opencode.ai/inference/v1/chat/completions'),
    ]) {
      expect(isOpenCodeFreeApiRequest(route.$1, Uri.parse(route.$2)), isTrue);
    }
    for (final route in [
      ('POST', 'https://opencode.ai/inference/v1/models'),
      ('GET', 'https://opencode.ai/inference/v1/chat/completions'),
      ('HEAD', 'https://opencode.ai/inference/v1/models'),
      ('GET', 'http://opencode.ai/inference/v1/models'),
      ('GET', 'https://opencode.ai:8443/inference/v1/models'),
      ('GET', 'https://opencode.ai.example.com/inference/v1/models'),
      ('GET', 'https://fakeopencode.ai/inference/v1/models'),
      ('GET', 'https://opencode.ai./inference/v1/models'),
      ('GET', 'https://user@opencode.ai/inference/v1/models'),
      ('GET', 'https://opencode.ai/inference/v1/models#fragment'),
      ('GET', 'https://opencode.ai/inference/v1/models#'),
      ('GET', 'https://opencode.ai/inference/v1/models/'),
      ('GET', 'https://opencode.ai/zen/v1/models'),
      ('GET', 'https://opencode.ai/attachment.png'),
      ('POST', 'https://opencode.ai/inference/v1/responses'),
    ]) {
      expect(
        isOpenCodeFreeApiRequest(route.$1, Uri.parse(route.$2)),
        isFalse,
        reason: '$route',
      );
    }
  });

  test('final headers replace case variants and retain unrelated fields', () {
    final headers = <String, String>{
      'authorization': 'secret',
      'AUTHORIZATION': 'other',
      'content-type': 'text/plain',
      'accept': 'application/json',
      'X-OpenCode-Request': 'obsolete',
      'X-OpenCode-Session': 'conflict',
      'X-SESSION-ID': 'conflict',
      'X-OpenCode-Session-Id': _native,
      'X-Session-Affinity': 'conflict',
      'X-Unrelated': 'keep',
    };
    applyOpenCodeFreeHeaders(headers, sessionId: _native, stream: true);
    expect(headers, {
      'Authorization': 'Bearer public',
      'Content-Type': 'application/json',
      'Accept': 'text/event-stream',
      'User-Agent': 'opencode/latest/2.0.26/cli',
      'x-opencode-client': 'cli',
      'x-opencode-project': 'global',
      'x-opencode-session': _native,
      'x-opencode-session-id': _native,
      'x-session-affinity': _native,
      'x-session-id': _native,
      'X-Unrelated': 'keep',
    });
    applyOpenCodeFreeHeaders(headers, sessionId: _native, stream: false);
    expect(headers['Accept'], '*/*');
  });

  test('validated v2 identity overrides survive finalization', () {
    final headers = <String, String>{
      'USER-AGENT': 'opencode/dev/3.1.2/desktop',
      'X-OpenCode-Client': 'desktop',
      'X-OPENCODE-PROJECT': 'project 1',
    };
    applyOpenCodeFreeHeaders(headers, sessionId: _native, stream: true);
    expect(headers['User-Agent'], 'opencode/dev/3.1.2/desktop');
    expect(headers['x-opencode-client'], 'desktop');
    expect(headers['x-opencode-project'], 'project 1');
  });

  test('invalid UA, client and project overrides cannot inject headers', () {
    for (final ua in [
      'opencode/1.18.0',
      'opencode/latest/1.0.0/cli',
      'curl/8.0',
      'opencode/latest/2.0.26/cli\n',
      'opencode/latest/2.0.26/cli extra',
      'opencode/${'9' * 60}.0.0/cli',
    ]) {
      final headers = <String, String>{
        'User-Agent': ua,
        'x-opencode-client': 'cli\r\nx-evil: yes',
        'x-opencode-project': 'bad\u0000project',
      };
      applyOpenCodeFreeHeaders(headers, sessionId: _native, stream: true);
      expect(headers['User-Agent'], 'opencode/latest/2.0.26/cli');
      expect(headers['x-opencode-client'], 'cli');
      expect(headers['x-opencode-project'], 'global');
    }
  });

  test('invalid UA does not discard valid client and project overrides', () {
    final headers = <String, String>{
      'User-Agent': 'opencode/1.18.0',
      'x-opencode-client': 'desktop',
      'x-opencode-project': 'project 1',
    };
    applyOpenCodeFreeHeaders(headers, sessionId: _native, stream: true);
    expect(headers['User-Agent'], 'opencode/latest/2.0.26/cli');
    expect(headers['x-opencode-client'], 'desktop');
    expect(headers['x-opencode-project'], 'project 1');
  });

  test(
    'native session takes precedence over other valid aliases and invalid values',
    () {
      const newest = 'ses_abcdefabcdef0123456789ABCD';
      final config = ProviderConfig.defaultsFor('OpenCode Free');
      expect(
        providerSessionHeaders(
          config,
          extraHeaders: {
            'x-opencode-session': newest,
            'X-Session-Id': _native,
            'X-Session-Affinity': 'ses_ffffffffffffffffffffffffFFFFFF',
            'X-OpenCode-Request': 'v1',
          },
        ),
        openCodeFreeSessionHeaders(newest),
      );
      // Falls through to the next valid alias when the primary is invalid.
      expect(
        providerSessionHeaders(
          config,
          extraHeaders: {
            'x-opencode-session': 'legacy',
            'X-Session-Affinity': _native,
            'X-OpenCode-Request': 'v1',
          },
        ),
        openCodeFreeSessionHeaders(_native),
      );
      final generated = providerSessionHeaders(
        config,
        extraHeaders: {
          'x-opencode-session': '$_native\r\nx-evil: yes',
          'x-opencode-session-id': '$_native ',
        },
      )!;
      expect(generated['x-opencode-session'], matches(_format));
      expect(generated.values.toSet(), hasLength(1));
    },
  );

  test('invalid canonical session fails before partially mutating headers', () {
    final headers = <String, String>{'X-Unrelated': 'keep'};
    expect(
      () => applyOpenCodeFreeHeaders(
        headers,
        sessionId: 'injected\r\nheader',
        stream: true,
      ),
      throwsArgumentError,
    );
    expect(headers, {'X-Unrelated': 'keep'});
  });
}
