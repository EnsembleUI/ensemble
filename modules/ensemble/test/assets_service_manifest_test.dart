import 'dart:convert';

import 'package:ensemble/framework/assets_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// The bundle scan must find the same assets as before, but must not read the
/// bytes of files the asset list already names.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final YamlMap definitions = loadYaml('''
definitions:
  from: ensemble
''');

  late List<String> loadedKeys;

  void mockBundle({required Map<String, String> files, List<String>? listed}) {
    loadedKeys = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (ByteData? message) async {
      final String key = utf8.decode(message!.buffer.asUint8List());
      loadedKeys.add(key);
      if (key == 'AssetManifest.bin' && listed != null) {
        return const StandardMessageCodec().encodeMessage({
          for (final String asset in listed)
            asset: [
              {'asset': asset}
            ],
        });
      }
      final String? content = files[key];
      if (content == null) return null;
      return ByteData.sublistView(Uint8List.fromList(utf8.encode(content)));
    });
  }

  setUp(() {
    rootBundle.clear();
    LocalAssetsService.reset();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
    rootBundle.clear();
    LocalAssetsService.reset();
  });

  final Map<String, dynamic> env = {
    'hero': 'https://cdn.example.com/hero_wide.jpg?alt=media',
    'logo': 'https://cdn.example.com/logo.png',
    'remoteOnly': 'https://cdn.example.com/not_bundled.png',
    'flag': true,
  };

  test('listed assets are found without reading their bytes', () async {
    mockBundle(
      files: {
        'ensemble/assets/hero_wide.jpg': 'big image',
        'ensemble/assets/logo.png': 'logo',
      },
      listed: ['ensemble/assets/hero_wide.jpg', 'ensemble/assets/logo.png'],
    );

    await LocalAssetsService.initialize(Map.of(env), definitions);

    expect(LocalAssetsService.localAssets,
        unorderedEquals(['hero_wide.jpg', 'logo.png']));
    expect(LocalAssetsService.bundledAssetPaths['hero_wide.jpg'],
        'ensemble/assets/hero_wide.jpg');
    expect(loadedKeys, isNot(contains('ensemble/assets/hero_wide.jpg')));
    expect(loadedKeys, isNot(contains('ensemble/assets/logo.png')));
  });

  test('a file not in the asset list is still checked by loading it', () async {
    mockBundle(
      files: {
        'ensemble/assets/hero_wide.jpg': 'big image',
        'ensemble/assets/logo.png': 'logo',
      },
      listed: ['ensemble/assets/hero_wide.jpg'],
    );

    await LocalAssetsService.initialize(Map.of(env), definitions);

    expect(LocalAssetsService.localAssets,
        unorderedEquals(['hero_wide.jpg', 'logo.png']));
    expect(loadedKeys, contains('ensemble/assets/logo.png'));
    expect(loadedKeys, isNot(contains('ensemble/assets/hero_wide.jpg')));
  });

  test('without an asset list, every candidate is loaded as before', () async {
    mockBundle(
      files: {
        'ensemble/assets/hero_wide.jpg': 'big image',
        'ensemble/assets/logo.png': 'logo',
      },
    );

    await LocalAssetsService.initialize(Map.of(env), definitions);

    expect(LocalAssetsService.localAssets,
        unorderedEquals(['hero_wide.jpg', 'logo.png']));
    expect(loadedKeys, contains('ensemble/assets/hero_wide.jpg'));
    expect(loadedKeys, contains('ensemble/assets/logo.png'));
  });
}
