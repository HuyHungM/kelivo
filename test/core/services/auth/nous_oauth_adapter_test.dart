import 'dart:convert';

import 'package:Kelivo/core/models/provider_oauth.dart';
import 'package:Kelivo/core/services/auth/oauth_cancellation.dart';
import 'package:Kelivo/core/services/auth/provider_oauth_adapter.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _portal = 'https://portal.nousresearch.com';
const _inference = 'https://inference-api.nousresearch.com/v1';
const _welcome = 'https://welcome-api.nousresearch.com/v1';
const _device = {
  'device_code': 'test-device',
  'user_code': 'TEST-CODE',
  'verification_uri': '$_portal/device',
  'verification_uri_complete': '$_portal/device?user_code=TEST-CODE',
  'expires_in': 120,
  'interval': 2,
};
const _tokens = {
  'access_token': 'test-access',
  'refresh_token': 'test-refresh',
  'expires_in': 3600,
  'inference_base_url': '$_welcome/',
};
final _stored = ProviderOAuthCredentials(
  accessToken: 'old-access',
  refreshToken: 'old-refresh',
  expiresAt: DateTime(2025),
  sessionId: 'session',
);

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

OAuthWire _reply(http.Response response) =>
    OAuthWire(MockClient((_) async => response));

Matcher _failure(ProviderOAuthFailure kind) =>
    isA<ProviderOAuthException>().having((e) => e.kind, 'kind', kind);

void main() {
  test('Hermes device login uses the complete URL and slows pending polls', () {
    fakeAsync((async) {
      final adapter =
          ProviderOAuthAdapter.forProvider(OAuthProvider.nous)
              as NousOAuthAdapter;
      final requests = <http.Request>[];
      final wire = OAuthWire(
        MockClient((request) async {
          requests.add(request);
          return switch (requests.length) {
            1 => _json(_device),
            2 => _json({'error': 'authorization_pending'}, 400),
            3 => _json({'error': 'slow_down'}, 400),
            _ => _json(_tokens),
          };
        }),
      );
      OAuthLoginPrompt? prompt;
      ProviderOAuthCredentials? result;
      adapter
          .login(wire, OAuthCancellation(), (p) async => prompt = p)
          .then((value) => result = value);
      async.flushMicrotasks();
      expect(requests.single.method, 'POST');
      expect(requests.single.url.toString(), '$_portal/api/oauth/device/code');
      expect(requests.single.bodyFields, {
        'client_id': 'hermes-cli',
        'scope': 'inference:invoke',
      });
      expect(prompt!.browserAuthorization, isFalse);
      expect(prompt!.url.toString(), _device['verification_uri_complete']);
      expect(prompt!.verificationUri.toString(), _device['verification_uri']);
      expect(prompt!.userCode, _device['user_code']);
      async.elapse(const Duration(seconds: 1));
      expect(requests, hasLength(1));
      async.elapse(const Duration(seconds: 1));
      expect(requests, hasLength(2));
      async.elapse(const Duration(seconds: 2));
      expect(requests, hasLength(3));
      async.elapse(const Duration(seconds: 6));
      expect(requests, hasLength(3));
      async.elapse(const Duration(seconds: 1));
      expect(requests, hasLength(4));
      for (final request in requests.skip(1)) {
        expect(request.method, 'POST');
        expect(request.url.toString(), '$_portal/api/oauth/token');
        expect(request.bodyFields, {
          'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
          'client_id': 'hermes-cli',
          'device_code': 'test-device',
        });
      }
      expect(result!.accessToken, 'test-access');
      expect(result!.refreshToken, 'test-refresh');
      expect(result!.sessionId, isNotEmpty);
      expect(adapter.inferenceBaseUrl, _welcome);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test(
    'device login rejects missing or malformed fields before prompting',
    () async {
      for (final data in [
        for (final key in _device.keys) {..._device}..remove(key),
        {..._device, 'error': 'invalid_request'},
        {..._device, 'device_code': '  '},
        {..._device, 'user_code': 7},
        for (final key in ['verification_uri', 'verification_uri_complete'])
          for (final uri in [
            'http://example.org',
            'https:/device',
            'https://user@example.org',
            'https://bad host/device',
          ])
            {..._device, key: uri},
        for (final key in ['expires_in', 'interval'])
          for (final value in ['invalid', 0, -1, 1.5]) {..._device, key: value},
      ]) {
        final cancellation = OAuthCancellation();
        await expectLater(
          NousOAuthAdapter().login(_reply(_json(data)), cancellation, (
            _,
          ) async {
            cancellation.cancel();
          }),
          throwsA(_failure(ProviderOAuthFailure.invalidResponse)),
          reason: data.keys.join(', '),
        );
      }
    },
  );

  for (final (error, kind) in [
    ('cancel', ProviderOAuthFailure.cancelled),
    ('access_denied', ProviderOAuthFailure.denied),
    ('expired_token', ProviderOAuthFailure.timeout),
    ('deadline', ProviderOAuthFailure.timeout),
    ('slow_down', ProviderOAuthFailure.timeout),
    ('late response', ProviderOAuthFailure.timeout),
  ]) {
    test('device polling stops on $error', () {
      fakeAsync((async) {
        final cancellation = OAuthCancellation();
        var requests = 0;
        final wire = OAuthWire(
          MockClient((_) async {
            if (++requests == 1) return _json({..._device, 'expires_in': 4});
            if (error == 'late response') {
              await Future<void>.delayed(const Duration(seconds: 3));
              return _json(_tokens);
            }
            return _json({
              'error': error == 'deadline' ? 'authorization_pending' : error,
            }, 400);
          }),
        );
        Object? failure;
        NousOAuthAdapter()
            .login(wire, cancellation, (_) async {})
            .then<void>(
              (_) => fail('Unexpected credentials'),
              onError: (Object e) {
                failure = e;
              },
            );
        async.flushMicrotasks();
        if (error == 'cancel') cancellation.cancel();
        async.elapse(const Duration(seconds: 4));
        expect(failure, _failure(kind));
        async.elapse(const Duration(seconds: 2));
        expect(requests, error == 'cancel' ? 1 : 2);
        expect(async.pendingTimers, isEmpty);
      });
    });
  }

  test(
    'refresh sends the token only in its header, rotates or retains it',
    () async {
      final adapter = NousOAuthAdapter();
      var stored = _stored;
      for (final rotate in [true, false]) {
        late http.Request sent;
        final wire = OAuthWire(
          MockClient((request) async {
            sent = request;
            return _json(
              rotate ? _tokens : {'access_token': 'next', 'expires_in': 3600},
            );
          }),
        );
        final before = DateTime.now();
        final result = await adapter.refresh(wire, stored);
        expect(sent.method, 'POST');
        expect(sent.url.toString(), '$_portal/api/oauth/token');
        expect(sent.bodyFields, {
          'grant_type': 'refresh_token',
          'client_id': 'hermes-cli',
        });
        expect(sent.headers['x-nous-refresh-token'], stored.refreshToken);
        expect(sent.headers['authorization'], isNull);
        expect(result.accessToken, rotate ? 'test-access' : 'next');
        expect(result.refreshToken, 'test-refresh');
        expect(result.sessionId, stored.sessionId);
        final issued = result.expiresAt.subtract(const Duration(hours: 1));
        expect(issued.isBefore(before), isFalse);
        expect(issued.isAfter(DateTime.now()), isFalse);
        expect(adapter.inferenceBaseUrl, rotate ? _welcome : _inference);
        stored = result;
      }
    },
  );

  test('only terminal Nous OAuth errors require a new login', () async {
    for (final (status, error) in [
      (400, 'invalid_grant'),
      (401, 'invalid_token'),
      (403, 'access_denied'),
      (400, 'expired_token'),
      (401, 'refresh_token_reused'),
    ]) {
      for (final body in [
        {'error': error},
        {
          'error': {'code': error},
        },
      ]) {
        await expectLater(
          NousOAuthAdapter().refresh(_reply(_json(body, status)), _stored),
          throwsA(_failure(ProviderOAuthFailure.loginRequired)),
        );
      }
    }
    for (final response in [
      for (final status in [408, 429, 500, 503])
        _json({'error': 'invalid_grant'}, status),
      _json({'error': 'challenge'}, 401),
      http.Response('<html>Verify</html>', 401),
      http.Response(
        '{"error":"access_denied"}',
        401,
        headers: {'cf-mitigated': 'challenge'},
      ),
    ]) {
      await expectLater(
        NousOAuthAdapter().refresh(_reply(response), _stored),
        throwsA(_failure(ProviderOAuthFailure.requestRejected)),
      );
    }
    await expectLater(
      KimiOAuthAdapter().refresh(_reply(http.Response('', 401)), _stored),
      throwsA(_failure(ProviderOAuthFailure.loginRequired)),
    );
  });

  test(
    'Nous rejects unsafe headers and expired JWTs without changing the saved URL',
    () async {
      final expired = base64UrlEncode(utf8.encode('{"exp":0}'));
      for (final invalid in [
        {..._tokens, 'access_token': 'line\nbreak'},
        {..._tokens, 'refresh_token': 'line\rbreak'},
        {..._tokens, 'access_token': 'control\u0000char'},
        {..._tokens, 'access_token': 'e30.$expired.test'}..remove('expires_in'),
      ]) {
        final adapter = NousOAuthAdapter();
        adapter.credentials({
          ..._tokens,
          'inference_base_url': '$_welcome/saved',
        });
        await expectLater(
          adapter.refresh(_reply(_json(invalid)), _stored),
          throwsA(_failure(ProviderOAuthFailure.invalidResponse)),
        );
        expect(adapter.inferenceBaseUrl, '$_welcome/saved');
      }
      expect(
        () => NousOAuthAdapter().credentials(
          {..._tokens}..remove('refresh_token'),
          stored: _stored.copyWith(refreshToken: 'line\nbreak'),
        ),
        throwsA(_failure(ProviderOAuthFailure.invalidResponse)),
      );
    },
  );

  test('malformed credentials never publish an inference URL', () async {
    final adapter = NousOAuthAdapter();
    expect(
      () => adapter.credentials({..._tokens}..remove('refresh_token')),
      throwsA(_failure(ProviderOAuthFailure.invalidResponse)),
    );
    for (final body in [
      {..._tokens}..remove('access_token'),
      {..._tokens, 'access_token': ' '},
      {..._tokens, 'error': 'invalid_grant'},
      {..._tokens, 'refresh_token': 123},
      {..._tokens, 'refresh_token': ''},
      {..._tokens}..remove('expires_in'),
      {..._tokens, 'expires_in': 0},
      {..._tokens, 'expires_in': -10},
      {..._tokens, 'expires_in': 'invalid'},
    ]) {
      await expectLater(
        adapter.refresh(_reply(_json(body)), _stored),
        throwsA(_failure(ProviderOAuthFailure.invalidResponse)),
      );
      expect(adapter.inferenceBaseUrl, _inference);
    }
  });

  test(
    'inference URL keeps trusted paths and strips trailing slashes only',
    () {
      for (final url in [_inference, _welcome, '$_welcome/special/v2']) {
        expect(normalizeNousInferenceBaseUrl(url), url);
        expect(normalizeNousInferenceBaseUrl('$url///'), url);
      }
      for (final value in [
        null,
        1,
        '',
        'invalid',
        'http://welcome-api.nousresearch.com/v1',
        'https://user:pass@welcome-api.nousresearch.com/v1',
        'https://@welcome-api.nousresearch.com/v1',
        'https://welcome-api.nousresearch.com:99999/v1',
        'https://welcome-api.nousresearch.com@other.example/v1',
        'https://welcome-api.nousresearch.com.other.example/v1',
        'https://other.example/v1',
        '$_portal/v1',
        '$_welcome?path=other',
        '$_welcome#other',
      ]) {
        expect(
          normalizeNousInferenceBaseUrl(value),
          _inference,
          reason: '$value',
        );
      }
    },
  );

  test(
    'Nous only lists free chat models in the authenticated catalog',
    () async {
      const free = {'prompt': '0', 'completion': '0.000000'};
      const welcome = {'id': 'nous/welcome', 'pricing': free};
      const promo = {
        'id': 'vendor/promo:free',
        'pricing': {
          'prompt': 0,
          'completion': 0.0,
          'input_cache_read': '0',
          'original': {'prompt': '0.01', 'completion': '0.02'},
        },
        'architecture': {
          'output_modalities': ['text'],
        },
        'endpoints': ['/api/v1/chat/completions'],
        'context_length': 8192,
      };
      final rows = await NousOAuthAdapter().models(
        _reply(
          _json({
            'data': [
              welcome,
              {
                'id': 'vendor/promo',
                'pricing': {'prompt': '0.01', 'completion': '0.02'},
              },
              {
                'id': 'misleading:free',
                'pricing': {...free, 'prompt': '1e-8'},
              },
              {
                'id': 'output-billed',
                'pricing': {...free, 'completion': 0.001},
              },
              {
                'id': 'per-request',
                'pricing': {...free, 'request': '0.01'},
              },
              {
                'id': 'subscription',
                'pricing': free,
                'billing_mode': 'subscription',
              },
              {'id': 'no-price:free'},
              {
                'id': 'partial',
                'pricing': {'prompt': 0},
              },
              {
                'id': 'unknown',
                'pricing': {...free, 'completion': 'n/a'},
              },
              {'id': 'unavailable', 'available': false, 'pricing': free},
              {
                'id': 'batch',
                'pricing': free,
                'endpoints': ['/api/v1/batches'],
              },
              {
                'id': 'audio',
                'pricing': free,
                'architecture': {
                  'output_modalities': ['audio'],
                },
              },
              promo,
            ],
          }),
        ),
        _stored,
      );
      expect(rows.map((row) => row['id']), [welcome['id'], promo['id']]);
      expect(rows.last, promo);
    },
  );

  test(
    'model discovery validates the supplied URL before sending a bearer',
    () async {
      final adapter = NousOAuthAdapter();
      final requests = <http.Request>[];
      const rows = [
        {
          'id': 'model',
          'context_window': 1234,
          'pricing': {'prompt': '0', 'completion': '0'},
        },
      ];
      final wire = OAuthWire(
        MockClient((request) async {
          requests.add(request);
          return _json({'data': rows});
        }),
      );
      for (final (url, expected) in [
        ('$_welcome//', _welcome),
        ('https://attacker.example/v1', _inference),
        (null, _inference),
      ]) {
        expect(await adapter.models(wire, _stored, baseUrl: url), rows);
        expect(requests.last.method, 'GET');
        expect(requests.last.url.toString(), '$expected/models');
        expect(requests.last.headers['authorization'], 'Bearer old-access');
        expect(requests.last.headers['x-nous-refresh-token'], isNull);
      }
      expect((await adapter.usage(wire, _stored)).hasData, isFalse);
      expect(requests, hasLength(3));
    },
  );

  test(
    'malformed model catalogs fail without partially replacing the roster',
    () async {
      for (final body in [
        'bad json',
        '[]',
        '{}',
        '{"data":{}}',
        '{"data":[null]}',
        '{"data":[],"error":"invalid_token"}',
        '{"data":[{"id":"ok"},{}]}',
        '{"data":[{"id":" "}]}',
      ]) {
        await expectLater(
          NousOAuthAdapter().models(_reply(http.Response(body, 200)), _stored),
          throwsA(_failure(ProviderOAuthFailure.invalidResponse)),
        );
      }
    },
  );

  test(
    'model discovery only refreshes a rejected bearer, preserving edge challenges',
    () async {
      for (final response in [
        _json({'error': 'challenge'}, 401),
        http.Response('<html>Verify</html>', 401),
        http.Response(
          '{"error":"access_denied"}',
          401,
          headers: {'cf-mitigated': 'challenge'},
        ),
      ]) {
        await expectLater(
          NousOAuthAdapter().models(_reply(response), _stored),
          throwsA(_failure(ProviderOAuthFailure.requestRejected)),
        );
      }
      await expectLater(
        NousOAuthAdapter().models(
          _reply(_json({'error': 'invalid_token'}, 401)),
          _stored,
        ),
        throwsA(_failure(ProviderOAuthFailure.loginRequired)),
      );
    },
  );
}
