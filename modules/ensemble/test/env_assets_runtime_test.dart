import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:ensemble/ensemble.dart';
import 'package:ensemble/framework/assets_service.dart';
import 'package:ensemble/framework/config.dart';
import 'package:ensemble/framework/definition_providers/provider.dart';
import 'package:ensemble/util/utils.dart';
import 'package:ensemble/widget/image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import 'widget/test_utils.dart';

/// 1x1 PNG. Image.asset has to decode real bytes, not a text stand-in.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    LocalAssetsService.reset();
    rootBundle.clear();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
    rootBundle.clear();
    LocalAssetsService.reset();
  });

  for (final provider in ['cdn', 'ensemble', 'remote']) {
    testWidgets(
        '$provider .env.assets overrides provider env and the image uses the bundle',
        (tester) async {
      installAssets({
        'ensemble/.env.assets': text('''
logo=logo.png
apiURL=https://from-assets.example
extra=extra.png
'''),
        'ensemble/assets/logo.png': _png,
        'ensemble/assets/extra.png': _png,
      });

      final YamlMap definitions = loadYaml('''
definitions:
  from: $provider
  $provider:
    appId: demo-app
''') as YamlMap;
      final UserAppConfig appConfig = UserAppConfig(envVariables: {
        'logo': 'https://cdn.example.com/remote-logo.png',
        'fetchInterval': 0,
      });
      await startLikeRuntime(
        definitions,
        appConfig: appConfig,
        envOverrides: {'apiURL': 'https://from-yaml.example'},
      );

      expect(EnvConfig().getProperty('logo'), 'logo.png');
      expect(EnvConfig().getProperty('extra'), 'extra.png');
      expect(EnvConfig().getProperty('apiURL'), 'https://from-yaml.example');
      expect(EnvConfig().getProperty('fetchInterval'), 0);
      expect(Utils.isAssetAvailableLocally('logo.png'), isTrue);
      expect(Utils.isAssetAvailableLocally('remote-logo.png'), isFalse);
      expect(
        Utils.getLocalAssetFullPath('logo.png'),
        'ensemble/assets/logo.png',
      );
      expect(await rootBundle.load('ensemble/assets/logo.png'), isNotNull);

      await expectLocalImage(tester, 'logo.png', 'ensemble/assets/logo.png');
      await expectLocalImage(
        tester,
        'https://cdn.example.com/extra.png?cache=1',
        'ensemble/assets/extra.png',
      );
      await expectNetworkImage(tester, 'https://cdn.example.com/missing.png');
    });
  }

  testWidgets(
      'cdn uses an app-directory asset when ensemble/assets does not have it',
      (tester) async {
    const String path = 'ensemble/apps/helloApp';
    installAssets({
      '$path/.env.assets': text('logo=logo.png'),
      '$path/assets/logo.png': _png,
    });

    final YamlMap definitions = loadYaml('''
definitions:
  from: cdn
  local:
    path: $path
  cdn:
    appId: demo-app
''') as YamlMap;
    await startLikeRuntime(
      definitions,
      appConfig: UserAppConfig(envVariables: {
        'logo': 'https://cdn.example.com/studio-logo.png',
      }),
    );

    expect(EnvConfig().getProperty('logo'), 'logo.png');
    await expectLocalImage(tester, 'logo.png', '$path/assets/logo.png');
  });

  testWidgets('local provider keeps the app directory and a null env map',
      (tester) async {
    const String path = 'ensemble/apps/helloApp';
    installAssets({
      '$path/.env.assets': text('logo=logo.png'),
      '$path/assets/logo.png': _png,
      'ensemble/assets/logo.png': _png,
    });

    final YamlMap definitions = loadYaml('''
definitions:
  from: local
  local:
    path: $path
''') as YamlMap;
    final UserAppConfig appConfig = UserAppConfig();
    await startLikeRuntime(definitions, appConfig: appConfig);

    expect(appConfig.envVariables, isNotNull);
    expect(EnvConfig().getProperty('logo'), 'logo.png');
    await expectLocalImage(tester, 'logo.png', '$path/assets/logo.png');
  });

  testWidgets('asset env is still readable when the provider has no app config',
      (tester) async {
    installAssets({
      'ensemble/.env.assets': text('''
logo=logo.png
apiURL=https://from-assets.example
'''),
      'ensemble/assets/logo.png': _png,
    });
    final YamlMap definitions = loadYaml('''
definitions:
  from: cdn
  cdn:
    appId: demo-app
''') as YamlMap;
    await startLikeRuntime(
      definitions,
      envOverrides: {'apiURL': 'https://from-yaml.example'},
    );

    expect(EnvConfig().getProperty('logo'), 'logo.png');
    expect(EnvConfig().getProperty('apiURL'), 'https://from-yaml.example');
    await expectLocalImage(tester, 'logo.png', 'ensemble/assets/logo.png');
  });

  testWidgets(
      'missing .env.assets leaves provider env and network images alone',
      (tester) async {
    installAssets(const {});
    final YamlMap definitions = loadYaml('''
definitions:
  from: remote
  remote:
    path: https://definitions.example/
    appHome: Home
''') as YamlMap;
    final UserAppConfig appConfig = UserAppConfig(envVariables: {
      'logo': 'https://cdn.example.com/logo.png',
      'fetchInterval': 0,
    });
    await startLikeRuntime(definitions, appConfig: appConfig);

    expect(EnvConfig().getProperty('logo'), 'https://cdn.example.com/logo.png');
    expect(EnvConfig().getProperty('fetchInterval'), 0);
    expect(LocalAssetsService.localAssets, isEmpty);
    await expectNetworkImage(tester, 'https://cdn.example.com/logo.png');
  });
}

Future<void> startLikeRuntime(
  YamlMap definitions, {
  UserAppConfig? appConfig,
  Map<String, dynamic> envOverrides = const {},
}) async {
  final EnsembleConfig config = EnsembleConfig(
    definitionProvider: _ConfigProvider(appConfig),
    envOverrides: Map<String, dynamic>.from(envOverrides),
  );
  Ensemble().setEnsembleConfig(config);
  Ensemble().applyEnvironmentOverrides(config, envOverrides);
  await Ensemble().initializeLocalAssets(definitions);
}

Future<void> expectLocalImage(
    WidgetTester tester, String source, String assetPath) async {
  final EnsembleImage image = EnsembleImage();
  image.setProperty('source', source);
  await tester.pumpWidget(TestUtils.wrapTestWidgetWithScope(image));
  await tester.pump();

  expect(find.byType(CachedNetworkImage), findsNothing);
  expect(
    find.byWidgetPredicate((Widget widget) =>
        widget is Image &&
        widget.image is AssetImage &&
        (widget.image as AssetImage).assetName == assetPath),
    findsOneWidget,
  );
}

Future<void> expectNetworkImage(WidgetTester tester, String source) async {
  final EnsembleImage image = EnsembleImage();
  image.setProperty('source', source);
  await tester.pumpWidget(TestUtils.wrapTestWidgetWithScope(image));

  expect(find.byType(CachedNetworkImage), findsOneWidget);
  expect(
    tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage)).imageUrl,
    source,
  );
}

void installAssets(Map<String, Uint8List> assets) {
  final Map<String, Uint8List> bundled = {
    ...assets,
    'packages/ensemble/pubspec.yaml': text('version: 0.0.0\n'),
    'AssetManifest.bin': assetManifestBin(assets.keys),
  };
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (ByteData? message) async {
    final String key = utf8.decode(message!.buffer.asUint8List());
    final Uint8List? asset = bundled[key];
    if (asset == null) return null;
    return ByteData.sublistView(asset);
  });
}

Uint8List assetManifestBin(Iterable<String> keys) {
  final Map<String, List<Map<String, Object?>>> manifest = {
    for (final String key in keys)
      key: <Map<String, Object?>>[
        <String, Object?>{'asset': key},
      ],
  };
  final ByteData data = const StandardMessageCodec().encodeMessage(manifest)!;
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

Uint8List text(String value) => Uint8List.fromList(utf8.encode(value));

class _ConfigProvider extends Fake implements DefinitionProvider {
  _ConfigProvider(this.appConfig);

  final UserAppConfig? appConfig;

  @override
  UserAppConfig? getAppConfig() => appConfig;
}
