@TestOn('vm')
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_engine/network_engine.dart';

import 'support/storage_keys.dart';

void main() {
  test(
    'resumes a validated partial file against an actual HTTP server',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'network-engine-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final bytes = Uint8List.fromList(
        List.generate(256 * 1024, (i) => i % 256),
      );
      server.listen((request) async {
        expect(request.headers.value('range'), 'bytes=12-');
        expect(request.headers.value('if-range'), '"fixture"');
        request.response
          ..statusCode = 206
          ..contentLength = bytes.length - 12
          ..headers.set('etag', '"fixture"')
          ..headers.set(
            'content-range',
            'bytes 12-${bytes.length - 1}/${bytes.length}',
          )
          ..add(Uint8List.sublistView(bytes, 12));
        await request.response.close();
      });

      final adapter = NetworkEngine();
      addTearDown(adapter.close);
      if (Platform.isMacOS) {
        expect(adapter.transportName, 'urlsession');
      } else {
        expect(adapter.transportName, 'dart-io');
      }
      final uri = Uri.http('127.0.0.1:${server.port}', '/asset');
      final path = '${directory.path}/asset';
      final target = fileDownloadTarget(path);
      await target.write(Stream.value(bytes.sublist(0, 12)), append: false);
      await target.setResumeInfo(uri.toString(), '"fixture"');
      await adapter.download(
        url: uri,
        destination: target,
        resumable: true,
        sha256: sha256.convert(bytes).toString(),
      );
      expect(await File(path).readAsBytes(), bytes);
      expect(await target.partialLength(), 0);
    },
  );

  test(
    'streams an upload and returns progress without buffering its source',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final chunk = Uint8List(16 * 1024);
      const chunks = 24;
      final total = chunk.length * chunks;
      server.listen((request) async {
        var received = 0;
        await for (final bytes in request) {
          received += bytes.length;
        }
        request.response.write(received);
        await request.response.close();
      });

      Stream<List<int>> source() async* {
        for (var index = 0; index < chunks; index++) {
          yield chunk;
        }
      }

      final engine = NetworkEngine();
      addTearDown(engine.close);
      final progress = <TransferProgress>[];
      final uploaded = await engine.upload(
        NetworkRequest('POST', Uri.http('127.0.0.1:${server.port}', '/upload')),
        source(),
        length: total,
        onProgress: progress.add,
      );
      final response = await uploaded.stream.expand((bytes) => bytes).toList();
      expect(String.fromCharCodes(response), '$total');
      expect(progress.last.bytes, total);
      expect(progress.last.fraction, 1);
    },
  );

  test(
    'Dart IO shares the native stream and cancels unconsumed bodies',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response
          ..headers.set('x-fixture', 'true')
          ..write('body');
        await request.response.close();
      });
      final uri = Uri.http('127.0.0.1:${server.port}', '/');
      final engine = NetworkEngine(
        transport: createPlatformTransport(kind: PlatformTransport.dartIo),
      );
      addTearDown(engine.close);
      expect((await engine.get(uri.toString())).text, 'body');
      final response = await engine.send(NetworkRequest('GET', uri));
      expect(response.headers['x-fixture'], 'true');
      final error = expectLater(
        response.stream.drain<void>(),
        throwsA(
          isA<NetworkFailure>().having(
            (failure) => failure.kind,
            'kind',
            FailureKind.closed,
          ),
        ),
      );
      await engine.close();
      await error;
    },
  );

  test('persistent queue survives reopening the filesystem store', () async {
    final directory = await Directory.systemTemp.createTemp('network-engine-');
    addTearDown(() => directory.delete(recursive: true));
    final keys = TestStorageKeys();
    Future<NetworkPersistence> configuration() async =>
        NetworkPersistence.encrypted(
          await openNetworkStore(directory.path),
          namespace: 'offline-integration',
          keys: keys,
        );
    final engine = NetworkEngine(offlinePersistence: await configuration());
    final item = await engine.enqueueOffline(
      NetworkRequest('GET', Uri.https('example.test')),
    );
    await engine.close();
    final restored = NetworkEngine(offlinePersistence: await configuration());
    addTearDown(restored.close);
    expect((await restored.inspectOffline()).single.id, item);
    await restored.cancelOffline(item);
    expect(await restored.inspectOffline(), isEmpty);
  });

  test(
    'a non-UTF8 offline record is rejected without blocking the queue',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'network-engine-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final store = await openNetworkStore(directory.path);
      final events = <NetworkDiagnostic>[];
      final engine = NetworkEngine(
        offlinePersistence: NetworkPersistence.encrypted(
          store,
          namespace: 'offline-corruption',
          keys: TestStorageKeys(),
        ),
        diagnostics: events.add,
      );
      addTearDown(engine.close);
      await engine.enqueueOffline(
        NetworkRequest('GET', Uri.https('example.test')),
      );
      final file = (await directory.list().toList()).whereType<File>().single;
      await file.writeAsBytes([0xff, 0xfe]);

      expect(await engine.inspectOffline(), isEmpty);
      expect(await store.keys(''), isEmpty);
      expect(events.single.event, 'offline-record-rejected');
    },
  );

  test('connects to a local WebSocket and closes cleanly', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.transform(WebSocketTransformer()).listen((socket) {
      socket.listen(socket.add);
    });
    final engine = NetworkEngine();
    addTearDown(engine.close);
    final session = engine.connectWebSocket(
      Uri.parse('ws://127.0.0.1:${server.port}'),
    );
    await session.states.firstWhere((state) => state == SocketState.open);
    final message = session.messages.first;
    session.send('ping');
    expect(await message, 'ping');
    await session.close();
    expect(session.state, SocketState.closed);
  });
}
