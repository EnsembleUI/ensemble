import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart' show BaseOptions, Dio, Options, ResponseType;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:network_engine/network_engine.dart';

void main() => runApp(const NetworkEngineLab());

class NetworkEngineLab extends StatelessWidget {
  const NetworkEngineLab({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Network Engine Lab',
    theme: ThemeData(
      colorSchemeSeed: const Color(0xff276553),
      brightness: Brightness.dark,
    ),
    home: const _Lab(),
  );
}

class _Lab extends StatefulWidget {
  const _Lab();
  @override
  State<_Lab> createState() => _LabState();
}

class _LabState extends State<_Lab> {
  final _url = TextEditingController();
  final _results = <_Measurement>[];
  bool _running = false;
  CacheStatistics? _cacheStats;
  List<CacheEntryInfo> _cachedEntries = const [];
  String? _error;
  NetworkEngine? _engine;
  PlatformTransport _transport = PlatformTransport.automatic;
  String _profile = '';
  String _expectedProtocol = '';
  bool _diagnostics = false;
  int _parallel = 1;

  List<PlatformTransport> get _transports => [
    PlatformTransport.automatic,
    if (!kIsWeb) PlatformTransport.dartIo,
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.macOS ||
            defaultTargetPlatform == TargetPlatform.iOS))
      PlatformTransport.urlSession,
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
      PlatformTransport.cronet,
  ];

  Future<void> _run({bool concurrency = false, bool download = false}) async {
    final endpoint = Uri.tryParse(_url.text.trim());
    final uri = endpoint == null || _profile.isEmpty
        ? endpoint
        : endpoint.replace(
            queryParameters: {...endpoint.queryParameters, 'profile': _profile},
          );
    if (uri == null ||
        !const {'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty) {
      setState(() => _error = 'Enter an HTTP or HTTPS endpoint.');
      return;
    }

    setState(() {
      _running = true;
      _results.clear();
      _error = null;
      _cacheStats = null;
      _cachedEntries = const [];
    });

    final events = <NetworkDiagnostic>[];
    final engine = _engine = NetworkEngine(
      transport: createPlatformTransport(
        kind: _transport,
        collectTransportMetrics: _diagnostics || concurrency,
      ),
      diagnostics: _diagnostics || concurrency ? events.add : null,
      measureCacheTimings: concurrency,
    );
    final defaultClient = http.Client();
    final dio = Dio(
      BaseOptions(
        responseType: ResponseType.bytes,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
    NetworkTransport? direct;
    try {
      if (_expectedProtocol.isNotEmpty) {
        if (uri.scheme != 'https') {
          throw StateError('Protocol verification needs HTTPS.');
        }
        final seen = <String>{};
        for (var attempt = 0; attempt < 8; attempt++) {
          final response = await engine.get(uri.toString());
          final protocol =
              response.protocol ?? response.headers['x-lab-protocol'];
          if (protocol != null) seen.add(protocol.toLowerCase());
          if (seen.any(_protocolMatches)) break;
          await Future<void>.delayed(const Duration(milliseconds: 200));
        }
        if (!seen.any(_protocolMatches)) {
          throw StateError(
            'Expected $_expectedProtocol. Observed ${seen.isEmpty ? 'unavailable' : seen.join(', ')}.',
          );
        }
      }
      if (download) {
        final native = direct = createPlatformTransport(
          kind: _transport,
          collectTransportMetrics: _diagnostics,
        );
        await _record(
          'Streaming download · ${engine.transportName}',
          () async {
            var bytes = 0;
            await engine.download(
              url: uri,
              destination: DownloadTarget.sink((stream) async {
                await for (final chunk in stream) {
                  bytes += chunk.length;
                }
              }),
            );
            return bytes;
          },
          events,
          iterations: 3,
        );
        await _record(
          'Streaming download · direct ${native.name}',
          () => _readDirect(native, uri, streaming: true),
          const [],
          iterations: 3,
        );
      } else if (concurrency) {
        const cache = CachePolicy(ttl: Duration(minutes: 1));
        const options = RequestOptions(
          deduplicate: true,
          cache: cache,
          cachePartition: 'lab',
        );
        await _record(
          'Five concurrent reads',
          () async {
            final responses = await Future.wait(
              List.generate(
                5,
                (_) => engine.get(uri.toString(), options: options),
              ),
            );
            return responses.fold<int>(
              0,
              (count, response) =>
                  count + _bytes(response.statusCode, response.bytes),
            );
          },
          events,
          iterations: 1,
        );
        await _record('Fresh cache reads', () async {
          final response = await engine.get(uri.toString(), options: options);
          return _bytes(response.statusCode, response.bytes);
        }, events);
        final stats = await engine.cacheStatistics();
        final entries = await engine.inspectCache();
        if (mounted) {
          setState(() {
            _cacheStats = stats;
            _cachedEntries = entries;
          });
        }
      } else {
        Future<int> parallel(Future<int> Function() read) async {
          if (_parallel == 1) return read();
          return (await Future.wait(List.generate(_parallel, (_) => read())))
              .fold<int>(0, (total, size) => total + size);
        }

        final native = direct = createPlatformTransport(
          kind: _transport,
          collectTransportMetrics: _diagnostics,
        );
        final label = _parallel == 1 ? '' : ' · $_parallel concurrent';
        await _record(
          'Network Engine · ${engine.transportName}$label',
          () => parallel(() async {
            final response = await engine.request(
              NetworkRequest('GET', uri, followRedirects: false),
            );
            return _bytes(response.statusCode, response.bytes);
          }),
          events,
          iterations: 100,
          warmup: 20,
        );
        await _record(
          'Direct ${native.name}$label',
          () => parallel(() => _readDirect(native, uri)),
          const [],
          iterations: 100,
          warmup: 20,
        );
        await _record(
          'package:http$label',
          () => parallel(() => _read(defaultClient, uri)),
          const [],
          iterations: 100,
          warmup: 20,
        );
        await _record(
          'Dio$label',
          () => parallel(() async {
            final response = await dio.getUri<List<int>>(
              uri,
              options: Options(followRedirects: false),
            );
            return _bytes(response.statusCode ?? 0, response.data ?? const []);
          }),
          const [],
          iterations: 100,
          warmup: 20,
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is StateError
              ? error.message.toString()
              : 'Benchmark stopped (${error.runtimeType}). Check the endpoint and platform network settings.',
        );
      }
    } finally {
      defaultClient.close();
      await direct?.close();
      dio.close(force: true);
      await engine.close();
      _engine = null;
      if (mounted) setState(() => _running = false);
    }
  }

  bool _protocolMatches(String observed) => switch (_expectedProtocol) {
    'h2' => observed == 'h2' || observed == 'http/2.0',
    'h3' => observed == 'h3' || observed == 'http/3.0',
    _ => false,
  };

  Future<int> _readDirect(
    NetworkTransport transport,
    Uri uri, {
    bool streaming = false,
  }) async {
    final aborted = Completer<void>();
    final timer = Timer(const Duration(seconds: 30), aborted.complete);
    try {
      final response = await transport.send(
        NetworkRequest('GET', uri, followRedirects: false),
        aborted.future,
      );
      if (streaming) {
        if (response.statusCode != 200) {
          await response.cancel?.call();
          throw StateError('Unexpected HTTP status ${response.statusCode}');
        }
        return await response.stream.fold<int>(
          0,
          (size, chunk) => size + chunk.length,
        );
      }
      final output = BytesBuilder(copy: transport.name != 'urlsession');
      await for (final chunk in response.stream) {
        output.add(chunk);
      }
      return _bytes(response.statusCode, output.takeBytes());
    } finally {
      timer.cancel();
    }
  }

  Future<int> _read(http.Client client, Uri uri) async {
    final response = await http.Response.fromStream(
      await client.send(http.Request('GET', uri)..followRedirects = false),
    ).timeout(const Duration(seconds: 30));
    return _bytes(response.statusCode, response.bodyBytes);
  }

  int _bytes(int status, List<int> body) {
    if (status < 200 || status >= 300) {
      throw StateError('Unexpected HTTP status $status');
    }
    return body.length;
  }

  Future<void> _record(
    String label,
    Future<int> Function() execute,
    List<NetworkDiagnostic> events, {
    int iterations = 12,
    int warmup = 0,
  }) async {
    final samples = <int>[];
    var bytes = 0;
    for (var i = 0; i < warmup && mounted; i++) {
      await execute();
    }
    final start = events.length;
    for (var i = 0; i < iterations && mounted; i++) {
      final watch = Stopwatch()..start();
      bytes += await execute();
      samples.add(watch.elapsedMicroseconds);
    }
    if (!mounted) return;
    final elapsed = samples.reduce((a, b) => a + b);
    samples.sort();
    double percentile(double quantile) =>
        samples[max(0, (samples.length * quantile).ceil() - 1)] / 1000;
    final diagnostics = events.skip(start).toList();
    final requests = diagnostics
        .where((event) => event.event == 'request')
        .toList();
    final reuse = requests
        .map((event) => event.connectionReused)
        .nonNulls
        .toList();
    final protocols = requests
        .map((event) => event.protocol)
        .nonNulls
        .toSet()
        .join(', ');
    setState(
      () => _results.add(
        _Measurement(
          label,
          percentile(.5),
          percentile(.95),
          percentile(.99),
          elapsed == 0 ? 0 : bytes * 1000000 / elapsed / 1024,
          events.isEmpty ? null : requests.length,
          diagnostics.where((event) => event.event == 'cache-hit').length,
          reuse,
          protocols,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _url.dispose();
    unawaited(_engine?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Network Engine Lab')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'HTTP endpoint',
                border: OutlineInputBorder(),
              ),
            ),
            Wrap(
              spacing: 16,
              children: [
                DropdownButton<PlatformTransport>(
                  value: _transport,
                  items: _transports
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(
                            value == PlatformTransport.automatic
                                ? 'Platform default'
                                : value.name,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _running
                      ? null
                      : (value) => setState(() => _transport = value!),
                ),
                DropdownButton<String>(
                  value: _expectedProtocol,
                  items: const [
                    DropdownMenuItem(value: '', child: Text('Any protocol')),
                    DropdownMenuItem(
                      value: 'h2',
                      child: Text('Require HTTP/2'),
                    ),
                    DropdownMenuItem(
                      value: 'h3',
                      child: Text('Require HTTP/3'),
                    ),
                  ],
                  onChanged: _running
                      ? null
                      : (value) => setState(() => _expectedProtocol = value!),
                ),
                DropdownButton<String>(
                  value: _profile,
                  items: const [
                    DropdownMenuItem(
                      value: '',
                      child: Text('No fixture shaping'),
                    ),
                    DropdownMenuItem(
                      value: 'mobile',
                      child: Text('Fixture · mobile'),
                    ),
                    DropdownMenuItem(
                      value: 'constrained',
                      child: Text('Fixture · constrained'),
                    ),
                  ],
                  onChanged: _running
                      ? null
                      : (value) => setState(() => _profile = value!),
                ),
                DropdownButton<int>(
                  value: _parallel,
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('Sequential')),
                    DropdownMenuItem(value: 4, child: Text('4 concurrent')),
                    DropdownMenuItem(value: 6, child: Text('6 concurrent')),
                  ],
                  onChanged: _running
                      ? null
                      : (value) => setState(() => _parallel = value!),
                ),
              ],
            ),
            SwitchListTile(
              title: const Text('Diagnostics'),
              value: _diagnostics,
              onChanged: _running
                  ? null
                  : (value) => setState(() => _diagnostics = value),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: _running ? null : () => _run(concurrency: false),
                  child: const Text('Compare clients'),
                ),
                OutlinedButton(
                  onPressed: _running ? null : () => _run(download: true),
                  child: const Text('Measure download'),
                ),
              ],
            ),
            if (_running)
              const Padding(
                padding: EdgeInsets.only(top: 18),
                child: LinearProgressIndicator(),
              ),
            if (_error case final message?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  message,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ExpansionTile(
              title: const Text('Cache inspection'),
              initiallyExpanded: true,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton(
                    onPressed: _running ? null : () => _run(concurrency: true),
                    child: const Text('Run cache benchmark'),
                  ),
                ),
                if (_cacheStats case final stats?)
                  ListTile(
                    title: Text(
                      '${stats.memoryHits} L1 hits · ${stats.persistentHits} L2 hits · ${stats.misses} misses',
                    ),
                    subtitle: Text(
                      [
                        '${stats.requestsAvoided} origin requests avoided · ${stats.bytesAvoided} response bytes avoided',
                        '${stats.memoryEntries} memory entries · ${stats.memoryBytes} bytes',
                        '${stats.persistentEntries} persistent entries · ${stats.persistentBytes} bytes',
                        if (stats.counters['lookup-count'] case final count?
                            when count != 0)
                          'Mean cache lookup ${(stats.counters['lookup-us']! / count).toStringAsFixed(1)} µs',
                      ].join('\n'),
                    ),
                  ),
                for (final entry in _cachedEntries)
                  ListTile(
                    dense: true,
                    title: Text('Entry ${entry.key.substring(6, 18)}'),
                    subtitle: Text(
                      '${entry.bodyBytes} bytes · ${entry.persistent ? 'persistent' : 'memory'}',
                    ),
                  ),
              ],
            ),
            for (final row in _results)
              Card(
                child: ListTile(
                  title: Text(row.label),
                  subtitle: Text(
                    [
                      'p50 ${row.p50.toStringAsFixed(2)} ms · p95 ${row.p95.toStringAsFixed(2)} ms · p99 ${row.p99.toStringAsFixed(2)} ms',
                      '${row.kib.toStringAsFixed(1)} KiB/s',
                      if (row.requests != null)
                        '${row.requests} dispatched · ${row.cacheHits} cache hits',
                      if (row.reuse.isNotEmpty)
                        '${row.reuse.where((value) => value).length}/${row.reuse.length} reused',
                      if (row.protocols.isNotEmpty) row.protocols,
                    ].join('\n'),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Measurement {
  const _Measurement(
    this.label,
    this.p50,
    this.p95,
    this.p99,
    this.kib,
    this.requests,
    this.cacheHits,
    this.reuse,
    this.protocols,
  );
  final String label, protocols;
  final double p50, p95, p99, kib;
  final int? requests;
  final int cacheHits;
  final List<bool> reuse;
}
