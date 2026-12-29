import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:network_engine/network_engine.dart';

import 'native_benchmark.dart';

const endpoint = 'https://benchmark.invalid/data';
const cached = RequestOptions(cache: CachePolicy(ttl: Duration(hours: 1)));
const shared = RequestOptions(deduplicate: true);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const transferOrigin = String.fromEnvironment(
    'NETWORK_ENGINE_TRANSFER_ORIGIN',
  );
  final nativeOrigin =
      Platform.environment['NETWORK_ENGINE_NATIVE_ORIGIN'] ??
      const String.fromEnvironment('NETWORK_ENGINE_NATIVE_ORIGIN');
  try {
    if (!kReleaseMode) throw StateError('Build the benchmark in release mode.');
    if (nativeOrigin.isNotEmpty) {
      final delay = int.tryParse(
        Platform.environment['NETWORK_ENGINE_BENCHMARK_START_DELAY_MS'] ?? '',
      );
      if (delay != null && delay > 0) {
        await Future<void>.delayed(Duration(milliseconds: delay));
      }
      final transport =
          Platform.environment['NETWORK_ENGINE_BENCHMARK_TRANSPORT'] ??
          const String.fromEnvironment(
            'NETWORK_ENGINE_BENCHMARK_TRANSPORT',
            defaultValue: 'automatic',
          );
      final protocol =
          Platform.environment['NETWORK_ENGINE_BENCHMARK_PROTOCOL'] ??
          const String.fromEnvironment('NETWORK_ENGINE_BENCHMARK_PROTOCOL');
      final concurrency = int.parse(
        Platform.environment['NETWORK_ENGINE_BENCHMARK_CONCURRENCY'] ??
            const String.fromEnvironment(
              'NETWORK_ENGINE_BENCHMARK_CONCURRENCY',
              defaultValue: '1',
            ),
      );
      final fixtureCa =
          Platform.environment['NETWORK_ENGINE_BENCHMARK_CA_BASE64'];
      if (fixtureCa != null) {
        if (transport != 'dartIo' ||
            Uri.parse(nativeOrigin).scheme != 'https') {
          throw ArgumentError(
            'A fixture CA applies to the Dart IO HTTPS benchmark.',
          );
        }
        SecurityContext.defaultContext.setTrustedCertificatesBytes(
          base64Decode(fixtureCa),
        );
      }
      await runNativeBenchmark(
        Uri.parse(nativeOrigin),
        kind: PlatformTransport.values.byName(transport),
        expectedProtocol: protocol.isEmpty ? null : protocol,
        concurrency: concurrency,
        rounds: int.parse(
          Platform.environment['NETWORK_ENGINE_BENCHMARK_ROUNDS'] ??
              const String.fromEnvironment(
                'NETWORK_ENGINE_BENCHMARK_ROUNDS',
                defaultValue: '6',
              ),
        ),
        smallRequests: int.parse(
          Platform.environment['NETWORK_ENGINE_BENCHMARK_SMALL_REQUESTS'] ??
              const String.fromEnvironment(
                'NETWORK_ENGINE_BENCHMARK_SMALL_REQUESTS',
                defaultValue: '200',
              ),
        ),
        largeBytes: int.parse(
          Platform.environment['NETWORK_ENGINE_BENCHMARK_LARGE_BYTES'] ??
              const String.fromEnvironment(
                'NETWORK_ENGINE_BENCHMARK_LARGE_BYTES',
                defaultValue: '16777216',
              ),
        ),
        largeRequests: int.parse(
          Platform.environment['NETWORK_ENGINE_BENCHMARK_LARGE_REQUESTS'] ??
              const String.fromEnvironment(
                'NETWORK_ENGINE_BENCHMARK_LARGE_REQUESTS',
                defaultValue: '32',
              ),
        ),
        enforceBudget:
            Platform.environment['NETWORK_ENGINE_BENCHMARK_GATE'] == 'true' ||
            const bool.fromEnvironment('NETWORK_ENGINE_BENCHMARK_GATE'),
        report: Platform.isAndroid ? debugPrintSynchronously : null,
        only:
            Platform.environment['NETWORK_ENGINE_BENCHMARK_CLIENT'] ??
            const String.fromEnvironment('NETWORK_ENGINE_BENCHMARK_CLIENT'),
      );
    } else if (transferOrigin.isNotEmpty) {
      await _measureTransferMemory(Uri.parse(transferOrigin));
    } else {
      await runEngineBenchmark();
    }
    if (Platform.isAndroid) {
      debugPrintSynchronously('network_engine_benchmark_exit=0');
    }
    exit(0);
  } catch (error, stack) {
    if (Platform.isAndroid) {
      debugPrintSynchronously('network_engine_benchmark_exit=1: $error');
    }
    stderr.writeln('$error\n$stack');
    exit(1);
  }
}

Future<void> runEngineBenchmark() async {
  final transport = _BenchmarkTransport();
  final engine = NetworkEngine(transport: transport);
  try {
    stdout.writeln(
      'Dart ${Platform.version} · ${Platform.operatingSystem} · ${Platform.numberOfProcessors} logical CPUs',
    );
    await _measure('Fake transport baseline', () async {
      final result = await transport.send(
        NetworkRequest('GET', Uri.parse(endpoint)),
        Completer<void>().future,
      );
      await result.stream.drain<void>();
    });
    await _measure('Engine with fake transport', () async {
      await engine.get(endpoint);
    });
    await engine.get(endpoint, options: cached);
    final beforeCache = transport.calls;
    await _measure('Warm memory cache', () async {
      await engine.get(endpoint, options: cached);
    });
    if (transport.calls != beforeCache) {
      throw StateError('A warm cache read reached transport.');
    }
    final beforeBatch = transport.calls;
    await Future.wait(
      List.generate(5, (_) => engine.get(endpoint, options: shared)),
    );
    if (transport.calls - beforeBatch != 1) {
      throw StateError('Coalescing did not share one request.');
    }
    stdout.writeln(
      'Verified: five coalesced reads dispatched once and cache hits dispatched zero times.',
    );
  } finally {
    await engine.close();
  }
}

Future<void> _measureTransferMemory(Uri origin) async {
  final engine = NetworkEngine();
  try {
    for (final size in [1048576, 16777216, 268435456]) {
      final before = ProcessInfo.currentRss;
      var peak = before;
      var bytes = 0;
      await engine.download(
        url: origin.resolve('/bytes/$size'),
        destination: DownloadTarget.sink((stream) async {
          await for (final chunk in stream) {
            bytes += chunk.length;
            final rss = ProcessInfo.currentRss;
            if (rss > peak) peak = rss;
          }
        }),
      );
      if (bytes != size) {
        throw StateError('Download length differed from the workload.');
      }
      stdout.writeln(
        '$size streamed bytes, peak in-transfer RSS delta ${peak - before} bytes, ${engine.transportName}',
      );
    }
  } finally {
    await engine.close();
  }
}

Future<void> _measure(String label, Future<void> Function() operation) async {
  for (var i = 0; i < 500; i++) {
    await operation();
  }
  final samples = <int>[];
  final watch = Stopwatch();
  for (var i = 0; i < 5000; i++) {
    watch
      ..reset()
      ..start();
    await operation();
    samples.add(watch.elapsedMicroseconds);
  }
  samples.sort();
  stdout.writeln('$label  p50 ${samples[2499]} µs  p95 ${samples[4749]} µs');
}

class _BenchmarkTransport implements NetworkTransport {
  int calls = 0;

  @override
  String get name => 'in-process';
  @override
  TransportCapabilities get capabilities => const TransportCapabilities();

  @override
  Future<NetworkStreamResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) async {
    calls++;
    return NetworkStreamResponse(
      statusCode: 200,
      stream: Stream.value(const [110, 101, 116]),
      headers: const {'cache-control': 'max-age=3600'},
    );
  }

  @override
  Future<void> close() async {}
}
