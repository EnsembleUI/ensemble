import 'dart:io';
import 'dart:typed_data';

Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 8088 : int.parse(args.first);
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('Lab endpoint: http://127.0.0.1:${server.port}/bytes/1024');
  final chunk = Uint8List(64 * 1024);
  var sequence = 0;
  server.listen((request) async {
    final response = request.response;
    response.headers.set('access-control-allow-origin', '*');
    response.headers.set(
      'access-control-expose-headers',
      'etag, last-modified, age, content-range, x-lab-protocol',
    );
    final (
      latency,
      jitter,
      rate,
    ) = switch (request.uri.queryParameters['profile']) {
      'mobile' => (45, 20, 6 * 1024 * 1024),
      'constrained' => (140, 50, 768 * 1024),
      _ => (0, 0, 0),
    };
    if (latency > 0) {
      final extra = (++sequence * 17) % (jitter + 1);
      await Future<void>.delayed(Duration(milliseconds: latency + extra));
    }
    final segments = request.uri.pathSegments;
    final bytes = segments.length == 2 && segments.first == 'bytes'
        ? int.tryParse(segments.last)
        : null;
    if (bytes == null || bytes < 0 || bytes > 1024 * 1024 * 1024) {
      response.statusCode = 404;
      await response.close();
      return;
    }
    response.headers.set('cache-control', 'max-age=60');
    response.contentLength = bytes;
    try {
      await response.addStream(_body(chunk, bytes, rate));
      await response.close();
    } on Exception {
      // The caller may cancel a transfer.
    }
  });
}

Stream<List<int>> _body(Uint8List chunk, int bytes, int rate) async* {
  final elapsed = rate == 0 ? null : (Stopwatch()..start());
  for (var sent = 0; sent < bytes;) {
    final length = (bytes - sent).clamp(0, chunk.length);
    sent += length;
    if (elapsed != null) {
      final delay =
          Duration(microseconds: sent * 1000000 ~/ rate) - elapsed.elapsed;
      if (delay > Duration.zero) await Future<void>.delayed(delay);
    }
    yield length == chunk.length
        ? chunk
        : Uint8List.sublistView(chunk, 0, length);
  }
}
