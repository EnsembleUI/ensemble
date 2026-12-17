import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:ensemble/framework/cdn_asset_cache.dart';
import 'package:ensemble/widget/image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_utils.dart';

// A CDN asset that isn't cached yet is downloaded into the CDN asset cache.
// The Image waits for that download instead of fetching the same file again
// over the network, and only falls back to the network if it fails.

const _baseUrl = 'https://cdn.example.com/manifests/apps';
const _source = '$_baseUrl/app-id/assets/hero_cdn_test.jpg';

void main() {
  late Directory tempDir;
  late CdnAssetCache original;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('image_cdn_asset_');
    original = CdnAssetCache.instance;
  });

  tearDown(() {
    CdnAssetCache.instanceForTesting = original;
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  testWidgets(
      'waits for the CDN asset download, then falls back to the network '
      'when it fails', (tester) async {
    final download = Completer<http.Response>();
    var downloads = 0;
    final cache = CdnAssetCache(
      storageDirectoryProvider: () async => tempDir,
      httpGet: (uri, {headers}) {
        downloads++;
        return download.future;
      },
    );
    CdnAssetCache.instanceForTesting = cache;
    await tester.runAsync(() async {
      await cache.initialize(
        appId: 'app-id',
        baseUrl: _baseUrl,
        headersProvider: () async => const {},
      );
      await cache.saveAssetManifest(jsonEncode({
        'updatedAt': 1718380800000,
        'assets': {
          'hero_cdn_test.jpg': {
            'hash': 'a' * 64,
            'contentType': 'image/jpeg',
            'size': 10,
            'updatedAt': 1718370000000,
          },
        },
      }));
    });
    expect(cache.isEligible(_source), isTrue);

    final image = EnsembleImage();
    image.setProperty('source', _source);
    await tester.pumpWidget(TestUtils.wrapTestWidgetWithScope(image));

    // While the CDN download runs, no network image is started, and the
    // rebuild doesn't start a second CDN download.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(downloads, 1);

    // The CDN download fails...
    download.complete(http.Response.bytes(const [], 404));
    await tester.runAsync(() => cache.waitForActiveDownloads());
    await tester.pump();

    // ...so the image loads from the network as before.
    expect(find.byType(CachedNetworkImage), findsOneWidget);
  });
}
