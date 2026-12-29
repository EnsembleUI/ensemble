import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:network_engine/network_engine.dart';
import 'package:network_engine/src/managed_body.dart';

final uri = Uri.https('example.test', '/resource');

NetworkStreamResponse response(
  int status, [
  String body = '',
  Map<String, String> headers = const {},
]) => NetworkStreamResponse(
  statusCode: status,
  stream: Stream.value(utf8.encode(body)),
  headers: headers,
);

class FakeTransport implements NetworkTransport {
  FakeTransport(
    this.handler, {
    this.capabilities = const TransportCapabilities(),
  });
  final FutureOr<NetworkStreamResponse> Function(NetworkRequest, Future<void>)
  handler;
  final requests = <NetworkRequest>[];
  bool closed = false;
  @override
  final TransportCapabilities capabilities;
  @override
  String get name => 'test';
  @override
  Future<NetworkStreamResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) async {
    requests.add(request);
    return handler(request, abort);
  }

  @override
  Future<void> close() async => closed = true;
}

void main() {
  test('profiling separates preparation, transport and body stages', () async {
    final events = <NetworkDiagnostic>[];
    final engine = NetworkEngine(
      transport: FakeTransport((_, _) => response(200, 'observed')),
      diagnostics: events.add,
    );
    addTearDown(engine.close);
    expect((await engine.get(uri.toString())).text, 'observed');
    final event = events.single;
    expect(event.event, 'request');
    expect(event.bytes, 8);
    expect(
      [
        event.preparationTime,
        event.queueTime,
        event.dispatchTime,
        event.transportHeadersTime,
        event.bodySetupTime,
        event.bodyTime,
        event.finalizationTime,
      ],
      everyElement(
        isA<Duration>().having((value) => value.isNegative, 'negative', false),
      ),
    );
  });

  test(
    'buffered fast path owns bytes without retaining mutable transport chunks',
    () async {
      final source = Uint8List.fromList([1, 2]);
      final body = StreamController<List<int>>(sync: true);
      final listening = Completer<void>();
      body.onListen = listening.complete;
      final transport = FakeTransport(
        (_, _) => NetworkStreamResponse(statusCode: 200, stream: body.stream),
      );
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      final result = engine.get(uri.toString());
      await listening.future;
      body.add(source);
      source[0] = 99;
      body.add(source);
      await body.close();
      final bytes = (await result).bytes;
      expect(bytes, [1, 2, 99, 2]);
      expect(() => bytes[0] = 0, throwsUnsupportedError);
    },
  );

  test(
    'buffered fast path cancels a pending body and releases its slot',
    () async {
      final cancelled = Completer<void>();
      final started = Completer<void>();
      final body = StreamController<List<int>>(
        onListen: started.complete,
        onCancel: cancelled.complete,
      );
      final transport = FakeTransport(
        (request, _) => request.uri == uri
            ? NetworkStreamResponse(statusCode: 200, stream: body.stream)
            : response(200, 'next'),
      );
      final engine = NetworkEngine(transport: transport, maxConcurrent: 1);
      addTearDown(engine.close);
      final token = CancellationToken();
      final first = engine.get(
        uri.toString(),
        options: RequestOptions(cancellation: token),
      );
      final failed = expectLater(
        first,
        throwsA(
          isA<NetworkFailure>().having(
            (failure) => failure.kind,
            'kind',
            FailureKind.cancelled,
          ),
        ),
      );
      await started.future;
      final next = engine.get(uri.replace(path: '/next').toString());
      token.cancel();
      await failed;
      await cancelled.future;
      expect((await next).text, 'next');
      await body.close();
    },
  );

  test(
    'buffered fast path enforces the deadline during body consumption',
    () async {
      final cancelled = Completer<void>();
      final body = StreamController<List<int>>(onCancel: cancelled.complete);
      final transport = FakeTransport(
        (_, _) => NetworkStreamResponse(statusCode: 200, stream: body.stream),
      );
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      await expectLater(
        engine.get(
          uri.toString(),
          options: const RequestOptions(timeout: Duration(milliseconds: 40)),
        ),
        throwsA(
          isA<NetworkFailure>().having(
            (failure) => failure.kind,
            'kind',
            FailureKind.timeout,
          ),
        ),
      );
      await cancelled.future;
      await body.close();
    },
  );

  test(
    'a paused native stream preserves cancellation after the source finishes',
    () async {
      final body = ManagedBody(() async {}, suspend: (_) {});
      final transport = FakeTransport(
        (_, _) =>
            ManagedStreamResponse(body, statusCode: 200, headers: const {}),
      );
      final engine = NetworkEngine(transport: transport, maxConcurrent: 1);
      addTearDown(engine.close);
      final token = CancellationToken();
      final response = await engine.send(
        NetworkRequest(
          'GET',
          uri,
          options: RequestOptions(cancellation: token),
        ),
      );
      final received = Completer<Object>();
      final subscription = response.stream.listen(
        null,
        onError: received.complete,
      );
      subscription.pause();
      body.add([1]);
      body.sourceDone();
      token.cancel();
      await response.cancel!();
      expect(received.isCompleted, isFalse);
      subscription.resume();
      expect(
        await received.future,
        isA<NetworkFailure>().having(
          (failure) => failure.kind,
          'kind',
          FailureKind.cancelled,
        ),
      );
      await subscription.cancel();
    },
  );

  test(
    'five coalesced reads share a request with independent cancellation',
    () async {
      final started = Completer<void>();
      final ready = Completer<NetworkStreamResponse>();
      final transport = FakeTransport((_, _) {
        started.complete();
        return ready.future;
      });
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      final token = CancellationToken();
      final first = engine.get(
        uri.toString(),
        options: RequestOptions(deduplicate: true, cancellation: token),
      );
      final cancelled = expectLater(
        first,
        throwsA(
          isA<NetworkFailure>().having(
            (e) => e.kind,
            'kind',
            FailureKind.cancelled,
          ),
        ),
      );
      final rest = List.generate(
        4,
        (_) => engine.get(
          uri.toString(),
          options: const RequestOptions(deduplicate: true),
        ),
      );
      await started.future;
      await Future<void>.delayed(Duration.zero);
      token.cancel();
      ready.complete(response(200, 'shared'));
      await cancelled;
      expect(
        (await Future.wait(rest)).map((item) => item.text),
        everyElement('shared'),
      );
      expect(transport.requests, hasLength(1));
    },
  );

  test(
    'queued priority is honored and shutdown aborts unconsumed responses',
    () async {
      final transport = FakeTransport((_, _) => response(200, 'stream'));
      final engine = NetworkEngine(transport: transport, maxConcurrent: 1);
      final first = await engine.send(NetworkRequest('GET', uri));
      final slow = engine.get(
        uri.replace(path: '/slow').toString(),
        options: const RequestOptions(priority: RequestPriority.background),
      );
      final urgent = engine.get(
        uri.replace(path: '/urgent').toString(),
        options: const RequestOptions(priority: RequestPriority.critical),
      );
      await Future<void>.delayed(Duration.zero);
      await first.cancel!();
      await Future.wait([slow, urgent]);
      expect(transport.requests.map((request) => request.uri.path), [
        '/resource',
        '/urgent',
        '/slow',
      ]);
      final open = await engine.send(NetworkRequest('GET', uri));
      await engine.close();
      expect(transport.closed, isTrue);
      await expectLater(
        open.stream.drain<void>(),
        throwsA(isA<NetworkFailure>()),
      );
    },
  );

  test(
    'fresh cache hits skip transport and credentials cannot share a partition',
    () async {
      final transport = FakeTransport(
        (request, _) => response(
          200,
          request.headers['authorization'] ?? 'public',
          {'cache-control': 'max-age=60', 'vary': 'authorization'},
        ),
      );
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      const options = RequestOptions(
        cache: CachePolicy(),
        cachePartition: 'account',
      );
      Future<NetworkResponse> read(String token) => engine.get(
        uri.toString(),
        headers: {'authorization': token},
        options: options,
      );
      expect((await read('a')).fromCache, isFalse);
      expect((await read('a')).fromCache, isTrue);
      expect((await read('b')).text, 'b');
      expect(transport.requests, hasLength(2));
    },
  );

  test('cache-only requests do not dispatch after a miss', () async {
    final transport = FakeTransport((_, _) => response(200, 'unexpected'));
    final engine = NetworkEngine(transport: transport);
    addTearDown(engine.close);
    final result = await engine.get(
      uri.toString(),
      headers: {'cache-control': 'only-if-cached'},
      options: const RequestOptions(cache: CachePolicy()),
    );
    expect(result.statusCode, 504);
    expect(transport.requests, isEmpty);
  });

  test('invalidation prevents an already in-flight request from repopulating cache', () async {
    final started = Completer<void>();
    final inFlight = Completer<NetworkStreamResponse>();
    final transport = FakeTransport((request, _) {
      if (!started.isCompleted) {
        started.complete();
        return inFlight.future;
      }
      return response(200, 'new', {'cache-control': 'max-age=60'});
    });
    final engine = NetworkEngine(transport: transport);
    addTearDown(engine.close);
    const options = RequestOptions(cache: CachePolicy());
    final first = engine.get(uri.toString(), options: options);
    await started.future;
    await engine.invalidateCache(uri);
    inFlight.complete(response(200, 'old', {'cache-control': 'max-age=60'}));
    expect((await first).text, 'old');
    expect((await engine.get(uri.toString(), options: options)).text, 'new');
    expect(transport.requests, hasLength(2));
  });

  test('no-cache records revalidate, merge 304 and keep their body', () async {
    var count = 0;
    final transport = FakeTransport((request, _) {
      if (++count == 1) {
        return response(200, 'content', {
          'cache-control': 'no-cache',
          'etag': '"v1"',
        });
      }
      expect(request.headers['if-none-match'], '"v1"');
      return response(304, '', {
        'cache-control': 'max-age=60',
        'x-generation': '2',
      });
    });
    final engine = NetworkEngine(transport: transport);
    addTearDown(engine.close);
    const options = RequestOptions(cache: CachePolicy());
    await engine.get(uri.toString(), options: options);
    final updated = await engine.get(uri.toString(), options: options);
    expect(updated.text, 'content');
    expect(updated.headers['x-generation'], '2');
    expect(
      (await engine.get(uri.toString(), options: options)).fromCache,
      isTrue,
    );
    expect(count, 2);
  });

  test(
    'idempotent retry respects budget and dependency cycles do not dispatch',
    () async {
      final transport = FakeTransport((_, _) => response(503));
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      final request = NetworkRequest(
        'GET',
        uri,
        options: const RequestOptions(
          retry: RetryPolicy(maxAttempts: 2, initialDelay: Duration.zero),
        ),
      );
      expect((await engine.request(request)).statusCode, 503);
      expect(transport.requests, hasLength(2));
      await expectLater(
        engine.runBatch({
          'a': NetworkTask(request, dependsOn: ['a']),
        }),
        throwsArgumentError,
      );
      expect(transport.requests, hasLength(2));
    },
  );

  test('manual cross-origin redirects strip custom credentials and pin requests fail closed', () async {
    final transport = FakeTransport(
      (request, _) => request.uri.host == uri.host
          ? response(302, '', {'location': 'https://other.test/'})
          : response(200),
    );
    final engine = NetworkEngine(transport: transport);
    addTearDown(engine.close);
    await engine.get(
      uri.toString(),
      headers: {'authorization': 'secret', 'x-api-key': 'another'},
    );
    expect(transport.requests.last.headers, isEmpty);
    final pins = PinPolicy({
      uri.host: {base64Encode(Uint8List(32))},
    });
    await expectLater(
      engine.get(uri.toString(), options: RequestOptions(pins: pins)),
      throwsA(
        isA<NetworkFailure>().having((e) => e.kind, 'kind', FailureKind.policy),
      ),
    );
    expect(transport.requests, hasLength(2));
  });

  test(
    'pinned redirect is rejected before send when host is missing',
    () async {
      final transport = FakeTransport((request, _) {
        expect(request.options.pins?.hosts.keys, [uri.host]);
        return response(302, '', {'location': 'https://other.test/'});
      }, capabilities: const TransportCapabilities(publicKeyPinning: true));
      final engine = NetworkEngine(
        transport: transport,
        pinPolicy: PinPolicy({
          uri.host: {base64Encode(Uint8List(32))},
        }),
      );
      addTearDown(engine.close);
      await expectLater(
        engine.get(uri.toString()),
        throwsA(
          isA<NetworkFailure>().having(
            (e) => e.kind,
            'kind',
            FailureKind.policy,
          ),
        ),
      );
      expect(transport.requests, hasLength(1));
    },
  );

  test(
    'package:http facade streams and maps abort to RequestAbortedException',
    () async {
      final opened = Completer<void>();
      final transport = FakeTransport((request, abort) async {
        expect(
          utf8.decode(
            await request.body!.open().expand((bytes) => bytes).toList(),
          ),
          'upload',
        );
        opened.complete();
        await abort;
        throw StateError('aborted');
      }, capabilities: const TransportCapabilities(streamingUpload: true));
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      final abort = Completer<void>();
      final request = http.AbortableStreamedRequest(
        'POST',
        uri,
        abortTrigger: abort.future,
      );
      request.sink.add(utf8.encode('upload'));
      unawaited(request.sink.close());
      final sent = engine.client.send(request);
      final expectation = expectLater(
        sent,
        throwsA(isA<http.RequestAbortedException>()),
      );
      await opened.future;
      abort.complete();
      await expectation;
    },
  );

  test(
    'offline replay retains stable idempotency keys and reacquires credentials',
    () async {
      final store = MemoryNetworkStore();
      final first = NetworkEngine(offlineStore: store);
      final request = NetworkRequest(
        'POST',
        uri,
        body: NetworkBody.bytes([1, 2, 3]),
      );
      await expectLater(
        first.enqueueOffline(request),
        throwsA(isA<NetworkFailure>()),
      );
      final id = await first.enqueueOffline(
        request,
        idempotencyKey: 'stable',
        serverDeduplicates: true,
      );
      await first.close();

      final transport = FakeTransport((request, _) {
        expect(request.headers['authorization'], 'new');
        expect(request.headers['idempotency-key'], 'stable');
        expect(request.body?.bytes, [1, 2, 3]);
        return response(201);
      });
      final restored = NetworkEngine(
        offlineStore: store,
        transport: transport,
        interceptors: [
          (request) =>
              request.withHeaders({...request.headers, 'authorization': 'new'}),
        ],
      );
      addTearDown(restored.close);
      expect((await restored.inspectOffline()).single.id, id);
      expect((await restored.flushOffline()).single.retained, isFalse);
      expect(await restored.inspectOffline(), isEmpty);
    },
  );

  test('SSE carries the last event identifier across a reconnect', () async {
    var count = 0;
    final transport = FakeTransport((request, _) {
      if (++count == 1) {
        return response(200, 'id: item-1\nretry: 0\ndata: first\n\n', {
          'content-type': 'text/event-stream',
        });
      }
      expect(request.headers['last-event-id'], 'item-1');
      return response(200, 'data: second\ndata: line\n\n', {
        'content-type': 'text/event-stream',
      });
    });
    final engine = NetworkEngine(transport: transport);
    addTearDown(engine.close);
    final events = await engine.subscribeSse(uri, maxReconnects: 1).toList();
    expect(events.map((event) => event.data), ['first', 'second\nline']);
  });
}
