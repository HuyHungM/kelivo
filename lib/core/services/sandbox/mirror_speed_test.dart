import 'dart:async';

import 'package:http/http.dart' as http;

class MirrorProbe {
  const MirrorProbe({required this.uri, this.latency, this.error});

  final Uri uri;
  final Duration? latency;
  final Object? error;

  bool get ok => error == null && latency != null;
}

class MirrorSpeedTest {
  MirrorSpeedTest({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<MirrorProbe>> probe(
    List<Uri> candidates, {
    Duration timeout = const Duration(seconds: 5),
    int concurrency = 4,
    Future<void>? cancel,
  }) async {
    if (candidates.isEmpty) return const <MirrorProbe>[];
    final limit = concurrency < 1 ? 1 : concurrency;
    final results = List<MirrorProbe?>.filled(candidates.length, null);
    var next = 0;
    var cancelled = false;
    if (cancel != null) {
      unawaited(cancel.then<void>((_) => cancelled = true));
      // Observe an already completed cancellation before the first send.
      await Future<void>.value();
    }

    Future<void> worker() async {
      while (!cancelled) {
        final index = next++;
        if (index >= candidates.length) return;
        results[index] = await _probeOne(candidates[index], timeout, cancel);
      }
    }

    await Future.wait<void>([
      for (var i = 0; i < limit && i < candidates.length; i++) worker(),
    ]);
    return [
      for (final (index, result) in results.indexed)
        result ??
            MirrorProbe(
              uri: candidates[index],
              error: http.RequestAbortedException(candidates[index]),
            ),
    ];
  }

  Future<MirrorProbe> _probeOne(
    Uri uri,
    Duration timeout,
    Future<void>? cancel,
  ) async {
    final abort = Completer<void>();
    final request = http.AbortableRequest(
      'GET',
      uri,
      abortTrigger: abort.future,
    );
    request.headers['range'] = 'bytes=0-1023';
    request.headers['Range'] = 'bytes=0-1023';
    final sw = Stopwatch()..start();
    Future<T> wait<T>(Future<T> operation) {
      if (cancel == null) return operation.timeout(timeout);
      return Future.any<T>([
        operation,
        cancel.then((_) => throw http.RequestAbortedException(uri)),
      ]).timeout(timeout);
    }

    StreamSubscription<List<int>>? body;
    try {
      final response = await wait(_client.send(request));
      body = response.stream
          .where((chunk) => chunk.isNotEmpty)
          .take(1)
          .listen(null);
      if (response.statusCode >= 400) {
        return MirrorProbe(uri: uri, error: 'HTTP ${response.statusCode}');
      }
      await wait(body.asFuture<void>());
      sw.stop();
      return MirrorProbe(uri: uri, latency: sw.elapsed);
    } catch (error) {
      return MirrorProbe(uri: uri, error: error);
    } finally {
      abort.complete();
      await body?.cancel();
    }
  }

  /// Prefers [official] when it succeeded and is within 20% of the fastest.
  static Uri pickFastest(List<MirrorProbe> results, {required Uri official}) {
    final ok = results.where((item) => item.ok).toList();
    if (ok.isEmpty) return official;
    ok.sort((a, b) => a.latency!.compareTo(b.latency!));
    final fastest = ok.first;
    MirrorProbe? officialHit;
    for (final item in ok) {
      if (item.uri == official) {
        officialHit = item;
        break;
      }
    }
    if (officialHit == null) return fastest.uri;
    final cap = Duration(
      microseconds: (fastest.latency!.inMicroseconds * 1.2).round(),
    );
    if (officialHit.latency! <= cap) return official;
    return fastest.uri;
  }
}
