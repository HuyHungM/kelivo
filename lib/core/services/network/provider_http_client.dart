import 'package:dio/dio.dart' show CancelToken;
import 'package:http/http.dart' as http;

import '../../providers/settings_provider.dart';
import '../api/opencode_android_transport.dart';
import '../api/opencode_free.dart';
import 'dio_http_client.dart';
import 'opencode_free_client.dart';

export 'dio_http_client.dart' show HttpLogMode;

/// HTTP client for requests to [config]'s endpoint, routed through the
/// provider's proxy when one is configured.
http.Client providerHttpClient(
  ProviderConfig config, {
  CancelToken? cancelToken,
  Duration? timeout,
  HttpLogMode logMode = HttpLogMode.standard,
  void Function(http.BaseRequest)? onRequestDispatched,
  void Function(int attempt, Duration delay)? onOpenCodeRetry,
}) {
  config.checkAuthentication();
  final openCode = isOpenCodeFreeProvider(config);
  final host = (config.proxyHost ?? '').trim();
  final port = (config.proxyPort ?? '').trim();
  NetworkProxyConfig? proxy;
  if (config.proxyEnabled == true) {
    if (openCode && (host.isEmpty || port.isEmpty)) {
      throw const FormatException(
        'OpenCode Android proxy host and port are required',
      );
    }
    if (host.isNotEmpty && port.isNotEmpty) {
      final parsedPort = openCode
          ? int.parse(port)
          : int.tryParse(port) ?? 8080;
      if (openCode && parsedPort <= 0) {
        throw FormatException(
          'OpenCode Android proxy port must be positive',
          port,
        );
      }
      final rawUser = config.proxyUsername;
      final rawPass = config.proxyPassword;
      final user = openCode ? rawUser : (rawUser ?? '').trim();
      final pass = openCode ? rawPass : (rawPass ?? '').trim();
      proxy = NetworkProxyConfig(
        enabled: true,
        type: ProviderConfig.resolveProxyType(config.proxyType),
        host: host,
        port: parsedPort,
        username: user == null || user.isEmpty ? null : user,
        password: pass == null || pass.isEmpty ? null : pass,
      );
    }
  }
  final fallback = DioHttpClient(
    proxy: proxy,
    cancelToken: cancelToken,
    timeout: timeout,
    logMode: logMode,
    onRequestDispatched: onRequestDispatched,
    preserveErrorBody: openCode,
  );
  if (!openCode) return fallback;
  return OpenCodeFreeClient(
    fallback,
    androidClient: OpenCodeAndroidClient(
      proxy: proxy,
      cancelToken: cancelToken,
      timeout: timeout,
      logMode: logMode,
      onRequestDispatched: onRequestDispatched,
    ),
    cancelToken: cancelToken,
    onRetryPending: onOpenCodeRetry,
  );
}
