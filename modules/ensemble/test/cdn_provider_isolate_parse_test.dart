import 'dart:convert';
import 'dart:typed_data';

import 'package:ensemble/framework/definition_providers/cdn_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// The cached manifest is parsed on a background isolate at startup. These
// tests check that it gives the same result as parsing on the UI isolate,
// and that everything it builds can be sent back from the isolate.

Map<String, dynamic> _manifest() => {
      'artifacts': {
        'config': {
          'baseUrl': 'https://api.example.com',
          'useBrowserUrl': 'true',
          'envVariables': {'region': 'eu'},
        },
        'secrets': {'apiKey': 'secret-value'},
        'screens': [
          {
            'id': 'home-id',
            'name': 'Home',
            'isRoot': true,
            'content': '''
View:
  onLoad:
    invokeAPI:
      name: getItems
  body:
    Column:
      children:
        - Text:
            text: \${title}
        - MyWidget:
            inputs:
              label: Hello
API:
  getItems:
    url: \${env.baseUrl}/items
''',
          },
          {
            'id': 'detail-id',
            'name': 'Detail',
            'content': 'View:\n  body:\n    Text:\n      text: Detail\n',
          },
          // Invalid YAML: kept as a null entry, as before.
          {'id': 'broken-id', 'name': 'Broken', 'content': 'a: [unclosed'},
        ],
        'theme': 'Tokens:\n  Colors:\n    primary: 0xFF00FF00\n',
        'widgets': [
          {
            'name': 'MyWidget',
            'content': 'Widget:\n  inputs: [label]\n  body:\n    Text:\n'
                '      text: \${label}\n',
          },
        ],
        'scripts': [
          {'name': 'utils', 'content': 'function add(a, b) { return a + b; }'},
        ],
        'actions': [
          {
            'name': 'refresh',
            'content':
                'Action:\n  body:\n    invokeAPI:\n      name: getItems\n',
          },
        ],
        'translations': [
          {
            'id': 'i18n_en',
            'defaultLocale': true,
            'content': 'i18n_en:\n  greeting: Hello\n',
          },
          {'id': 'i18n_nl_NL', 'content': 'greeting: Hallo\n'},
        ],
      },
    };

Future<void> _cacheManifest(String appId, Object manifest) async {
  SharedPreferences.setMockInitialValues({
    'cdn_provider_state_$appId': <String>['etag', '100', jsonEncode(manifest)],
  });
}

Future<CdnDefinitionProvider> _loadedFromCache(String appId) async {
  await _cacheManifest(appId, _manifest());
  final provider = CdnDefinitionProvider(appId);
  await provider.loadCachedStateForTesting();
  return provider;
}

/// Plain JSON-like copy, so YamlMap and Map compare by content.
dynamic _plain(dynamic value) => jsonDecode(jsonEncode(value));

void main() {
  test('parsing on an isolate matches parsing inline', () async {
    final fromIsolate = await _loadedFromCache('isolate-parse-app');
    final inline = CdnDefinitionProvider('inline-parse-app')
      ..rebuildManifestCacheForTesting(_manifest());

    final cacheA = fromIsolate.artifactCacheForTesting;
    final cacheB = inline.artifactCacheForTesting;
    expect(cacheA.keys.toSet(), cacheB.keys.toSet());
    expect(cacheA.keys, containsAll(['home-id', 'detail-id', 'theme']));
    expect(cacheA['broken-id'], isNull);
    for (final key in cacheB.keys) {
      expect(_plain(cacheA[key]), _plain(cacheB[key]), reason: key);
    }
    expect(fromIsolate.getHomeScreenName(), inline.getHomeScreenName());

    final bundleA = await fromIsolate.getAppBundle();
    final bundleB = await inline.getAppBundle();
    expect(_plain(bundleA.theme), _plain(bundleB.theme));
    expect(_plain(bundleA.resources), _plain(bundleB.resources));
    expect(bundleA.resources, isNotNull);

    expect(fromIsolate.getAppConfig()?.baseUrl, 'https://api.example.com');
    expect(fromIsolate.getAppConfig()?.useBrowserUrl, isTrue);
    expect(fromIsolate.getAppConfig()?.envVariables, {'region': 'eu'});
    expect(fromIsolate.getSecrets()['apiKey'], 'secret-value');
    expect(fromIsolate.getSupportedLanguages(), inline.getSupportedLanguages());
    expect(fromIsolate.lastUpdatedAtForTesting, 100);
  });

  test('a new manifest from the isolate replaces the previous one', () async {
    const appId = 'isolate-replace-app';
    final provider = await _loadedFromCache(appId);
    expect(provider.getSecrets()['apiKey'], 'secret-value');

    await _cacheManifest(appId, {
      'artifacts': {
        'theme': '',
        'screens': [
          {'id': 'other-id', 'name': 'Other', 'content': 'View: {}'},
        ],
      },
    });
    await provider.loadCachedStateForTesting();

    // Only the new screen and the (empty) resources entry, which is always
    // written. Home, app config, secrets and languages from before are gone.
    expect(provider.artifactCacheForTesting.keys.toSet(),
        {'other-id', 'resources'});
    expect(provider.getHomeScreenName(), isNull);
    expect(provider.getAppConfig(), isNull);
    expect(provider.getSecrets().containsKey('apiKey'), isFalse);
    expect(provider.getSupportedLanguages(), isEmpty);
  });

  test('a manifest that fails to parse on the isolate clears the cache',
      () async {
    // No theme makes the parser throw, as before. The error comes back from
    // the isolate and the cached manifest is dropped.
    const appId = 'isolate-error-app';
    await _cacheManifest(appId, {'artifacts': <String, dynamic>{}});
    final provider = CdnDefinitionProvider(appId);
    await provider.loadCachedStateForTesting();

    expect(provider.lastUpdatedAtForTesting, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('cdn_provider_state_$appId'), isNull);
  });

  group('manifest body decoding off the UI isolate', () {
    const json = '{"artifacts":{"theme":""}}';
    // `json`, compressed with the brotli CLI.
    final brotliBytes = Uint8List.fromList(const [
      143, 12, 128, 123, 34, 97, 114, 116, 105, 102, 97, 99, 116, 115, 34, //
      58, 123, 34, 116, 104, 101, 109, 101, 34, 58, 34, 34, 125, 125, 3,
    ]);
    final provider = CdnDefinitionProvider('brotli-app');

    test('decompresses a brotli body', () async {
      final resp = http.Response.bytes(brotliBytes, 200,
          headers: {'content-encoding': 'br'});
      expect(await provider.decodeManifestBodyForTesting(resp), json);
    });

    test('returns a plain body unchanged', () async {
      expect(
          await provider.decodeManifestBodyForTesting(http.Response(json, 200)),
          json);
    });

    test('falls back to the raw body when brotli fails', () async {
      final resp =
          http.Response(json, 200, headers: {'content-encoding': 'br'});
      expect(await provider.decodeManifestBodyForTesting(resp), json);
    });
  });
}
