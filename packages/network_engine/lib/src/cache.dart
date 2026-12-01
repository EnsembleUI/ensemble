import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'models.dart';
import 'storage.dart';

const _prefix = 'cache:';

String digest(Object? value) =>
    sha256.convert(utf8.encode(jsonEncode(value))).toString();

bool safeRead(NetworkRequest request) =>
    (request.method == 'GET' || request.method == 'HEAD') &&
    request.body == null;

class HttpCache {
  const HttpCache(this.store, this.maxEntryBytes);
  final NetworkStore store;
  final int maxEntryBytes;

  static String key(NetworkRequest request) {
    final names = request.headers.keys.toList()..sort();
    final identity = digest([
      request.method,
      request.uri.removeFragment().toString(),
      request.options.cachePartition,
      for (final name in names) [name, request.headers[name]],
      if (request.options.cache case final policy? when policy.tags.isNotEmpty)
        (policy.tags.toSet().toList()..sort()),
    ]);
    return '$_prefix$identity';
  }

  static bool eligible(
    NetworkRequest request, {
    required bool ambientCredentials,
  }) {
    if (!safeRead(request) ||
        request.options.cache == null ||
        request.options.pins != null ||
        request.headers.containsKey('range') ||
        request.headers.keys.any((key) => key.startsWith('if-'))) {
      return false;
    }
    final directives = cacheDirectives(request.headers['cache-control']);
    if (directives.containsKey('no-store')) return false;
    return request.options.cachePartition != null ||
        !ambientCredentials &&
            !request.headers.keys.any(
              (header) => const {
                'authorization',
                'cookie',
                'proxy-authorization',
              }.contains(header),
            );
  }

  Future<CacheRecord?> lookup(String key) async {
    final raw = await store.read(key);
    if (raw == null) return null;
    try {
      return CacheRecord.decode(raw);
    } on FormatException {
      await store.remove(key);
      return null;
    } on TypeError {
      await store.remove(key);
      return null;
    }
  }

  Future<void> save(
    String key,
    NetworkRequest request,
    NetworkResponse response,
  ) async {
    final directives = cacheDirectives(response.headers['cache-control']);
    final cacheable =
        response.statusCode == 200 &&
        response.bytes.length <= maxEntryBytes &&
        !directives.containsKey('no-store') &&
        !(directives.containsKey('private') &&
            request.options.cachePartition == null) &&
        !response.headers.containsKey('set-cookie') &&
        !(response.headers['vary']
                ?.split(',')
                .any((name) => name.trim() == '*') ??
            false);
    if (!cacheable) {
      await store.remove(key);
      return;
    }
    final record = CacheRecord(
      response,
      DateTime.now().toUtc(),
      request.uri.removeFragment().toString(),
    );
    final tags = request.options.cache!.tags;
    await store.write(
      key,
      record.encode(
        partition: tags.isEmpty
            ? null
            : _partitionKey(request.options.cachePartition),
        tags: tags,
      ),
    );
  }

  Future<void> invalidate(Uri? uri) async {
    for (final key in await store.keys(_prefix)) {
      if (uri == null ||
          (await lookup(key))?.uri == uri.removeFragment().toString()) {
        await store.remove(key);
      }
    }
  }

  Future<void> invalidateTags(Set<String> tags, String? partition) async {
    final partitionKey = _partitionKey(partition);
    for (final key in await store.keys(_prefix)) {
      final raw = await store.read(key);
      if (raw == null) continue;
      try {
        final record = jsonDecode(raw) as Map<String, dynamic>;
        final dependencies = record['tags'] as List?;
        if (record['partition'] == partitionKey &&
            dependencies != null &&
            dependencies.any(tags.contains)) {
          await store.remove(key);
        }
      } on FormatException {
        await store.remove(key);
      } on TypeError {
        await store.remove(key);
      }
    }
  }

  static String? _partitionKey(String? partition) =>
      partition == null ? null : digest(partition);
}

class CacheRecord {
  CacheRecord(this.response, this.created, this.uri);
  final NetworkResponse response;
  final DateTime created;
  final String uri;

  factory CacheRecord.decode(String raw) {
    final record = jsonDecode(raw) as Map<String, dynamic>;
    return CacheRecord(
      NetworkResponse(
        record['status'] as int,
        base64Decode(record['body'] as String),
        (record['headers'] as Map).cast<String, String>(),
        protocol: record['protocol'] as String?,
        fromCache: true,
      ),
      DateTime.fromMillisecondsSinceEpoch(
        record['created'] as int,
        isUtc: true,
      ),
      record['uri'] as String,
    );
  }

  String encode({required String? partition, required List<String> tags}) =>
      jsonEncode({
        'status': response.statusCode,
        'headers': response.headers,
        'body': base64Encode(response.bytes),
        'protocol': response.protocol,
        'created': created.millisecondsSinceEpoch,
        'uri': uri,
        'partition': ?partition,
        if (tags.isNotEmpty) 'tags': tags,
      });

  Map<String, String?> get directives =>
      cacheDirectives(response.headers['cache-control']);

  Duration age(DateTime? Function(String) parseDate) {
    final date = parseDate(response.headers['date'] ?? '') ?? created;
    final apparent = created.difference(date);
    final ageSeconds = int.tryParse(response.headers['age'] ?? '') ?? 0;
    final reported = Duration(seconds: min(ageSeconds, 2147483647));
    final ageAtReceipt = apparent > reported ? apparent : reported;
    return DateTime.now().toUtc().difference(created) + ageAtReceipt;
  }

  Duration freshness(CachePolicy policy, DateTime? Function(String) parseDate) {
    final maxAge = int.tryParse(directives['max-age'] ?? '');
    final expires = parseDate(response.headers['expires'] ?? '');
    final date = parseDate(response.headers['date'] ?? '') ?? created;
    final server = maxAge != null
        ? Duration(seconds: maxAge)
        : expires?.difference(date);
    final cap = policy.ttl;
    if (server == null) return cap ?? Duration.zero;
    return cap != null && cap < server ? cap : server;
  }

  Duration staleWindow(CachePolicy policy) {
    if (directives.containsKey('must-revalidate') ||
        directives.containsKey('no-cache')) {
      return Duration.zero;
    }
    final server = int.tryParse(directives['stale-while-revalidate'] ?? '');
    return server != null && Duration(seconds: server) < policy.staleFor
        ? Duration(seconds: server)
        : policy.staleFor;
  }

  Map<String, String> validators() => {
    'if-none-match': ?response.headers['etag'],
    'if-modified-since': ?response.headers['last-modified'],
  };
}

Map<String, String?> cacheDirectives(String? value) => {
  for (final directive in (value ?? '').split(','))
    if (directive.trim().isNotEmpty)
      directive.split('=').first.trim().toLowerCase(): directive.contains('=')
          ? directive
                .substring(directive.indexOf('=') + 1)
                .trim()
                .replaceAll('"', '')
          : null,
};
