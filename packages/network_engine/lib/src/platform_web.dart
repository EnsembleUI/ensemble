import 'package:http/browser_client.dart';

import 'package:http_parser/http_parser.dart' as parser;

import 'models.dart';
import 'transport.dart';

String get preferredTransportName => 'fetch';

NetworkTransport createTransport(PlatformTransport kind, bool collectMetrics) =>
    switch (kind) {
      PlatformTransport.automatic ||
      PlatformTransport.fetch => defaultTransport(null),
      _ => throw UnsupportedError('${kind.name} is unavailable on the web.'),
    };

NetworkTransport defaultTransport(
  PinPolicy? pins, {
  bool collectMetrics = true,
}) => HttpTransport(
  BrowserClient(),
  name: 'fetch',
  capabilities: const TransportCapabilities(
    manualRedirects: false,
    ambientCredentials: true,
    protocols: {'http/1.1', 'h2', 'h3'},
  ),
);

NetworkTransport? fallbackTransport() => null;

DateTime? parseHttpDate(String value) {
  try {
    return parser.parseHttpDate(value);
  } on FormatException {
    return null;
  }
}
