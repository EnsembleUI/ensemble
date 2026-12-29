import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:network_engine/network_engine.dart';

import 'benchmark_resources.dart';

typedef _Read = Future<int> Function(Uri uri);
typedef _Sample = ({
  List<int> latency,
  int elapsed,
  int bytes,
  int? cpu,
  int rss,
  int? blocks,
  int? heapBytes,
});

Future<void> runNativeBenchmark(
  Uri origin, {
  String only = '',
  PlatformTransport kind = PlatformTransport.automatic,
  String? expectedProtocol,
  int concurrency = 1,
  bool enforceBudget = false,
  int rounds = 6,
  int smallRequests = 200,
  int largeRequests = 32,
  int largeBytes = 16 * 1024 * 1024,
  void Function(String)? report,
}) async {
  final emit = report ?? stdout.writeln;
  if (concurrency < 1 || concurrency > 6) {
    throw ArgumentError.value(concurrency, 'concurrency');
  }
  if (smallRequests < 20) {
    throw ArgumentError.value(smallRequests, 'smallRequests');
  }
  if (largeRequests < 4) {
    throw ArgumentError.value(largeRequests, 'largeRequests');
  }
  if (rounds < 2 || rounds.isOdd) {
    throw ArgumentError.value(
      rounds,
      'rounds',
      'Use an even number of paired rounds.',
    );
  }
  if (largeBytes < 1024 * 1024) {
    throw ArgumentError.value(largeBytes, 'largeBytes');
  }
  final small = origin.replace(path: '/bytes/1024');
  final large = origin.replace(path: '/bytes/$largeBytes');
  final direct = createPlatformTransport(
    kind: kind,
    collectTransportMetrics: false,
  );
  final engine = NetworkEngine(
    transport: createPlatformTransport(
      kind: kind,
      collectTransportMetrics: false,
    ),
  );
  final stages = <NetworkDiagnostic>[];
  final observed = NetworkEngine(
    transport: createPlatformTransport(kind: kind),
    diagnostics: (event) {
      if (event.event == 'request' &&
          event.bytes == 1024 &&
          stages.length < 1500) {
        stages.add(event);
      }
    },
  );
  (_Read, _Read) engineReaders(NetworkEngine client) => (
    (uri) async {
      final result = await client.request(_request(uri));
      _status(result.statusCode);
      return result.bytes.length;
    },
    (uri) async {
      final response = await client.send(_request(uri));
      _status(response.statusCode);
      return _drain(response.stream);
    },
  );
  final httpClient = http.Client();
  final dio = Dio(
    BaseOptions(
      followRedirects: false,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  final resources = BenchmarkResources();

  final readers = <String, (_Read, _Read)>{
    'direct': (
      (uri) => _direct(direct, uri, buffered: true),
      (uri) => _direct(direct, uri),
    ),
    'engine': engineReaders(engine),
    'diagnostics': engineReaders(observed),
    'http': (
      (uri) async {
        final response = await http.Response.fromStream(
          await httpClient.send(_httpRequest(uri)),
        );
        _status(response.statusCode);
        return response.bodyBytes.length;
      },
      (uri) async {
        final response = await httpClient.send(_httpRequest(uri));
        _status(response.statusCode);
        return _drain(response.stream);
      },
    ),
    'dio': (
      (uri) async {
        final response = await dio.getUri<List<int>>(
          uri,
          options: Options(responseType: ResponseType.bytes),
        );
        _status(response.statusCode);
        return response.data!.length;
      },
      (uri) async {
        final response = await dio.getUri<ResponseBody>(
          uri,
          options: Options(responseType: ResponseType.stream),
        );
        _status(response.statusCode);
        return _drain(response.data!.stream);
      },
    ),
  };
  try {
    final variants = only.isEmpty ? readers.keys.toList() : [only];
    if (variants.any((name) => !readers.containsKey(name))) {
      throw ArgumentError.value(only, 'NETWORK_ENGINE_BENCHMARK_CLIENT');
    }
    emit(
      jsonEncode({
        'sdk': Platform.version,
        'os': Platform.operatingSystemVersion,
        'logicalCpus': Platform.numberOfProcessors,
        'adapter': direct.name,
        'rounds': rounds,
        'smallRequestsPerRound': smallRequests,
        'largeRequestsPerRound': largeRequests,
        'largeBytesPerRequest': largeBytes,
        'concurrency': concurrency,
        'scheme': origin.scheme,
      }),
    );
    if (expectedProtocol != null) {
      final directProtocols = <String>{};
      final engineProtocols = <String>{};
      for (var attempt = 0; attempt < 10; attempt++) {
        final response = await direct.send(
          _request(small),
          Completer<void>().future,
        );
        _status(response.statusCode);
        await _drain(response.stream);
        final protocol =
            response.completionMetrics?.call().protocol ?? response.protocol;
        if (protocol != null) directProtocols.add(protocol);
        final result = await engine.request(_request(small));
        if (result.protocol != null) engineProtocols.add(result.protocol!);
        if (directProtocols.contains(expectedProtocol) &&
            engineProtocols.contains(expectedProtocol)) {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      emit(
        jsonEncode({
          'expectedProtocol': expectedProtocol,
          'directProtocols': directProtocols.toList(),
          'engineProtocols': engineProtocols.toList(),
        }),
      );
      if (!directProtocols.contains(expectedProtocol) ||
          !engineProtocols.contains(expectedProtocol)) {
        throw StateError('Both clients must negotiate $expectedProtocol.');
      }
    }
    for (final name in variants) {
      final (readSmall, readLarge) = readers[name]!;
      for (var i = 0; i < 20; i++) {
        await readSmall(small);
      }
      await readLarge(large);
    }
    stages.clear();
    final results = {for (final name in variants) name: <(_Sample, _Sample)>[]};
    final groups = only.isEmpty
        ? [
            const ['direct', 'engine'],
            const ['diagnostics'],
            const ['http', 'dio'],
          ]
        : [variants];
    for (final group in groups) {
      for (var round = 0; round < rounds; round++) {
        // Measure each workload for both clients before switching workloads.
        final order = round.isEven ? group : group.reversed;
        final buffered = <String, _Sample>{};
        for (final name in order) {
          final read = readers[name]!.$1;
          buffered[name] = await _sample(
            () => read(small),
            smallRequests,
            1024,
            resources,
            concurrency,
          );
        }
        final streamed = <String, _Sample>{};
        final firstBlock = largeRequests ~/ 2;
        final secondBlock = largeRequests - firstBlock;
        for (final (blockOrder, count) in [
          (order, firstBlock),
          (round.isEven ? group.reversed : group, secondBlock),
        ]) {
          for (final name in blockOrder) {
            final read = readers[name]!.$2;
            final sample = await _sample(
              () => read(large),
              count,
              largeBytes,
              resources,
              concurrency,
            );
            final earlier = streamed[name];
            streamed[name] = earlier == null
                ? sample
                : _combine(earlier, sample);
          }
        }
        for (final name in group) {
          results[name]!.add((buffered[name]!, streamed[name]!));
        }
      }
    }
    for (final entry in results.entries) {
      for (final (index, (short, long)) in entry.value.indexed) {
        emit(
          jsonEncode({
            'client': entry.key,
            'round': index + 1,
            'buffered1KiB': _report(short),
            (largeBytes == 16 * 1024 * 1024 ? 'stream16MiB' : 'streamBody'):
                _report(long),
          }),
        );
      }
    }
    if (stages.isNotEmpty) {
      final spans = <String, Duration? Function(NetworkDiagnostic)>{
        'prepare': (event) => event.preparationTime,
        'queue': (event) => event.queueTime,
        'dispatch': (event) => event.dispatchTime,
        'adapterHeaders': (event) => event.transportHeadersTime,
        'bodySetup': (event) => event.bodySetupTime,
        'body': (event) => event.bodyTime,
        'finalize': (event) => event.finalizationTime,
      };
      emit(
        jsonEncode({
          'stageSamples': stages.length,
          'stages': {
            for (final entry in spans.entries)
              entry.key: _percentiles(
                stages
                    .map(entry.value)
                    .nonNulls
                    .map((value) => value.inMicroseconds)
                    .toList()
                  ..sort(),
              ),
          },
        }),
      );
    }
    if (only.isNotEmpty) return;
    final overheads = <double>[];
    final ratios = <double>[];
    final medianOverheads = <double>[];
    final relativeOverheads = <double>[];
    final diagnosticOverheads = <double>[];
    for (var i = 0; i < rounds; i++) {
      final (engineSmall, engineLarge) = results['engine']![i];
      final (directSmall, directLarge) = results['direct']![i];
      overheads.add(
        (_p(engineSmall.latency, .95) - _p(directSmall.latency, .95))
            .toDouble(),
      );
      final baselineMedian = _p(directSmall.latency, .5);
      final engineMedian = _p(engineSmall.latency, .5);
      medianOverheads.add((engineMedian - baselineMedian).toDouble());
      relativeOverheads.add(
        baselineMedian == 0 ? 0 : engineMedian / baselineMedian - 1,
      );
      diagnosticOverheads.add(
        (_p(results['diagnostics']![i].$1.latency, .5) - engineMedian)
            .toDouble(),
      );
      ratios.add(_rate(engineLarge) / _rate(directLarge));
    }
    final overhead = _median(overheads);
    final throughput = _median(ratios.toList());
    final medianOverhead = _median(medianOverheads);
    final passes = medianOverhead < 100 && overhead < 1000 && throughput >= .98;
    emit(
      jsonEncode({
        'engineOverheadP50Us': medianOverhead,
        'engineOverheadP50Ratio': _median(relativeOverheads),
        'diagnosticsOverheadP50Us': _median(diagnosticOverheads),
        'engineOverheadP95Us': overhead,
        'nativeThroughputRatio': throughput,
        'pairedThroughputRatios': ratios,
        'pass': passes,
      }),
    );
    if (enforceBudget && !passes) {
      throw StateError('Engine exceeded the release performance budget.');
    }
  } finally {
    await engine.close();
    await observed.close();
    await direct.close();
    httpClient.close();
    dio.close(force: true);
    resources.close();
  }
}

NetworkRequest _request(Uri uri) =>
    NetworkRequest('GET', uri, followRedirects: false);
http.Request _httpRequest(Uri uri) =>
    http.Request('GET', uri)..followRedirects = false;

void _status(int? status) {
  if (status != 200) throw StateError('Expected HTTP 200, received $status');
}

Future<int> _direct(
  NetworkTransport transport,
  Uri uri, {
  bool buffered = false,
}) async {
  final aborted = Completer<void>();
  final timer = Timer(const Duration(seconds: 30), aborted.complete);
  try {
    final response = await transport.send(_request(uri), aborted.future);
    _status(response.statusCode);
    if (!buffered) return await _drain(response.stream);
    final bytes = BytesBuilder(copy: transport.name != 'urlsession');
    await for (final chunk in response.stream) {
      bytes.add(chunk);
    }
    return bytes.takeBytes().asUnmodifiableView().length;
  } finally {
    timer.cancel();
  }
}

Future<int> _drain(Stream<List<int>> stream) =>
    stream.fold(0, (size, chunk) => size + chunk.length);

Future<_Sample> _sample(
  Future<int> Function() read,
  int count,
  int expected,
  BenchmarkResources resources,
  int concurrency,
) async {
  final samples = List<int>.filled(count, 0);
  var bytes = 0;
  final cpu = resources.cpuMicros();
  final heap = resources.allocationSnapshot();
  final rss = ProcessInfo.currentRss;
  var peakRss = rss;
  final sampler = Timer.periodic(const Duration(milliseconds: 10), (_) {
    peakRss = max(peakRss, ProcessInfo.currentRss);
  });
  final watch = Stopwatch()..start();
  try {
    if (concurrency == 1) {
      final item = Stopwatch();
      for (var i = 0; i < count; i++) {
        item
          ..reset()
          ..start();
        final size = await read();
        samples[i] = item.elapsedMicroseconds;
        if (size != expected) {
          throw StateError('Expected $expected bytes, received $size');
        }
        bytes += size;
      }
    } else {
      var next = 0;
      Future<void> worker() async {
        final item = Stopwatch();
        while (next < count) {
          final index = next++;
          item
            ..reset()
            ..start();
          final size = await read();
          samples[index] = item.elapsedMicroseconds;
          if (size != expected) {
            throw StateError('Expected $expected bytes, received $size');
          }
          bytes += size;
        }
      }

      await Future.wait(List.generate(concurrency, (_) => worker()));
    }
  } finally {
    watch.stop();
    sampler.cancel();
  }
  final endCpu = resources.cpuMicros();
  final endHeap = resources.allocationSnapshot();
  samples.sort();
  return (
    latency: samples,
    elapsed: watch.elapsedMicroseconds,
    bytes: bytes,
    cpu: endCpu == null || cpu == null ? null : endCpu - cpu,
    rss: max(peakRss, ProcessInfo.currentRss) - rss,
    blocks: endHeap.nativeBlocks == null || heap.nativeBlocks == null
        ? null
        : endHeap.nativeBlocks! - heap.nativeBlocks!,
    heapBytes: endHeap.nativeBytes == null || heap.nativeBytes == null
        ? null
        : endHeap.nativeBytes! - heap.nativeBytes!,
  );
}

_Sample _combine(_Sample first, _Sample second) {
  int? sum(int? a, int? b) => a == null || b == null ? null : a + b;
  return (
    latency: [...first.latency, ...second.latency]..sort(),
    elapsed: first.elapsed + second.elapsed,
    bytes: first.bytes + second.bytes,
    cpu: sum(first.cpu, second.cpu),
    rss: max(first.rss, second.rss),
    blocks: sum(first.blocks, second.blocks),
    heapBytes: sum(first.heapBytes, second.heapBytes),
  );
}

double _rate(_Sample sample) =>
    sample.bytes * 1000000 / sample.elapsed / (1024 * 1024);

int _p(List<int> sorted, double fraction) =>
    sorted[(sorted.length * fraction).ceil() - 1];

double _median(List<double> values) {
  values.sort();
  final middle = values.length ~/ 2;
  return (values[middle - 1] + values[middle]) / 2;
}

Map<String, int> _percentiles(List<int> sorted) => sorted.isEmpty
    ? {}
    : {
        'p50Us': _p(sorted, .5),
        'p95Us': _p(sorted, .95),
        'p99Us': _p(sorted, .99),
      };

Map<String, Object?> _report(_Sample sample) => {
  'p50Us': _p(sample.latency, .5),
  'p95Us': _p(sample.latency, .95),
  'p99Us': _p(sample.latency, .99),
  'MiBPerSecond': _rate(sample),
  'processCpuUs': sample.cpu,
  'cpuUtilizationPercent': sample.cpu == null
      ? null
      : sample.cpu! * 100 / sample.elapsed,
  'peakRssDeltaBytes': sample.rss,
  'liveNativeAllocationDelta': sample.blocks,
  'liveNativeAllocationBytesDelta': sample.heapBytes,
};
