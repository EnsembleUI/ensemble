import 'dart:convert';
import 'dart:typed_data';

import 'package:ensemble/framework/assets_service.dart';
import 'package:ensemble/framework/dotenv_bundle.dart';
import 'package:ensemble/util/utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
    LocalAssetsService.localAssets = [];
    LocalAssetsService.bundledAssetPaths.clear();
  });

  group('LocalAssetsService.mergeAssetEnvVariables', () {
    test('keeps app config env variables when there are no asset env sources',
        () {
      expect(
        LocalAssetsService.mergeAssetEnvVariables(
          {
            'remoteLogo': 'https://example.com/logo.png',
            'emptyPrefix': null,
          },
          const [],
        ),
        {
          'remoteLogo': 'https://example.com/logo.png',
          'emptyPrefix': null,
        },
      );
    });

    test('asset env sources override app config env variables', () {
      expect(
        LocalAssetsService.mergeAssetEnvVariables(
          {'logo': 'https://example.com/logo.png'},
          [
            {'logo': 'logo.png'},
          ],
        ),
        {'logo': 'logo.png'},
      );
    });

    test('later asset env sources override earlier ones', () {
      expect(
        LocalAssetsService.mergeAssetEnvVariables(
          {'logo': 'https://example.com/logo.png'},
          [
            {'logo': 'local-logo.png'},
            {'logo': 'bundled-logo.png'},
            {'icon': 'icon.png'},
          ],
        ),
        {
          'logo': 'bundled-logo.png',
          'icon': 'icon.png',
        },
      );
    });

    test('merges parsed dotenv asset content', () {
      expect(
        LocalAssetsService.mergeAssetEnvVariables(
          {'logo': 'https://example.com/logo.png'},
          [
            parseDotEnvBundleContent('''
logo=local-logo.png
icon="icons/app icon.png"
'''),
          ],
        ),
        {
          'logo': 'local-logo.png',
          'icon': 'icons/app icon.png',
        },
      );
    });
  });

  group('LocalAssetsService.initialize', () {
    test('loads .env.assets into provided env variables', () async {
      const String path = 'ensemble/apps/helloApp';
      final Map<String, String> assets = {
        '$path/.env.assets': '''
assets=
logo_svg=logo.svg
''',
        '$path/assets/logo.svg': '<svg></svg>',
      };

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMessageHandler('flutter/assets', (ByteData? message) async {
        final String key = utf8.decode(message!.buffer.asUint8List());
        final String? asset = assets[key];
        if (asset == null) {
          return null;
        }
        final Uint8List encoded = Uint8List.fromList(utf8.encode(asset));
        return ByteData.sublistView(encoded);
      });

      final Map<String, dynamic> envVariables = {
        'apiURL': 'https://dummyjson.com',
      };
      final YamlMap definitions = loadYaml('''
definitions:
  from: local
  local:
    path: $path
''');

      await LocalAssetsService.initialize(envVariables, definitions);

      expect(envVariables, {
        'apiURL': 'https://dummyjson.com',
        'assets': '',
        'logo_svg': 'logo.svg',
      });
      expect(LocalAssetsService.localAssets, contains('logo.svg'));
    });

    test('does not mutate env variables when .env.assets is missing', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMessageHandler('flutter/assets', (_) async => null);

      final Map<String, dynamic> envVariables = {
        'apiURL': 'https://dummyjson.com',
      };
      final YamlMap definitions = loadYaml('''
definitions:
  from: local
  local:
    path: ensemble/apps/missingAssetsApp
''');

      await LocalAssetsService.initialize(envVariables, definitions);

      expect(envVariables, {'apiURL': 'https://dummyjson.com'});
      expect(LocalAssetsService.localAssets, isEmpty);
    });

    test('ignores non-string configuration values while scanning assets',
        () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMessageHandler('flutter/assets', (_) async => null);

      final Map<String, dynamic> envVariables = {
        'remoteLogo': 'https://example.com/logo.png',
        'remote_config_minimum_fetch_interval': 0,
        'featureEnabled': true,
      };
      final YamlMap definitions = loadYaml('''
definitions:
  from: local
  local:
    path: ensemble/apps/configuredAssetsApp
''');

      await LocalAssetsService.initialize(envVariables, definitions);

      expect(envVariables['remote_config_minimum_fetch_interval'], 0);
      expect(envVariables['featureEnabled'], isTrue);
      expect(LocalAssetsService.localAssets, isEmpty);
    });

    for (final provider in ['cdn', 'ensemble', 'remote']) {
      test('loads .env.assets for the $provider provider', () async {
        installAssetBundle({
          'ensemble/.env.assets': '''
logo_svg=logo.svg
''',
          'ensemble/assets/logo.svg': '<svg></svg>',
        });

        final Map<String, dynamic> envVariables = {
          'logo_svg': 'https://cdn.example.com/remote-logo.svg',
          'apiURL': 'https://dummyjson.com',
        };
        final YamlMap definitions = loadYaml('''
definitions:
  from: $provider
  $provider:
    appId: demo-app
''');

        await LocalAssetsService.initialize(envVariables, definitions);

        expect(envVariables['logo_svg'], 'logo.svg');
        expect(envVariables['apiURL'], 'https://dummyjson.com');
        expect(LocalAssetsService.localAssets, contains('logo.svg'));
        expect(
          LocalAssetsService.bundledAssetPaths['logo.svg'],
          'ensemble/assets/logo.svg',
        );
      });
    }

    test('loads a root .env.assets file when no app-scoped file is bundled',
        () async {
      installAssetBundle({
        '.env.assets': '''
icon=icon.png
''',
        'ensemble/assets/icon.png': 'png',
      });

      final Map<String, dynamic> envVariables = <String, dynamic>{};
      final YamlMap definitions = loadYaml('''
definitions:
  from: cdn
  cdn:
    appId: demo-app
''');

      await LocalAssetsService.initialize(envVariables, definitions);

      expect(envVariables['icon'], 'icon.png');
      expect(LocalAssetsService.localAssets, contains('icon.png'));
    });

    test('ensemble/.env.assets overrides the app-scoped and root files',
        () async {
      const String path = 'ensemble/apps/helloApp';
      installAssetBundle({
        '$path/.env.assets': 'logo=from-app.svg',
        '.env.assets': 'logo=from-root.svg',
        'ensemble/.env.assets': 'logo=from-ensemble.svg',
        'ensemble/assets/from-ensemble.svg': '<svg></svg>',
      });

      final Map<String, dynamic> envVariables = {
        'logo': 'https://cdn.example.com/studio.svg',
      };
      final YamlMap definitions = loadYaml('''
definitions:
  from: cdn
  local:
    path: $path
  cdn:
    appId: demo-app
''');

      await LocalAssetsService.initialize(envVariables, definitions);

      expect(envVariables['logo'], 'from-ensemble.svg');
      expect(
        LocalAssetsService.bundledAssetPaths['from-ensemble.svg'],
        'ensemble/assets/from-ensemble.svg',
      );
    });

    test('finds an app-directory asset when definitions come from cdn',
        () async {
      const String path = 'ensemble/apps/helloApp';
      installAssetBundle({
        '$path/.env.assets': '''
logo_svg=logo.svg
''',
        '$path/assets/logo.svg': '<svg></svg>',
      });

      final Map<String, dynamic> envVariables = {
        'logo_svg': 'https://cdn.example.com/logo.svg',
      };
      final YamlMap definitions = loadYaml('''
definitions:
  from: cdn
  local:
    path: $path/
  cdn:
    appId: demo-app
''');

      await LocalAssetsService.initialize(envVariables, definitions);

      expect(envVariables['logo_svg'], 'logo.svg');
      expect(
        LocalAssetsService.bundledAssetPaths['logo.svg'],
        '$path/assets/logo.svg',
      );
      expect(Utils.getLocalAssetFullPath('logo.svg'), '$path/assets/logo.svg');
    });

    test('prefers ensemble/assets over the app directory for remote providers',
        () async {
      const String path = 'ensemble/apps/helloApp';
      installAssetBundle({
        'ensemble/.env.assets': 'logo=logo.svg',
        'ensemble/assets/logo.svg': 'shared',
        '$path/assets/logo.svg': 'app',
      });

      final Map<String, dynamic> envVariables = <String, dynamic>{};
      final YamlMap definitions = loadYaml('''
definitions:
  from: ensemble
  local:
    path: $path
  ensemble:
    appId: demo-app
''');

      await LocalAssetsService.initialize(envVariables, definitions);

      expect(
        LocalAssetsService.bundledAssetPaths['logo.svg'],
        'ensemble/assets/logo.svg',
      );
    });

    test('does not throw when a non-local provider has no local path',
        () async {
      installAssetBundle({
        'ensemble/assets/logo.png': 'png',
      });

      final Map<String, dynamic> envVariables = {
        'logo': 'https://cdn.example.com/logo.png',
        'fetchInterval': 0,
        'enabled': true,
      };
      final YamlMap definitions = loadYaml('''
definitions:
  from: cdn
  cdn:
    appId: demo-app
''');

      await LocalAssetsService.initialize(envVariables, definitions);

      expect(envVariables['fetchInterval'], 0);
      expect(envVariables['enabled'], isTrue);
      expect(LocalAssetsService.localAssets, contains('logo.png'));
      expect(
        LocalAssetsService.bundledAssetPaths['logo.png'],
        'ensemble/assets/logo.png',
      );
    });

    test('local provider keeps using only the app asset directory', () async {
      const String path = 'ensemble/apps/helloApp';
      installAssetBundle({
        'ensemble/assets/logo.svg': '<svg></svg>',
      });

      final Map<String, dynamic> envVariables = {
        'logo': 'logo.svg',
      };
      final YamlMap definitions = loadYaml('''
definitions:
  from: local
  local:
    path: $path
''');

      await LocalAssetsService.initialize(envVariables, definitions);

      expect(LocalAssetsService.localAssets, isEmpty);
    });
  });
}

void installAssetBundle(Map<String, String> assets) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (ByteData? message) async {
    final String key = utf8.decode(message!.buffer.asUint8List());
    final String? asset = assets[key];
    if (asset == null) {
      return null;
    }
    final Uint8List encoded = Uint8List.fromList(utf8.encode(asset));
    return ByteData.sublistView(encoded);
  });
}
