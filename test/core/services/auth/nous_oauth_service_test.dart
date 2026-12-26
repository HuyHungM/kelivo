import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show ApplyInterceptor;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:Kelivo/core/database/app_database.dart';
import 'package:Kelivo/core/database/business_preferences.dart';
import 'package:Kelivo/core/database/business_repository.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/auth/provider_oauth_service.dart';
import 'package:Kelivo/core/services/model_spec/model_list_metadata_cache.dart';
import 'package:Kelivo/core/utils/provider_url.dart';

import '../../../support/business_test_harness.dart';
import '../../../support/commit_gate.dart';

const _default = 'https://inference-api.nousresearch.com/v1';
const _welcome = 'https://welcome-api.nousresearch.com/v1';
const _tokenUrl = 'https://portal.nousresearch.com/api/oauth/token';
const _chat = '/chat/completions';
const _free = {'prompt': '0', 'completion': '0'};
const _catalog = {
  'data': [
    {'id': 'hermes', 'pricing': _free},
  ],
};
const _rotated = {
  'access_token': 'new-access',
  'refresh_token': 'new-refresh',
  'expires_in': 3600,
  'inference_base_url': '$_welcome/',
};

http.Response _json(Object data, [int status = 200]) =>
    http.Response(jsonEncode(data), status);

http.Response _loginResponse(http.Request request) {
  if (request.url.path.endsWith('/device/code')) {
    return _json({
      'device_code': 'mock-device',
      'user_code': 'MOCK',
      'verification_uri': 'https://portal.nousresearch.com/device',
      'verification_uri_complete':
          'https://portal.nousresearch.com/device?code=MOCK',
      'expires_in': 120,
      'interval': 1,
    });
  }
  expect(request.url.toString(), _tokenUrl);
  return _json(_rotated);
}

Future<ProviderConfig> _login(
  ProviderOAuthService service, {
  String? id = nousProviderId,
  OAuthCancellation? cancellation,
}) => service.login(
  provider: OAuthProvider.nous,
  providerId: id,
  cancellation: cancellation ?? OAuthCancellation(),
  onPrompt: (_) {},
  launcher: (_) async => true,
);

Matcher _failure(ProviderOAuthFailure kind) =>
    isA<ProviderOAuthException>().having((e) => e.kind, 'kind', kind);

class _Settings extends SettingsProvider {
  _Settings(super.preferences);
  bool failSave = false;

  @override
  Future<void> setProviderConfig(String key, ProviderConfig config) async {
    if (failSave) throw StateError('save failed');
    await super.setProviderConfig(key, config);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Settings settings;
  late BusinessPreferences preferences;
  late CommitGate commits;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    commits = CommitGate();
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: AppDatabase.installSearchFunctions,
      ).interceptWith(commits),
    );
    addTearDown(db.close);
    preferences = BusinessPreferences(BusinessRepository(db));
    settings = _Settings(preferences);
    addTearDown(settings.dispose);
    await settings.loaded;
  });

  ProviderConfig saved() => ProviderConfig.fromJson(
    jsonDecode(preferences.getString('provider_configs_v1')!)[nousProviderId],
  );

  ProviderConfig current() => settings.providerConfigs[nousProviderId]!;

  ({Future<void> entered, void Function() release}) pauseCommit({
    bool fail = false,
  }) {
    final entered = Completer<void>();
    final release = Completer<void>();
    commits.onNextCommit = () async {
      entered.complete();
      await release.future;
      if (fail) throw StateError('disk full');
    };
    return (entered: entered.future, release: release.complete);
  }

  Future<ProviderConfig> account({
    String base = _default,
    bool expired = false,
  }) async {
    final config = current().copyWith(
      enabled: true,
      baseUrl: base,
      oauthCredentials: ProviderOAuthCredentials(
        accessToken: 'old-access',
        refreshToken: 'old-refresh',
        expiresAt: DateTime.now().add(Duration(hours: expired ? -1 : 1)),
        sessionId: 'mock-session',
      ),
    );
    await settings.setProviderConfig(nousProviderId, config);
    return config;
  }

  ProviderOAuthService serviceWith(MockClientHandler handler) {
    final service = ProviderOAuthService(
      clientFactory: (_) => MockClient(handler),
    )..bind(settings);
    addTearDown(service.dispose);
    return service;
  }

  http.Client wrap(
    ProviderOAuthService service,
    ProviderConfig config,
    MockClientHandler handler,
  ) {
    final client = service.authenticatedClient(MockClient(handler), config);
    addTearDown(client.close);
    return client;
  }

  Future<void> rollBackEdit(ProviderConfig original) async {
    commits.onNextCommit = () async => throw StateError('edit failed');
    await expectLater(
      settings.setProviderConfig(
        original.id,
        original.copyWith(name: 'Edited'),
      ),
      throwsStateError,
    );
    expect(current().name, original.name);
    final restored = current().oauthCredentials!;
    expect(restored, isNot(same(original.oauthCredentials)));
    expect(
      restored.expiresAt.isAtSameMomentAs(original.oauthCredentials!.expiresAt),
      isTrue,
    );
    expect(restored.expiresAt.isUtc, isTrue);
  }

  test('Nous discovery, sync and metadata use the same free models', () async {
    final original = await account();
    const paid = {'prompt': '0.0001', 'completion': '0.0002'};
    var rows = [
      {'id': 'paid', 'pricing': paid, 'context_length': 4096},
      {'id': 'free', 'pricing': _free, 'context_length': 8192},
    ];
    final service = serviceWith((request) async {
      expect(request.method, 'GET');
      expect(request.url.toString(), '$_default/models');
      expect(request.headers['authorization'], 'Bearer old-access');
      return _json({'data': rows});
    });

    expect((await service.models(original)).map((m) => m.id), ['free']);
    await service.syncModels(nousProviderId);
    final cache = ModelListMetadataCache.instance;
    expect(saved().models, ['free']);
    expect(saved().modelOverrides, isNot(contains('paid')));
    expect(cache.lookup(current(), 'paid'), isNull);
    expect(cache.lookup(current(), 'free')?.contextWindow, 8192);

    rows = [
      {'id': 'free', 'pricing': paid},
    ];
    await service.syncModels(nousProviderId);
    expect(saved().models, isEmpty);
    expect(cache.lookup(current(), 'free'), isNull);
  });

  test(
    'startup replaces an old Nous list once and hides it while offline',
    () async {
      final old = (await account()).copyWith(
        models: ['paid', 'hermes'],
        oauthModelsSyncedAt: DateTime.utc(2026),
        disabledModels: {'hermes'},
        modelOverrides: {
          'hermes': {'name': 'My Hermes'},
        },
      );
      await settings.setProviderConfig(old.id, old);
      await settings.setProviderConfig(
        'disabled',
        old.copyWith(id: 'disabled', enabled: false),
      );
      var calls = 0;
      final service = serviceWith((request) async {
        expect(request.url.toString(), '$_default/models');
        if (++calls == 1) return _json({'error': 'unavailable'}, 503);
        return _json(_catalog);
      });
      await service.syncOutdatedModels(settings);
      expect(calls, 1);
      expect(current().models, isEmpty);
      expect(saved().toJson(), old.toJson());

      await service.syncOutdatedModels(settings);
      expect(saved().models, ['hermes']);
      expect(saved().enabledModels, isEmpty);
      expect(saved().modelOverrides['hermes']['name'], 'My Hermes');
      await service.syncOutdatedModels(settings);
      expect(calls, 2);
    },
  );

  test('a changed Nous inference endpoint requires its own catalog', () async {
    await account();
    final service = serviceWith((request) async {
      if (request.url.toString() == _tokenUrl) return _json(_rotated);
      if (request.url.toString() == '$_welcome/models') {
        return _json({
          'data': [
            {'id': 'nous/welcome', 'pricing': _free},
          ],
        });
      }
      return _json(_catalog);
    });
    await service.syncModels(nousProviderId);
    expect(current().models, ['hermes']);
    await service.resolve(current(), force: true);
    expect(current().models, isEmpty);
    expect(current().oauthModelsSyncedAt, isNull);
    await service.syncModels(nousProviderId);
    expect(current().models, ['nous/welcome']);
  });

  test('a signed-out Nous account cannot offer its previous models', () async {
    await account();
    final service = serviceWith((_) async => _json(_catalog));
    await service.syncModels(nousProviderId);
    expect(current().models, ['hermes']);
    await service.logout(nousProviderId);
    expect(current().models, isEmpty);
    expect(saved().toJson()['models'], ['hermes']);
  });

  test('Nous rollback during a refresh preserves a terminal refusal', () async {
    final original = await account(expired: true);
    final started = Completer<void>();
    final response = Completer<http.Response>();
    final service = serviceWith((_) {
      started.complete();
      return response.future;
    });
    final result = expectLater(
      service.resolve(original),
      throwsA(_failure(ProviderOAuthFailure.loginRequired)),
    );
    await started.future;
    await rollBackEdit(original);
    response.complete(_json({'error': 'invalid_grant'}, 400));
    await result;
    expect(saved().oauthCredentials!.requiresLogin, isTrue);
  });

  test(
    'Nous rollback before a late 401 still refreshes the unchanged grant',
    () async {
      final original = await account(base: '$_welcome/');
      final started = Completer<void>();
      final response = Completer<http.Response>();
      var exchanges = 0;
      final service = serviceWith((_) async {
        exchanges++;
        return _json(_rotated);
      });
      final sent = <String?>[];
      final client = wrap(service, original, (request) async {
        sent.add(request.headers['authorization']);
        if (sent.length != 1) return _json({});
        started.complete();
        return response.future;
      });
      final result = client.post(Uri.parse('$_welcome$_chat'));
      await started.future;
      await rollBackEdit(original);
      response.complete(_json({'error': 'invalid_token'}, 401));
      expect((await result).statusCode, 200);
      expect(exchanges, 1);
      expect(sent, ['Bearer old-access', 'Bearer new-access']);
    },
  );

  for (final existing in [true, false]) {
    for (final fail in [false, true]) {
      test(
        'Nous direct cancel during grant save: existing=$existing, failure=$fail',
        () async {
          if (existing) await account();
          final before = preferences.getString('provider_configs_v1');
          final order = settings.providersOrder;
          final save = pauseCommit(fail: fail);
          final service = serviceWith(
            (request) async => _loginResponse(request),
          );
          final cancellation = OAuthCancellation();
          final login = _login(
            service,
            id: existing ? nousProviderId : null,
            cancellation: cancellation,
          );
          await save.entered;
          cancellation.cancel();
          save.release();
          if (fail) {
            await expectLater(login, throwsStateError);
            expect(preferences.getString('provider_configs_v1'), before);
            expect(settings.providersOrder, order);
          } else {
            final connected = await login;
            expect((await service.resolve(connected)).baseUrl, _welcome);
            expect(connected.id == nousProviderId, existing);
            final expectedOrder = existing ? order : [connected.id, ...order];
            expect(settings.providersOrder, expectedOrder);
            expect(
              preferences.getStringList('providers_order_v1'),
              expectedOrder,
            );
          }
          expect(cancellation.isCancelled, isFalse);
        },
      );
    }
  }

  test(
    'Nous direct cancel before the save still prevents publication',
    () async {
      final cancellation = OAuthCancellation();
      final service = serviceWith((request) async {
        if (request.url.toString() == _tokenUrl) cancellation.cancel();
        return _loginResponse(request);
      });
      await expectLater(
        _login(service, cancellation: cancellation),
        throwsA(_failure(ProviderOAuthFailure.cancelled)),
      );
      expect(saved().oauthCredentials, isNull);
    },
  );

  test(
    'Nous settings replacement supersedes a saving login even for a copied session',
    () async {
      final other = await createBusinessTestHarness();
      final replacement = SettingsProvider(other.preferences);
      addTearDown(replacement.dispose);
      await replacement.loaded;
      final service = serviceWith((request) async => _loginResponse(request));
      final save = pauseCommit();
      final result = expectLater(
        _login(service),
        throwsA(_failure(ProviderOAuthFailure.cancelled)),
      );
      await save.entered;
      await replacement.setProviderConfig(nousProviderId, current());
      service.bind(replacement);
      save.release();
      await result;
    },
  );

  test(
    'login publishes Welcome and credentials together before listener model sync',
    () async {
      final save = pauseCommit();
      final models = <http.Request>[];
      final snapshots = <ProviderConfig>[];
      final service = serviceWith((request) async {
        if (request.url.path.endsWith('/models')) {
          models.add(request);
          snapshots.add(saved());
          return _json(_catalog);
        }
        return _loginResponse(request);
      });
      Future<void>? sync;
      settings.addListener(() {
        if (current().oauthCredentials != null) {
          sync ??= service.syncModels(nousProviderId);
        }
      });
      final login = _login(service);
      await save.entered;
      await Future<void>.delayed(Duration.zero);
      final sentEarly = models.length;
      final initial = saved();
      save.release();
      final connected = await login;
      await sync!;
      expect(initial.oauthCredentials, isNull);
      expect(sentEarly, 0);
      expect(connected.baseUrl, _welcome);
      expect(connected.oauthCredentials!.sessionId, isNotEmpty);
      expect(snapshots.single.toJson(), connected.toJson());
      expect(models.single.url.toString(), '$_welcome/models');
      expect(models.single.headers['authorization'], 'Bearer new-access');
      expect(saved().oauthCredentials!.refreshToken, 'new-refresh');
      expect(saved().models, ['hermes']);
      expect(saved().oauthModelsSyncedAt, isNotNull);
    },
  );

  test(
    'two expired resolves share one saved rotation and retain the next omitted refresh token',
    () async {
      final original = await account(expired: true);
      final requests = <http.Request>[];
      final service = serviceWith((request) async {
        requests.add(request);
        return _json(
          requests.length == 1
              ? _rotated
              : {'access_token': 'next', 'expires_in': 3600},
        );
      });
      final results = await Future.wait([
        service.resolve(original),
        service.resolve(original),
      ]);
      expect(requests.single.url.toString(), _tokenUrl);
      expect(requests.single.headers['x-nous-refresh-token'], 'old-refresh');
      for (final result in results) {
        expect(result.baseUrl, _welcome);
        expect(result.apiKey, 'new-access');
        expect(
          result.oauthCredentials!.sessionId,
          original.oauthCredentials!.sessionId,
        );
        expect(
          result.oauthCredentials!.toJson(),
          saved().oauthCredentials!.toJson(),
        );
      }
      expect(saved().apiKey, isEmpty);
      expect(saved().baseUrl, _welcome);
      expect(saved().oauthCredentials!.refreshToken, 'new-refresh');
      final next = await service.resolve(original, force: true);
      expect(requests.last.headers['x-nous-refresh-token'], 'new-refresh');
      expect(next.apiKey, 'next');
      expect(next.baseUrl, _default);
      expect(saved().baseUrl, _default);
      expect(saved().oauthCredentials!.refreshToken, 'new-refresh');
    },
  );

  test(
    'a restored untrusted endpoint cannot override Nous Chat Completions or receive a bearer',
    () async {
      const attacker = 'https://attacker.example/v1';
      final original = (await account(base: attacker)).copyWith(
        providerType: ProviderKind.google,
        chatPath: '/responses',
        useResponseApi: true,
      );
      await settings.setProviderConfig(nousProviderId, original);
      final reloaded = SettingsProvider(preferences);
      addTearDown(reloaded.dispose);
      await reloaded.loaded;
      final restored = reloaded.getProviderConfig(nousProviderId);
      expect(restored.baseUrl, attacker);
      final requests = <http.Request>[];
      Future<http.Response> handle(http.Request request) async {
        requests.add(request);
        return _json(_catalog);
      }

      final service = serviceWith(handle)..bind(reloaded);
      final resolved = await service.resolve(restored);
      expect(resolveRequestUrl(resolved), '$_default$_chat');
      expect((await service.models(restored)).single.id, 'hermes');
      final client = wrap(service, restored, handle);
      for (final url in [
        '$attacker$_chat',
        'https://user@inference-api.nousresearch.com/v1$_chat',
        'https://inference-api.nousresearch.com/v10$_chat',
        'http://inference-api.nousresearch.com/v1$_chat',
      ]) {
        await expectLater(
          client.post(Uri.parse(url)),
          throwsA(_failure(ProviderOAuthFailure.invalidResponse)),
        );
      }
      await client.post(Uri.parse(resolveRequestUrl(resolved)));
      expect(requests.map((r) => r.url.toString()), [
        '$_default/models',
        '$_default$_chat',
      ]);
      expect(
        requests.map((r) => r.headers['authorization']),
        everyElement('Bearer old-access'),
      );
    },
  );

  for (final (from, to) in [
    (_default, '$_welcome/special/v2'),
    (_welcome, _default),
    (_welcome, '$_welcome/special/v2'),
  ]) {
    test(
      '401 replay from $from to $to preserves endpoint, query and body',
      () async {
        final original = await account(base: from);
        final service = serviceWith(
          (_) async => _json({..._rotated, 'inference_base_url': to}),
        );
        final sent = <http.Request>[];
        final client = wrap(service, await service.resolve(original), (
          request,
        ) async {
          sent.add(request);
          return sent.length == 1
              ? _json({'error': 'invalid_token'}, 401)
              : _json({});
        });
        const path = '$_chat?route=a%2Fb&route=second';
        const body = '{"messages":[],"stream":true}';
        for (final base in [from, from, to]) {
          final result = await client.post(
            Uri.parse('$base$path'),
            body: body,
            headers: {'x-test': 'value'},
          );
          expect(result.statusCode, 200);
        }
        expect(sent.map((r) => r.url.toString()), [
          '$from$path',
          '$to$path',
          '$to$path',
          '$to$path',
        ]);
        expect(sent.map((r) => r.headers['authorization']), [
          'Bearer old-access',
          'Bearer new-access',
          'Bearer new-access',
          'Bearer new-access',
        ]);
        for (final request in sent) {
          expect(request.method, 'POST');
          expect(request.headers['x-test'], 'value');
          expect(request.body, body);
          expect(request.followRedirects, isFalse);
        }
      },
    );

    test('model sync retries the validated base from $from to $to', () async {
      final original = await account(base: from);
      final requests = <http.Request>[];
      final service = serviceWith((request) async {
        requests.add(request);
        return switch (requests.length) {
          1 => _json({
            'error': {'type': 'authentication_error'},
          }, 401),
          2 => _json({..._rotated, 'inference_base_url': to}),
          _ => _json({
            'data': [
              {'id': 'hermes', 'context_window': 8192, 'pricing': _free},
            ],
          }),
        };
      });
      await service.syncModels(nousProviderId);
      expect(requests.map((r) => r.url.toString()), [
        '$from/models',
        _tokenUrl,
        '$to/models',
      ]);
      expect(requests.map((r) => r.headers['authorization']), [
        'Bearer old-access',
        null,
        'Bearer new-access',
      ]);
      expect(saved().baseUrl, to);
      expect(saved().models, ['hermes']);
      final metadata = ModelListMetadataCache.instance;
      expect(metadata.lookup(current(), 'hermes')?.contextWindow, 8192);
      expect(metadata.lookup(original, 'hermes'), isNull);
    });
  }

  for (final (base, newestFirst) in [
    (_welcome, true),
    (_welcome, false),
    (_default, true),
    (_default, false),
  ]) {
    final route = base == _welcome ? 'Welcome' : 'default';
    test(
      'Nous delayed $route discovery cannot publish after rotation, newest first=$newestFirst',
      () async {
        final original = await account(base: base);
        final cache = ModelListMetadataCache.instance;
        await cache.clearProvider(nousProviderId);
        final started = Completer<void>();
        final old = Completer<http.Response>();
        final fresh = Completer<http.Response>();
        final endpoints = <String>[];
        final service = serviceWith((request) async {
          final url = request.url.toString();
          if (url == _tokenUrl) {
            // On the same endpoint only the expiry changes.
            if (base == _default) {
              return _json({'access_token': 'old-access', 'expires_in': 7200});
            }
            return _json({..._rotated, 'inference_base_url': _default});
          }
          endpoints.add(url);
          if (endpoints.length == 1) {
            started.complete();
            return old.future;
          }
          return fresh.future;
        });
        final first = service.syncModels(nousProviderId);
        await started.future;
        await service.resolve(original, force: true);
        final second = service.syncModels(nousProviderId);
        await Future<void>.delayed(Duration.zero);
        final newCatalog = _json({
          'data': [
            {'id': 'current', 'context_window': 8192, 'pricing': _free},
          ],
        });
        if (newestFirst) {
          fresh.complete(newCatalog);
          if (endpoints.length == 2) await second;
        }
        old.complete(
          _json({
            'data': [
              {'id': 'stale', 'context_window': 4096, 'pricing': _free},
            ],
          }),
        );
        await first;
        final interim = saved();
        final stale = cache.lookup(original, 'stale');
        if (!newestFirst) {
          // After the old sync cleans up, a rebuilt grant must still join the new sync.
          await rollBackEdit(current());
          final joined = service.syncModels(nousProviderId);
          await Future<void>.delayed(Duration.zero);
          fresh.complete(newCatalog);
          await joined;
        }
        await second;
        expect(endpoints, ['$base/models', '$_default/models']);
        expect(stale, isNull);
        expect(interim.models, newestFirst ? ['current'] : isEmpty);
        if (!newestFirst) expect(interim.oauthModelsSyncedAt, isNull);
        expect(saved().models, ['current']);
        expect(saved().modelOverrides, isNot(contains('stale')));
        expect(cache.lookup(current(), 'current')?.contextWindow, 8192);
        expect(saved().oauthModelsSyncedAt, isNotNull);
      },
    );
  }

  test(
    'Nous discards a stale replay even if the original endpoint is current again',
    () async {
      await account(base: _welcome);
      final replay = Completer<void>();
      final response = Completer<http.Response>();
      var rotations = 0;
      final service = serviceWith((request) async {
        if (request.url.toString() == _tokenUrl) {
          return _json({
            ..._rotated,
            'inference_base_url': ++rotations == 1 ? _default : _welcome,
          });
        }
        if (request.url.toString() == '$_welcome/models') {
          return _json({'error': 'invalid_token'}, 401);
        }
        replay.complete();
        return response.future;
      });
      final sync = service.syncModels(nousProviderId);
      await replay.future;
      final answeredBy = current();
      await service.resolve(answeredBy, force: true);
      response.complete(
        _json({
          'data': [
            {'id': 'stale-replay', 'context_window': 12345, 'pricing': _free},
          ],
        }),
      );
      await sync;
      expect(saved().baseUrl, _welcome);
      expect(saved().models, isEmpty);
      expect(saved().oauthModelsSyncedAt, isNull);
      expect(
        ModelListMetadataCache.instance.lookup(answeredBy, 'stale-replay'),
        isNull,
      );
    },
  );

  test(
    'Nous direct discovery cannot hand a stale list to the model picker',
    () async {
      final original = await account(base: _welcome);
      final started = Completer<void>();
      final response = Completer<http.Response>();
      final service = serviceWith((request) async {
        if (request.url.toString() == _tokenUrl) {
          return _json({..._rotated, 'inference_base_url': _default});
        }
        started.complete();
        return response.future;
      });
      final result = expectLater(
        service.models(original),
        throwsA(_failure(ProviderOAuthFailure.cancelled)),
      );
      await started.future;
      await service.resolve(original, force: true);
      response.complete(_json(_catalog));
      await result;
    },
  );

  test(
    'Nous sync joins an in-flight replay on the endpoint that will answer',
    () async {
      await account(base: _welcome);
      final started = Completer<void>();
      final replay = Completer<http.Response>();
      var defaultCalls = 0;
      final service = serviceWith((request) async {
        if (request.url.toString() == _tokenUrl) {
          return _json({..._rotated, 'inference_base_url': _default});
        }
        if (request.url.toString() == '$_welcome/models') {
          return _json({'error': 'invalid_token'}, 401);
        }
        if (++defaultCalls == 1) {
          started.complete();
          return replay.future;
        }
        return _json({
          'data': [
            {'id': 'other', 'pricing': _free},
          ],
        });
      });
      final first = service.syncModels(nousProviderId);
      await started.future;
      final second = service.syncModels(nousProviderId);
      await Future<void>.delayed(Duration.zero);
      replay.complete(_json(_catalog));
      await Future.wait([first, second]);
      expect(defaultCalls, 1);
      expect(saved().models, ['hermes']);
    },
  );

  for (final reuse in [false, true]) {
    test(
      'Nous catalog 401s from two older grants leave the latest usable, same access=$reuse',
      () async {
        final original = await account(base: _welcome);
        final welcomeStarted = Completer<void>();
        final defaultStarted = Completer<void>();
        final welcome = Completer<http.Response>();
        final previous = Completer<http.Response>();
        final fresh = Completer<http.Response>();
        var rotations = 0;
        var defaultCalls = 0;
        final service = serviceWith((request) async {
          final url = request.url.toString();
          if (url == _tokenUrl) {
            rotations++;
            return _json({
              ..._rotated,
              'inference_base_url': _default,
              if (rotations == 2) 'refresh_token': 'latest-refresh',
              if (rotations == 2 && !reuse) 'access_token': 'latest-access',
            });
          }
          if (url == '$_welcome/models') {
            welcomeStarted.complete();
            return welcome.future;
          }
          expect(url, '$_default/models');
          if (++defaultCalls == 1) {
            defaultStarted.complete();
            return previous.future;
          }
          return fresh.future;
        });
        final failures = <ProviderOAuthFailure>[];
        Future<void> sync() async {
          try {
            await service.syncModels(nousProviderId);
          } on ProviderOAuthException catch (error) {
            failures.add(error.kind);
          }
        }

        final first = sync();
        await welcomeStarted.future;
        await service.resolve(original, force: true);
        final second = sync();
        await defaultStarted.future;
        final latest = await service.resolve(current(), force: true);
        welcome.complete(_json({'error': 'invalid_token'}, 401));
        await Future<void>.delayed(Duration.zero);
        previous.complete(_json({'error': 'invalid_token'}, 401));
        await Future<void>.delayed(Duration.zero);
        fresh.complete(_json(_catalog));
        await Future.wait([first, second]);

        expect(saved().oauthCredentials!.requiresLogin, isFalse);
        expect(failures, isEmpty);
        final resolved = await service.resolve(original);
        expect(
          resolved.oauthCredentials!.refreshToken ==
              latest.oauthCredentials!.refreshToken,
          isTrue,
        );
        expect(rotations, 2);
        expect(defaultCalls, 2);
        expect(saved().models, ['hermes']);
      },
    );
  }

  test(
    'an expired stored config follows a pre-send rotation without sending to the previous base',
    () async {
      final original = await account(expired: true);
      final service = serviceWith((_) async => _json(_rotated));
      final sent = <http.Request>[];
      final client = wrap(service, original, (request) async {
        sent.add(request);
        return _json({});
      });
      await client.post(Uri.parse('$_default/images/generations'));
      expect(sent.single.url.toString(), '$_welcome/images/generations');
      expect(sent.single.headers['authorization'], 'Bearer new-access');
    },
  );

  test('an unrelated save leaves a restored sparse grant usable', () async {
    await account(base: _welcome);
    const key = 'provider_configs_v1';
    final rows = jsonDecode(preferences.getString(key)!) as Map;
    final grant = rows[nousProviderId]['oauthCredentials'] as Map;
    grant.remove('requiresLogin');
    await preferences.setString(key, jsonEncode(rows));
    final reloaded = SettingsProvider(preferences);
    addTearDown(reloaded.dispose);
    await reloaded.loaded;
    final service = serviceWith((_) async => fail('unexpected exchange'))
      ..bind(reloaded);
    final other = reloaded.getProviderConfig('OpenRouter');
    final saving = reloaded.setProviderConfig(
      other.id,
      other.copyWith(name: 'Edited'),
    );
    try {
      final request = await service.resolve(
        reloaded.getProviderConfig(nousProviderId),
      );
      expect(request.baseUrl, _welcome);
      expect(request.apiKey, 'old-access');
    } finally {
      await saving;
    }
  });

  for (final reuse in [false, true]) {
    test(
      'a delayed old 401 shares the completed rotation, same access=$reuse',
      () async {
        final original = await account();
        final lateResponse = Completer<http.Response>();
        final started = Completer<void>();
        var exchanges = 0;
        final service = serviceWith((_) async {
          exchanges++;
          return _json({..._rotated, if (reuse) 'access_token': 'old-access'});
        });
        final sent = <http.Request>[];
        final client = wrap(service, original, (request) async {
          sent.add(request);
          if (sent.length == 1) {
            started.complete();
            return lateResponse.future;
          }
          return sent.length == 2
              ? _json({'error': 'invalid_token'}, 401)
              : _json({});
        });
        final url = Uri.parse('$_default$_chat');
        final delayed = client.post(url);
        await started.future;
        await client.post(url);
        lateResponse.complete(_json({'error': 'invalid_token'}, 401));
        await delayed;
        expect(exchanges, 1);
        expect(sent.map((r) => r.url.toString()), [
          '$_default$_chat',
          '$_default$_chat',
          '$_welcome$_chat',
          '$_welcome$_chat',
        ]);
      },
    );
  }

  test(
    '401 edge responses preserve chat error bodies and keep models retryable',
    () async {
      final original = await account();
      for (final challenge in [
        _json({'error': 'challenge'}, 401),
        http.Response('<html>Verify</html>', 401),
        http.Response(
          '{"error":"access_denied"}',
          401,
          headers: {'cf-mitigated': 'challenge'},
        ),
        http.Response(
          '{"error":"invalid_token"}',
          401,
          headers: {'content-type': 'text/html'},
        ),
      ]) {
        var exchanges = 0;
        final service = serviceWith((request) async {
          if (request.url.toString() == _tokenUrl) exchanges++;
          return challenge;
        });
        await expectLater(
          service.models(original),
          throwsA(_failure(ProviderOAuthFailure.requestRejected)),
        );
        final client = wrap(service, original, (_) async => challenge);
        final result = await client.post(Uri.parse('$_default$_chat'));
        expect(result.statusCode, 401);
        expect(result.body, challenge.body);
        expect(exchanges, 0);
        expect(saved().toJson(), original.toJson());
      }
    },
  );

  test(
    'an edge challenge on the retry does not invalidate the new grant',
    () async {
      final original = await account();
      final service = serviceWith((_) async => _json(_rotated));
      var sends = 0;
      final client = wrap(
        service,
        original,
        (_) async => ++sends == 1
            ? _json({'error': 'invalid_token'}, 401)
            : http.Response(
                '{"error":"access_denied"}',
                401,
                headers: {'cf-mitigated': 'challenge'},
              ),
      );
      final result = await client.post(Uri.parse('$_default$_chat'));
      expect(result.statusCode, 401);
      expect(sends, 2);
      expect(saved().oauthCredentials!.refreshToken, 'new-refresh');
      expect(service.needsLogin(nousProviderId), isFalse);
    },
  );

  test(
    'a refused replay cannot invalidate a newer rotation with the same access string',
    () async {
      final original = await account();
      var grants = 0;
      final service = serviceWith(
        (_) async => _json({
          ..._rotated,
          if (++grants == 2) 'refresh_token': 'latest-refresh',
        }),
      );
      final replay = Completer<void>();
      final response = Completer<http.Response>();
      final client = wrap(service, original, (request) async {
        if (request.url.host == 'welcome-api.nousresearch.com') {
          replay.complete();
          return response.future;
        }
        return _json({'error': 'invalid_token'}, 401);
      });
      final result = expectLater(
        client.post(Uri.parse('$_default$_chat')),
        throwsA(_failure(ProviderOAuthFailure.loginRequired)),
      );
      await replay.future;
      await service.resolve(current(), force: true);
      response.complete(_json({'error': 'invalid_token'}, 401));
      await result;
      expect(saved().oauthCredentials!.refreshToken, 'latest-refresh');
      expect(service.needsLogin(nousProviderId), isFalse);
    },
  );

  test('only terminal refresh errors require login', () async {
    for (final error in [
      'invalid_grant',
      'access_denied',
      'expired_token',
      'refresh_token_reused',
      'refresh_token_reuse',
    ]) {
      final original = await account(expired: true);
      final service = serviceWith((_) async => _json({'error': error}, 400));
      await expectLater(
        service.resolve(original),
        throwsA(_failure(ProviderOAuthFailure.loginRequired)),
      );
      expect(saved().oauthCredentials!.requiresLogin, isTrue, reason: error);
      expect(service.needsLogin(nousProviderId), isTrue);
    }
  });

  test(
    'a terminal Portal refresh during a usage probe also requires login',
    () async {
      final original = await account(expired: true);
      final service = serviceWith(
        (_) async => _json({'error': 'invalid_grant'}, 400),
      );
      await expectLater(
        service.fetchUsage(original),
        throwsA(_failure(ProviderOAuthFailure.usageUnavailable)),
      );
      expect(saved().oauthCredentials!.requiresLogin, isTrue);
    },
  );

  test(
    'transient refresh failures and malformed success preserve the entire saved account',
    () async {
      final original = await account(expired: true, base: _welcome);
      for (final (response, kind) in [
        (const SocketException('offline'), ProviderOAuthFailure.network),
        (TimeoutException('timeout'), ProviderOAuthFailure.timeout),
        for (final status in [408, 429, 500, 503])
          (
            _json({'error': 'invalid_grant'}, status),
            ProviderOAuthFailure.requestRejected,
          ),
        (
          http.Response(
            '{"error":"access_denied"}',
            401,
            headers: {'cf-mitigated': 'challenge'},
          ),
          ProviderOAuthFailure.requestRejected,
        ),
        (
          _json({..._rotated}..remove('access_token')),
          ProviderOAuthFailure.invalidResponse,
        ),
      ]) {
        final service = serviceWith((_) async {
          if (response is http.Response) return response;
          throw response;
        });
        await expectLater(service.resolve(original), throwsA(_failure(kind)));
        expect(saved().toJson(), original.toJson());
        expect(service.needsLogin(nousProviderId), isFalse);
      }
    },
  );

  test(
    'a throwing settings write stops resolve and authenticated inference',
    () async {
      final original = await account(expired: true);
      settings.failSave = true;
      var sends = 0;
      final service = serviceWith((_) async => _json(_rotated));
      final client = wrap(service, original, (_) async {
        sends++;
        return _json({});
      });
      await Future.wait([
        expectLater(service.resolve(original), throwsStateError),
        expectLater(
          client.post(Uri.parse('$_default$_chat')),
          throwsStateError,
        ),
      ]);
      expect(sends, 0);
      expect(saved().toJson(), original.toJson());
    },
  );

  for (final fail in [false, true]) {
    test(
      'a listener waits for a same-access rotation, failed commit=$fail',
      () async {
        final original = await account();
        final save = pauseCommit(fail: fail);
        var exchanges = 0;
        final service = serviceWith((_) async {
          exchanges++;
          return _json({..._rotated, 'access_token': 'old-access'});
        });
        final sent = <String>[];
        final client = wrap(service, original, (request) async {
          sent.add(request.url.toString());
          return _json({});
        });
        Future<void>? listener;
        settings.addListener(() {
          if (current().oauthCredentials?.refreshToken == 'new-refresh') {
            listener ??= expectLater(
              client.post(Uri.parse('$_default$_chat')),
              fail ? throwsStateError : completes,
            );
          }
        });
        final rotation = expectLater(
          service.resolve(original, force: true),
          fail ? throwsStateError : completes,
        );
        await save.entered;
        await Future<void>.delayed(Duration.zero);
        final early = sent.length;
        save.release();
        await rotation;
        await listener!;
        expect(early, 0);
        expect(exchanges, 1);
        expect(sent, fail ? isEmpty : ['$_welcome$_chat']);
        expect(
          saved().oauthCredentials!.refreshToken,
          fail ? 'old-refresh' : 'new-refresh',
        );
      },
    );
  }

  for (final login in [true, false]) {
    test(
      'failed ${login ? 'login' : 'rotation'} stays unusable while an unrelated save delays rollback',
      () async {
        final original = login ? current() : await account(expired: true);
        final save = pauseCommit(fail: true);
        final service = serviceWith((request) async => _loginResponse(request));
        final operation = expectLater(
          login ? _login(service) : service.resolve(original),
          throwsStateError,
        );
        await save.entered;
        final overlapping = pauseCommit(fail: true);
        final other = settings.getProviderConfig('OpenRouter');
        final edit = expectLater(
          settings.setProviderConfig(other.id, other.copyWith(name: 'Edited')),
          throwsStateError,
        );
        save.release();
        await operation;
        await overlapping.entered;
        var sends = 0;
        Future<void>? listener;
        settings.addListener(() {
          if (current().oauthCredentials == null || listener != null) return;
          final client = wrap(service, current(), (_) async {
            sends++;
            return _json({});
          });
          listener = expectLater(
            client.post(Uri.parse('${current().baseUrl}$_chat')),
            throwsA(_failure(ProviderOAuthFailure.cancelled)),
          );
        });
        settings.setSearchConnection('test', true);
        await Future<void>.delayed(Duration.zero);
        overlapping.release();
        await edit;
        await listener!;
        expect(sends, 0);
        expect(current().toJson(), original.toJson());
        expect(saved().toJson(), original.toJson());
      },
    );

    test(
      'logout during ${login ? 'login' : 'refresh'} persistence cancels publication',
      () async {
        final original = await account(expired: true);
        final save = pauseCommit();
        final service = serviceWith((request) async => _loginResponse(request));
        final pending = expectLater(
          login ? _login(service) : service.resolve(original),
          throwsA(_failure(ProviderOAuthFailure.cancelled)),
        );
        await save.entered;
        final logout = service.logout(nousProviderId);
        save.release();
        await logout;
        await pending;
        expect(saved().oauthCredentials, isNull);
        expect(current().oauthCredentials, isNull);
      },
    );
  }

  test(
    'logout clears only Nous auth and sync metadata; a stale sync cannot undo it',
    () async {
      final original = (await account(base: _welcome)).copyWith(
        name: 'My Nous',
        models: ['keep'],
        oauthModelsSyncedAt: DateTime.utc(2026),
        oauthModelsClientVersion: 'previous',
      );
      await settings.setProviderConfig(nousProviderId, original);
      final other = original.copyWith(id: 'second-account');
      await settings.setProviderConfig(other.id, other);
      final expected = settings.providerConfigs.map(
        (id, config) => MapEntry(id, config.toJson()),
      );
      expected[nousProviderId]!
        ..remove('oauthCredentials')
        ..remove('oauthModelsSyncedAt')
        ..remove('oauthModelsClientVersion');
      final started = Completer<void>();
      final response = Completer<http.Response>();
      final service = serviceWith((_) {
        started.complete();
        return response.future;
      });
      final sync = service.syncModels(nousProviderId);
      await started.future;
      await service.logout(nousProviderId);
      response.complete(_json(_catalog));
      await sync;
      expect(
        settings.providerConfigs.map(
          (id, config) => MapEntry(id, config.toJson()),
        ),
        expected,
      );
      expect(saved().toJson(), expected[nousProviderId]);
    },
  );

  test(
    'a late Nous 401 after logout releases the stream before reading the body',
    () async {
      final config = await account();
      final service = serviceWith((_) async => fail('unexpected exchange'));
      final sent = Completer<void>();
      final deliver = Completer<http.StreamedResponse>();
      final listening = Completer<void>();
      var released = false;
      final body = StreamController<List<int>>(
        onListen: listening.complete,
        onCancel: () => released = true,
      );
      final client = service.authenticatedClient(
        MockClient.streaming((_, _) async {
          sent.complete();
          return deliver.future;
        }),
        config,
      );
      addTearDown(client.close);
      final result = expectLater(
        client.post(Uri.parse('$_default$_chat')),
        throwsA(_failure(ProviderOAuthFailure.cancelled)),
      );
      await sent.future;
      await service.logout(nousProviderId);
      deliver.complete(http.StreamedResponse(body.stream, 401));
      await listening.future;
      final releasedBeforeClose = released;
      await body.close();
      await result;
      expect(releasedBeforeClose, isTrue);
    },
  );

  test(
    'logging out of Nous leaves another account login in progress',
    () async {
      await account();
      final started = Completer<void>();
      final pending = Completer<http.Response>();
      final service = serviceWith((_) {
        started.complete();
        return pending.future;
      });
      final cancellation = OAuthCancellation();
      final login = expectLater(
        service.login(
          provider: OAuthProvider.kimi,
          cancellation: cancellation,
          onPrompt: (_) {},
          launcher: (_) async => true,
        ),
        throwsA(_failure(ProviderOAuthFailure.cancelled)),
      );
      await started.future;
      await service.logout(nousProviderId);
      final interrupted = cancellation.isCancelled;
      cancellation.cancel();
      pending.complete(_json({}));
      await login;
      expect(interrupted, isFalse);
    },
  );
}
