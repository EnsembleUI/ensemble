import 'dart:async';

import 'package:cupertino_http/cupertino_http.dart';
import 'package:objective_c/objective_c.dart';

import 'managed_body.dart';
import 'models.dart';
import 'transport.dart';

const appleCapabilities = TransportCapabilities(
  streamingUpload: true,
  publicKeyPinning: true,
  protocols: {'http/1.1', 'h2', 'h3'},
);

class AppleTransport implements NetworkTransport {
  AppleTransport({this.onChallenge})
    : _session = URLSession.sessionWithConfiguration(
        URLSessionConfiguration.ephemeralSessionConfiguration()
          ..cache = null
          ..httpShouldSetCookies = false,
      );

  final OnChallenge? onChallenge;
  final URLSession _session;
  final _active = <Future<void> Function()>{};

  @override
  String get name => 'urlsession';

  @override
  TransportCapabilities get capabilities => appleCapabilities;

  @override
  Future<NetworkStreamResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) => autoReleasePool(() {
    final outgoing = MutableURLRequest.fromUrl(request.uri)
      ..httpMethod = request.method;
    request.headers.forEach(
      (name, value) => outgoing.setValueForHttpHeaderField(name, value),
    );
    NSInputStream? upload;
    if (request.body case final body?) {
      if (body.bytes case final bytes?) {
        final data = bytes.toNSData();
        outgoing.httpBody = data;
        data.ref.release();
      } else {
        upload = body.open().toNSInputStream();
        outgoing.httpBodyStream = upload;
        if (body.length case final length?) {
          outgoing.setValueForHttpHeaderField('Content-Length', '$length');
        }
      }
    }

    final task = _session.dataTaskWithRequest(outgoing)
      ..prefersIncrementalDelivery = true;
    final headers = Completer<NetworkStreamResponse>();
    final done = Completer<void>();
    var suspended = false;
    var cancelled = false;
    const earlyBodyLimit = 16 * 1024;
    var canReadAhead = false;
    var readAhead = 0;
    URLSessionTaskTransactionMetrics? metrics;

    void syncSuspension(bool pause) {
      if (suspended == pause || done.isCompleted || cancelled) return;
      suspended = pause;
      if (pause) {
        task.suspend();
      } else {
        task.resume();
      }
    }

    Future<void> cancel() async {
      if (!done.isCompleted && !cancelled) {
        cancelled = true;
        task.cancel();
      }
      await done.future;
    }

    final body = ManagedBody(cancel, suspend: syncSuspension);
    _active.add(cancel);

    task.taskDelegate = URLSessionTask.delegate(
      onChallenge: onChallenge,
      onRedirect: (session, task, response, redirect) => null,
      onResponse: (session, task, response) {
        if (cancelled || response is! HTTPURLResponse) {
          return NSURLSessionResponseDisposition.NSURLSessionResponseCancel;
        }
        final values = response.allHeaderFields.map(
          (name, value) => MapEntry(name.toLowerCase(), value),
        );
        final status = response.statusCode;
        final length = response.expectedContentLength;
        canReadAhead =
            length >= 0 &&
            length <= earlyBodyLimit &&
            (values['content-encoding'] == null ||
                values['content-encoding'] == 'identity');
        // Let small identity responses complete without a suspend/resume.
        // Unknown or large bodies wait for the consumer.
        if (!canReadAhead &&
            !const {204, 304}.contains(status) &&
            request.method != 'HEAD') {
          syncSuspension(true);
        }
        if (!headers.isCompleted) {
          headers.complete(
            ManagedStreamResponse(
              body,
              statusCode: status,
              headers: values,
              contentLength: response.expectedContentLength < 0
                  ? null
                  : response.expectedContentLength,
              url: request.uri,
              isRedirect: const {301, 302, 303, 307, 308}.contains(status),
              completionMetrics: () => TransportMetrics(
                protocol: metrics?.networkProtocolName,
                reused: metrics?.reusedConnection,
              ),
            ),
          );
        }
        return NSURLSessionResponseDisposition.NSURLSessionResponseAllow;
      },
      onData: (session, task, data) {
        if (cancelled) return;
        final bytes = data.toList();
        if (canReadAhead && !body.hasListener) {
          readAhead += bytes.length;
          if (readAhead >= earlyBodyLimit) syncSuspension(true);
        }
        body.add(bytes);
      },
      onMetrics: (session, task, result) {
        metrics = result.transactionMetrics.lastOrNull;
      },
      onComplete: (session, task, error) {
        if (upload?.streamStatus != NSStreamStatus.NSStreamStatusClosed) {
          upload?.close();
        }
        final failure = error != null || !headers.isCompleted
            ? NetworkFailure(
                cancelled ? FailureKind.cancelled : FailureKind.transport,
                cancelled
                    ? 'URLSession request cancelled.'
                    : 'URLSession request failed.',
              )
            : null;
        if (!headers.isCompleted) headers.completeError(failure!);
        _active.remove(cancel);
        done.complete();
        body.sourceDone(failure);
      },
    );
    unawaited(abort.then((_) => cancel()));
    task.resume();
    return headers.future;
  });

  @override
  Future<void> close() async {
    await Future.wait(_active.toList().map((cancel) => cancel()));
    _session.finishTasksAndInvalidate();
  }
}
