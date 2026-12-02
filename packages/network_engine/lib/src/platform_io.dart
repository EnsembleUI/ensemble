import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:cupertino_http/cupertino_http.dart';
import 'package:flutter/widgets.dart';

import 'package:http_parser/http_parser.dart' as parser;

import 'models.dart';
import 'apple_transport.dart';
import 'cronet_transport.dart';
import 'io_transport.dart';
import 'transport.dart';

String get preferredTransportName => Platform.isAndroid
    ? 'cronet'
    : Platform.isIOS || Platform.isMacOS
    ? 'urlsession'
    : 'dart-io';

NetworkTransport createTransport(PlatformTransport kind, bool collectMetrics) =>
    switch (kind) {
      PlatformTransport.automatic => defaultTransport(
        null,
        collectMetrics: collectMetrics,
      ),
      PlatformTransport.dartIo => fallbackTransport(),
      PlatformTransport.urlSession when Platform.isIOS || Platform.isMacOS =>
        _appleTransport(),
      PlatformTransport.cronet when Platform.isAndroid => defaultTransport(
        null,
        collectMetrics: collectMetrics,
      ),
      _ => throw UnsupportedError(
        '${kind.name} is unavailable on this platform.',
      ),
    };

NetworkTransport defaultTransport(
  PinPolicy? pins, {
  bool collectMetrics = true,
}) {
  if (Platform.isAndroid) {
    WidgetsFlutterBinding.ensureInitialized();
    return CronetTransport(pins, collectMetrics: collectMetrics);
  }
  if (Platform.isIOS || Platform.isMacOS) {
    return pins == null ? _appleTransport() : _PinnedAppleTransport(pins);
  }
  return fallbackTransport();
}

class _PinnedAppleTransport implements NetworkTransport {
  _PinnedAppleTransport(this.pins);
  final PinPolicy pins;

  // Separate pools prevent an HTTP/2 or HTTP/3 connection authenticated for
  // one pin set from being coalesced with a host governed by another pin set.
  final _sessions = <String, NetworkTransport>{};

  @override
  String get name => 'urlsession';
  @override
  TransportCapabilities get capabilities => appleCapabilities;

  @override
  Future<NetworkStreamResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) {
    final host = request.uri.host.toLowerCase();
    final allowed = pins.hosts[host];
    if (allowed == null) {
      throw const NetworkFailure(
        FailureKind.policy,
        'No pins are configured for the destination.',
      );
    }
    return _sessions
        .putIfAbsent(host, () => _appleTransport(host: host, allowed: allowed))
        .send(request, abort);
  }

  @override
  Future<void> close() async {
    await Future.wait(_sessions.values.map((session) => session.close()));
    _sessions.clear();
  }
}

NetworkTransport _appleTransport({String? host, Set<String>? allowed}) {
  const dispositionDefault = NSURLSessionAuthChallengeDisposition
      .NSURLSessionAuthChallengePerformDefaultHandling;
  const dispositionReject = NSURLSessionAuthChallengeDisposition
      .NSURLSessionAuthChallengeCancelAuthenticationChallenge;
  const dispositionAccept = NSURLSessionAuthChallengeDisposition
      .NSURLSessionAuthChallengeUseCredential;
  return AppleTransport(
    onChallenge: allowed == null
        ? null
        : (session, task, challenge) {
            final space = challenge.protectionSpace;
            if (space.authenticationMethod !=
                'NSURLAuthenticationMethodServerTrust') {
              return (dispositionDefault, null);
            }
            final trust = space.serverTrust;
            try {
              if (space.host.toLowerCase() == host &&
                  trust != null &&
                  !space.isProxy &&
                  trust.evaluate().trusted &&
                  trust.certificateChain.any(
                    (certificate) => allowed.contains(
                      base64Encode(
                        sha256
                            .convert(_subjectPublicKeyInfo(certificate.der))
                            .bytes,
                      ),
                    ),
                  )) {
                return (dispositionAccept, URLCredential.forTrust(trust));
              }
            } catch (_) {
              // Reject if platform trust or certificate parsing fails.
            }
            return (dispositionReject, null);
          },
  );
}

NetworkTransport fallbackTransport() => IoTransport();

DateTime? parseHttpDate(String value) {
  try {
    return parser.parseHttpDate(value);
  } on FormatException {
    return null;
  }
}

// Extract the complete DER SubjectPublicKeyInfo field from a system-validated
// X.509 certificate, retaining its algorithm identifier and key encoding.
Uint8List _subjectPublicKeyInfo(Uint8List der) {
  (int, int) read(int index, int limit, [int? tag]) {
    if (index + 2 > limit || (tag != null && der[index] != tag)) {
      throw const FormatException('Invalid certificate field.');
    }
    var offset = index + 1;
    var length = der[offset++];
    if (length >= 128) {
      final count = length & 127;
      if (count == 0 || count > 4 || offset + count > limit) {
        throw const FormatException('Invalid certificate length.');
      }
      length = 0;
      for (var i = 0; i < count; i++) {
        length = (length << 8) | der[offset++];
      }
    }
    if (offset + length > limit) {
      throw const FormatException('Truncated certificate.');
    }
    return (offset, offset + length);
  }

  final (outer, end) = read(0, der.length, 0x30);
  final (start, limit) = read(outer, end, 0x30);
  var offset = start;
  if (offset < limit && der[offset] == 0xa0) {
    offset = read(offset, limit, 0xa0).$2;
  }
  for (final tag in [0x02, 0x30, 0x30, 0x30, 0x30]) {
    offset = read(offset, limit, tag).$2;
  }
  return Uint8List.sublistView(der, offset, read(offset, limit, 0x30).$2);
}
