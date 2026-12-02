import 'dart:async';

import 'package:flutter/services.dart';

import 'models.dart';
import 'transport.dart';

class CronetTransport implements NetworkTransport {
  CronetTransport(this.pins, {required this.collectMetrics})
    : _owner = 'engine-${_nextOwner++}';
  static int _nextOwner = 0;
  static const _channel = MethodChannel('com.ensembleui.network_engine/cronet');

  final PinPolicy? pins;
  final bool collectMetrics;
  final String _owner;
  int _nextRequest = 0;

  @override
  String get name => 'cronet';

  @override
  TransportCapabilities get capabilities => TransportCapabilities(
    publicKeyPinning: pins != null,
    protocols: {'http/1.1', 'h2', 'h3'},
  );

  @override
  Future<NetworkStreamResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) async {
    final details = {'owner': _owner, 'id': '$_owner-${_nextRequest++}'};
    var finished = false;
    Future<void> cancel() async {
      if (finished) return;
      finished = true;
      await _channel.invokeMethod<void>('cancel', details);
    }

    unawaited(abort.then((_) => cancel()).onError((Object _, _) {}));
    final Map<Object?, Object?> response;
    try {
      response = (await _channel.invokeMapMethod<Object?, Object?>('open', {
        ...details,
        'url': request.uri.toString(),
        'method': request.method,
        'headers': request.headers,
        'priority': request.options.priority.index,
        'metrics': collectMetrics,
        'body': request.body?.bytes,
        'pins': (pins?.hosts ?? const <String, Set<String>>{}).map(
          (host, hashes) => MapEntry(host, hashes.toList()),
        ),
      }))!;
    } on PlatformException catch (error) {
      finished = true;
      if (error.code == 'cronet-unavailable' && pins == null) {
        throw const TransportUnavailable();
      }
      throw NetworkFailure(
        pins == null ? FailureKind.transport : FailureKind.policy,
        'Cronet could not establish a trusted connection.',
      );
    } on MissingPluginException {
      if (pins == null) throw const TransportUnavailable();
      throw const NetworkFailure(
        FailureKind.policy,
        'Pinned Cronet is unavailable.',
      );
    }
    final headers = (response['headers'] as Map).cast<String, String>();
    final protocol = response['protocol'] as String?;
    final redirect = response['redirect'] == true;

    TransportMetrics metrics = const TransportMetrics();
    Stream<List<int>> body() async* {
      if (redirect) return;
      try {
        while (!finished) {
          final next = await _channel.invokeMethod<Object>('read', details);
          if (next is Uint8List) {
            yield next;
            continue;
          }
          if (next is Map) {
            Duration? duration(String field) {
              final value = next[field] as int?;
              return value == null ? null : Duration(milliseconds: value);
            }

            metrics = TransportMetrics(
              reused: next['reused'] as bool?,
              dns: duration('dns'),
              tcp: duration('tcp'),
              tls: duration('tls'),
            );
          }
          finished = true;
          return;
        }
      } finally {
        await cancel();
      }
    }

    return NetworkStreamResponse(
      statusCode: response['status'] as int,
      reasonPhrase: response['reason'] as String?,
      headers: headers,
      stream: body(),
      isRedirect: redirect,
      protocol: (protocol == null || protocol.isEmpty || protocol == 'unknown')
          ? null
          : protocol,
      contentLength: redirect
          ? 0
          : int.tryParse(headers['content-length'] ?? ''),
      url: request.uri,
      cancel: cancel,
      completionMetrics: collectMetrics ? () => metrics : null,
    );
  }

  @override
  Future<void> close() =>
      _channel.invokeMethod<void>('close', {'owner': _owner});
}
