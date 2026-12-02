import 'dart:async';
import 'dart:io';

import 'managed_body.dart';
import 'models.dart';
import 'transport.dart';

/// Adapts Dart IO without passing response chunks through a second controller.
class IoTransport implements NetworkTransport {
  final _client = HttpClient();

  @override
  String get name => 'dart-io';

  @override
  TransportCapabilities get capabilities =>
      const TransportCapabilities(streamingUpload: true);

  @override
  Future<NetworkStreamResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) async {
    final opening = _client.openUrl(request.method, request.uri);
    var aborted = false;
    HttpClientRequest? pending;
    ManagedBody? body;
    final cancelled = const NetworkFailure(
      FailureKind.cancelled,
      'Dart IO request cancelled.',
    );
    unawaited(
      abort.then<void>((_) async {
        aborted = true;
        pending?.abort(cancelled);
        await body?.cancel(cancelled);
      }),
    );
    final outgoing = pending = await opening;
    if (aborted) {
      unawaited(
        outgoing.done.then<void>((_) {}, onError: (Object _, StackTrace _) {}),
      );
      outgoing.abort(cancelled);
      throw cancelled;
    }
    outgoing
      ..followRedirects = request.followRedirects
      ..maxRedirects = request.maxRedirects
      ..persistentConnection = request.persistentConnection;
    request.headers.forEach(outgoing.headers.set);
    if (request.body?.length case final length?) {
      outgoing.contentLength = length;
    } else if (request.body == null &&
        !request.headers.containsKey('content-length')) {
      outgoing.contentLength = 0;
    }

    final incoming = request.body == null
        ? await outgoing.close()
        : (await request.body!.open().pipe(outgoing)) as HttpClientResponse;
    pending = null;
    StreamSubscription<List<int>>? subscription;
    late final ManagedBody payload;
    body = payload = ManagedBody(
      () => (subscription ?? incoming.listen(null)).cancel(),
      suspend: (paused) {
        if (paused) {
          subscription?.pause();
        } else if (subscription case final active?) {
          active.resume();
        } else {
          subscription = incoming.listen(
            payload.add,
            onError: (Object _, StackTrace _) {
              payload.sourceDone(
                const NetworkFailure(
                  FailureKind.transport,
                  'Dart IO response failed.',
                ),
              );
            },
            onDone: payload.sourceDone,
            cancelOnError: true,
          );
        }
      },
    );
    if (aborted) {
      await payload.cancel(cancelled);
      throw cancelled;
    }

    final headers = <String, String>{};
    incoming.headers.forEach((name, values) {
      headers[name] = values.map((value) => value.trimRight()).join(',');
    });
    var url = request.uri;
    for (final redirect in incoming.redirects) {
      url = url.resolveUri(redirect.location);
    }
    return ManagedStreamResponse(
      payload,
      statusCode: incoming.statusCode,
      headers: headers,
      contentLength: incoming.contentLength < 0 ? null : incoming.contentLength,
      url: url,
      isRedirect: incoming.isRedirect,
      reasonPhrase: incoming.reasonPhrase,
      persistentConnection: incoming.persistentConnection,
      ownsChunks: false,
    );
  }

  @override
  Future<void> close() async => _client.close(force: true);
}
