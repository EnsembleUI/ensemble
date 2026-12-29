import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:network_engine/network_engine.dart';

import 'network_engine_test.dart' show FakeTransport, response, uri;

void main() {
  test(
    'polling pauses offline, adapts, suppresses repeats and stops',
    () async {
      final online = StreamController<bool>();
      addTearDown(online.close);
      var count = 0;
      final transport = FakeTransport((_, _) {
        return response(200, ++count == 3 ? 'end' : 'live');
      });
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      final intervals = <String>[];
      final results = engine
          .poll(
            NetworkRequest('GET', uri),
            initiallyOnline: false,
            online: online.stream,
            policy: PollingPolicy(
              interval: const Duration(seconds: 30),
              nextInterval: (result) {
                intervals.add(result.text);
                return const Duration(milliseconds: 1);
              },
              stopWhen: (result) => result.text == 'end',
              emitOnlyOnChange: true,
            ),
          )
          .map((result) => result.text)
          .toList();
      expect(count, 0);
      online.add(true);
      expect(await results, ['live', 'end']);
      expect(intervals, ['live', 'live']);
    },
  );

  test(
    'engine close wakes a polling session waiting for connectivity',
    () async {
      final engine = NetworkEngine(
        transport: FakeTransport(
          (_, _) => throw StateError('unexpected request'),
        ),
      );
      final result = engine
          .poll(
            NetworkRequest('GET', uri),
            initiallyOnline: false,
            policy: const PollingPolicy(interval: Duration(seconds: 30)),
          )
          .toList();
      final expectation = expectLater(
        result,
        throwsA(_failure(FailureKind.closed)),
      );
      await engine.close();
      await expectation;
    },
  );

  test(
    'wire batch sends one envelope and matches out-of-order items',
    () async {
      final transport = FakeTransport((request, _) {
        expect(request.method, 'POST');
        expect(request.followRedirects, isFalse);
        final values = (jsonDecode(utf8.decode(request.body!.bytes!)) as Map)
            .cast<String, Object?>();
        expect(values.values, ['first', 'second', 'missing']);
        return response(
          200,
          jsonEncode({
            values.keys.elementAt(1): 'failed: 403',
            values.keys.first: 'ok',
          }),
        );
      });
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      final batch = engine.createBatcher(uri, codec: _Codec(), maxItems: 3);
      final token = CancellationToken()..cancel();
      await expectLater(
        batch.submit('cancelled', cancellation: token),
        throwsA(_failure(FailureKind.cancelled)),
      );
      final first = batch.submit('first');
      final second = batch.submit('second');
      await expectLater(
        batch.submit('missing'),
        throwsA(_failure(FailureKind.integrity)),
      );
      expect(await first, 'ok');
      expect(await second, 'failed: 403');
      expect(transport.requests, hasLength(1));
    },
  );

  test(
    'wire batch excludes cancellations while waiting for dispatch',
    () async {
      final transport = FakeTransport((request, _) {
        final values = (jsonDecode(utf8.decode(request.body!.bytes!)) as Map)
            .cast<String, String>();
        expect(values.values, ['kept']);
        return response(200, jsonEncode(values));
      });
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      final batch = engine.createBatcher(uri, codec: _Codec());
      final token = CancellationToken();
      final cancelled = batch.submit('excluded', cancellation: token);
      final expectation = expectLater(
        cancelled,
        throwsA(_failure(FailureKind.cancelled)),
      );
      final kept = batch.submit('kept');
      token.cancel();
      await expectation;
      expect(await kept, 'kept');
    },
  );

  test(
    'successful writes invalidate persistent tags only in their partition',
    () async {
      final store = MemoryNetworkStore();
      final transport = FakeTransport((request, _) {
        return request.method == 'POST'
            ? response(request.headers.containsKey('x-fail') ? 403 : 204)
            : response(200, request.uri.path);
      });
      final engine = NetworkEngine(transport: transport, cacheStore: store);
      addTearDown(engine.close);
      Future<NetworkResponse> read(String partition, String tag) =>
          engine.request(
            NetworkRequest(
              'GET',
              uri,
              options: RequestOptions(
                cachePartition: partition,
                cache: CachePolicy(
                  ttl: const Duration(minutes: 1),
                  tags: [tag],
                ),
              ),
            ),
          );
      Future<NetworkResponse> write({bool fail = false}) => engine.request(
        NetworkRequest(
          'POST',
          uri,
          headers: {if (fail) 'x-fail': 'true'},
          options: const RequestOptions(
            cachePartition: 'a',
            invalidateTags: ['favorites'],
          ),
        ),
      );
      await read('a', 'favorites');
      await read('b', 'favorites');
      await read('a', 'other');

      await write(fail: true);
      expect((await read('a', 'favorites')).fromCache, isTrue);
      await write();
      expect((await read('a', 'favorites')).fromCache, isFalse);
      expect((await read('b', 'favorites')).fromCache, isTrue);
      expect((await read('a', 'other')).fromCache, isTrue);

      final reopened = NetworkEngine(transport: transport, cacheStore: store);
      addTearDown(reopened.close);
      await reopened.invalidateCacheTags(['favorites'], partition: 'a');
      expect((await read('a', 'favorites')).fromCache, isFalse);
    },
  );

  test('progressive NDJSON yields before the response completes', () async {
    final body = StreamController<List<int>>();
    final engine = NetworkEngine(
      transport: FakeTransport(
        (_, _) => NetworkStreamResponse(statusCode: 200, stream: body.stream),
      ),
    );
    addTearDown(engine.close);
    final result = await engine.sendProgressive(
      NetworkRequest('GET', uri),
      NdjsonDecoder(),
    );
    final first = Completer<Object?>();
    final subscription = result.records.listen(first.complete);
    final bytes = utf8.encode('{"city":"Zürich"}\r\n');
    body.add(bytes.sublist(0, 11));
    body.add(bytes.sublist(11));
    const deadline = Duration(seconds: 3);
    expect(
      await first.future.timeout(
        deadline,
        onTimeout: () => throw TimeoutException('Waiting for the first record'),
      ),
      {'city': 'Zürich'},
    );
    await subscription.cancel().timeout(
      deadline,
      onTimeout: () =>
          throw TimeoutException('Cancelling progressive decoding'),
    );
    await body.close().timeout(
      deadline,
      onTimeout: () => throw TimeoutException('Closing the source'),
    );
  });

  test('CSV decodes split quotes and multiline records', () async {
    final bytes = Stream.fromIterable([
      utf8.encode('name,"a"'),
      utf8.encode('"b\nx"\r'),
      utf8.encode('\nlast,'),
    ]);
    expect(await CsvDecoder().bind(bytes).toList(), [
      ['name', 'a"b\nx'],
      ['last', ''],
    ]);
    await expectLater(
      CsvDecoder(maxRowLength: 4).bind(Stream.value(utf8.encode('12345'))),
      emitsError(isA<FormatException>()),
    );
  });

  test(
    'health distinguishes endpoint status from unavailable evidence',
    () async {
      final transport = FakeTransport((request, _) {
        expect(request.method, 'HEAD');
        expect(request.followRedirects, isFalse);
        return response(request.uri == uri ? 204 : 503);
      });
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      final report = await engine.checkHealth(
        [
          NetworkHealthTarget('internet', uri),
          NetworkHealthTarget('api', uri.resolve('/api')),
        ],
        probes: {
          'interface': (_) => HealthProbeStatus.passed,
          'dns': (_) => throw StateError('unknown'),
        },
      );
      expect(
        report.endpoints['internet']?.status,
        NetworkHealthStatus.reachable,
      );
      expect(
        report.endpoints['api']?.status,
        NetworkHealthStatus.unexpectedStatus,
      );
      expect(report.endpoints['api']?.statusCode, 503);
      expect(report.probes, {
        'interface': HealthProbeStatus.passed,
        'dns': HealthProbeStatus.unavailable,
      });
    },
  );

  test('delta synchronizer applies a patch, falls back and retains last good version', () async {
    var full = 0;
    final transport = FakeTransport(
      (request, _) => switch (request.uri.path) {
        '/delta/1' => response(200, '2'),
        '/delta/2' => response(409),
        '/delta/3' => response(200, 'broken'),
        _ => response(200, full++ == 0 ? '1' : '3'),
      },
    );
    final engine = NetworkEngine(transport: transport);
    addTearDown(engine.close);
    final synchronizer = engine.createDeltaSynchronizer(_VersionStrategy());
    expect((await synchronizer.refresh()).value, 1);
    expect((await synchronizer.refresh()).value, 2);
    expect((await synchronizer.refresh()).value, 3);
    await expectLater(synchronizer.refresh(), throwsFormatException);
    expect(synchronizer.current?.version, '3');
    expect(full, 2);
  });
}

Matcher _failure(FailureKind kind) =>
    isA<NetworkFailure>().having((error) => error.kind, 'kind', kind);

class _Codec implements BatchCodec<String, String> {
  @override
  List<int> encode(List<BatchItem<String>> items) =>
      utf8.encode(jsonEncode({for (final item in items) item.id: item.value}));

  @override
  Map<String, String> decode(NetworkResponse response) =>
      (response.json() as Map).cast<String, String>();
}

class _VersionStrategy implements DeltaStrategy<int> {
  @override
  NetworkRequest fullRequest() => NetworkRequest('GET', uri);

  @override
  NetworkRequest deltaRequest(DeltaSnapshot<int> current) =>
      NetworkRequest('GET', uri.resolve('/delta/${current.version}'));

  @override
  DeltaSnapshot<int> decodeFull(NetworkResponse response) =>
      DeltaSnapshot(response.text, int.parse(response.text));

  @override
  DeltaSnapshot<int>? applyDelta(
    DeltaSnapshot<int> current,
    NetworkResponse response,
  ) => response.statusCode == 409 ? null : decodeFull(response);
}
