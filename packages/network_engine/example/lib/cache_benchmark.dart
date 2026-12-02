import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:network_engine/network_engine.dart';

import 'benchmark_resources.dart';

const _samples = 100;
const _warmup = 20;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kReleaseMode) {
    throw StateError('Build the cache benchmark in release mode.');
  }
  final directory = await Directory.systemTemp.createTemp(
    'network-engine-cache-',
  );
  try {
    stdout.writeln(
      jsonEncode({
        'os': Platform.operatingSystemVersion,
        'sdk': Platform.version,
        'samples': _samples,
        'warmup': _warmup,
      }),
    );
    for (final size in [1024, 10 * 1024, 100 * 1024, 500 * 1024, 1024 * 1024]) {
      await _benchmark(directory, size);
    }
    await _benchmarkEviction(directory);
  } finally {
    await directory.delete(recursive: true);
  }
  exit(0);
}

Future<void> _benchmark(Directory root, int bytes) async {
  final payload = Uint8List(bytes);
  final keys = _EphemeralKeys();
  final uri = Uri.https('benchmark.invalid', '/record');
  final cached = NetworkRequest(
    'GET',
    uri,
    options: const RequestOptions(
      cache: CachePolicy(ttl: Duration(minutes: 10)),
    ),
  );
  final expired = cached.withOptions(
    const RequestOptions(cache: CachePolicy(ttl: Duration.zero)),
  );

  for (final mode in [
    'uncached',
    'memory',
    'plaintext',
    'serialized-memory',
    'encrypted',
    'two-tier',
  ]) {
    final disk = switch (mode) {
      'plaintext' ||
      'encrypted' ||
      'two-tier' => Directory('${root.path}/$mode-$bytes'),
      _ => null,
    };
    final store = mode == 'serialized-memory'
        ? MemoryNetworkStore(maxBytes: 16 * 1024 * 1024)
        : disk == null
        ? null
        : await openNetworkStore(disk.path);
    final persistence = switch (mode) {
      'plaintext' || 'serialized-memory' => NetworkPersistence.unencrypted(
        store!,
        namespace: mode,
      ),
      'encrypted' || 'two-tier' => NetworkPersistence.encrypted(
        store!,
        namespace: mode,
        keys: keys,
      ),
      _ => null,
    };
    final transport = _FixtureTransport(payload);
    final engine = NetworkEngine(
      cachePersistence: persistence,
      cacheMemoryBytes: mode == 'two-tier' ? 8 * 1024 * 1024 : null,
      transport: transport,
    );
    try {
      if (mode == 'uncached') {
        final request = NetworkRequest('GET', uri);
        await _measure(
          engine,
          request,
          transport,
          mode,
          bytes,
          directory: disk,
          phase: 'request',
          expectHit: false,
        );
      } else {
        await engine.request(cached);
        await _measure(
          engine,
          cached,
          transport,
          mode,
          bytes,
          directory: disk,
          phase: 'fresh-hit',
          expectHit: true,
        );
        await _measure(
          engine,
          expired,
          transport,
          mode,
          bytes,
          directory: disk,
          phase: 'expired-replacement',
          expectHit: false,
        );
      }
    } finally {
      await engine.close();
    }
  }
}

Future<void> _benchmarkEviction(Directory root) async {
  final directory = Directory('${root.path}/eviction');
  final store = await openNetworkStore(directory.path);
  final engine = NetworkEngine(
    transport: _FixtureTransport(Uint8List(1024)),
    cachePersistence: NetworkPersistence.encrypted(
      store,
      namespace: 'eviction',
      keys: _EphemeralKeys(),
    ),
    persistentCacheLimits: const PersistentCacheLimits(maxEntries: 16),
  );
  final samples = <int>[];
  try {
    for (var i = 0; i < _warmup + _samples; i++) {
      final request = NetworkRequest(
        'GET',
        Uri.https('benchmark.invalid', '/$i'),
        options: const RequestOptions(
          cache: CachePolicy(ttl: Duration(minutes: 5)),
        ),
      );
      final watch = Stopwatch()..start();
      await engine.request(request);
      watch.stop();
      if (i >= _warmup) samples.add(watch.elapsedMicroseconds);
    }
    samples.sort();
    final stats = await engine.cacheStatistics();
    if (stats.persistentEntries != 16 ||
        stats.counters['evicted-persistent-lru'] != _warmup + _samples - 16) {
      throw StateError('Persistent cache did not enforce its entry limit.');
    }
    stdout.writeln(
      jsonEncode({
        'mode': 'encrypted',
        'phase': 'quota-eviction',
        'bytes': 1024,
        'p50Us': samples[(_samples * 0.5).ceil() - 1],
        'p95Us': samples[(_samples * 0.95).ceil() - 1],
        'p99Us': samples[(_samples * 0.99).ceil() - 1],
        'entries': stats.persistentEntries,
        'evictions': stats.counters['evicted-persistent-lru'],
        'storageBytes': await _fileBytes(directory),
      }),
    );
  } finally {
    await engine.close();
  }
}

Future<void> _measure(
  NetworkEngine engine,
  NetworkRequest request,
  _FixtureTransport transport,
  String mode,
  int bytes, {
  required Directory? directory,
  required String phase,
  required bool expectHit,
}) async {
  final samples = <int>[];
  final watch = Stopwatch();
  final resources = BenchmarkResources();
  var dispatches = transport.dispatches;
  int? startCpu;
  var startRss = 0;
  ({int? nativeBlocks, int? nativeBytes})? startAllocations;
  final elapsed = Stopwatch();
  try {
    for (var i = 0; i < _samples + _warmup; i++) {
      if (i == _warmup) {
        dispatches = transport.dispatches;
        startCpu = resources.cpuMicros();
        startRss = ProcessInfo.currentRss;
        startAllocations = resources.allocationSnapshot();
        elapsed.start();
      }
      watch
        ..reset()
        ..start();
      final response = await engine.request(request);
      watch.stop();
      if (response.bytes.length != bytes || response.fromCache != expectHit) {
        throw StateError('Unexpected cache benchmark response.');
      }
      if (i >= _warmup) samples.add(watch.elapsedMicroseconds);
    }
    elapsed.stop();
    final endCpu = resources.cpuMicros();
    final endAllocations = resources.allocationSnapshot();
    final endRss = ProcessInfo.currentRss;
    final upstream = transport.dispatches - dispatches;
    if (upstream != (expectHit ? 0 : _samples)) {
      throw StateError('Unexpected cache benchmark dispatch count.');
    }
    samples.sort();
    int percentile(double p) => samples[(samples.length * p).ceil() - 1];
    stdout.writeln(
      jsonEncode({
        'mode': mode,
        'phase': phase,
        'bytes': bytes,
        'p50Us': percentile(0.5),
        'p95Us': percentile(0.95),
        'p99Us': percentile(0.99),
        'upstream': upstream,
        'requestsPerSecond': _samples * 1000000 / elapsed.elapsedMicroseconds,
        'cpuUs': startCpu == null || endCpu == null ? null : endCpu - startCpu,
        'rssDeltaBytes': endRss - startRss,
        'liveNativeBlockDelta': endAllocations.nativeBlocks == null
            ? null
            : endAllocations.nativeBlocks! - startAllocations!.nativeBlocks!,
        'liveNativeBytesDelta': endAllocations.nativeBytes == null
            ? null
            : endAllocations.nativeBytes! - startAllocations!.nativeBytes!,
        'storageBytes': directory == null ? null : await _fileBytes(directory),
      }),
    );
  } finally {
    resources.close();
  }
}

Future<int> _fileBytes(Directory directory) async {
  var total = 0;
  await for (final entry in directory.list(followLinks: false)) {
    if (entry is File) total += await entry.length();
  }
  return total;
}

class _FixtureTransport implements NetworkTransport {
  _FixtureTransport(this.payload);
  final Uint8List payload;
  int dispatches = 0;

  @override
  String get name => 'cache-benchmark';

  @override
  TransportCapabilities get capabilities => const TransportCapabilities();

  @override
  Future<NetworkStreamResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) async {
    dispatches++;
    return NetworkStreamResponse(
      statusCode: 200,
      stream: Stream.value(payload),
    );
  }

  @override
  Future<void> close() async {}
}

// Generated once per scope and held in memory for this benchmark run. This
// isolates encryption and filesystem costs from OS key-vault initialization.
class _EphemeralKeys implements StorageKeyProvider {
  final _keys = <String, StorageEncryptionKey>{};
  final _random = Random.secure();

  @override
  Future<StorageEncryptionKey> currentKey(String scope) async =>
      _keys.putIfAbsent(
        scope,
        () => StorageEncryptionKey(
          'benchmark-key',
          List.generate(32, (_) => _random.nextInt(256)),
        ),
      );

  @override
  Future<StorageEncryptionKey?> keyForId(String scope, String id) async =>
      _keys[scope]?.id == id ? _keys[scope] : null;
}
