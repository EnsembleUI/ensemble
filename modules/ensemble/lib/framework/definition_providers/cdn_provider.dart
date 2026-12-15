import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;

import 'package:ensemble/action/action_scope_util.dart';
import 'package:ensemble/ensemble.dart';
import 'package:ensemble/framework/bindings.dart';
import 'package:ensemble/framework/cdn_asset_cache.dart';
import 'package:ensemble/framework/cdn_asset_prefetcher.dart';
import 'package:ensemble/framework/definition_providers/provider.dart';
import 'package:ensemble/framework/error_handling.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:ensemble/framework/i18n_loader.dart';
import 'package:ensemble/framework/widget/screen.dart';
import 'package:ensemble/util/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_i18n/flutter_i18n.dart';
import 'package:http/http.dart' as http;
import 'package:yaml/yaml.dart';
import 'package:brotli/brotli.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/services.dart';

import 'package:ensemble/framework/app_info.dart';
import 'package:ensemble/framework/device.dart';
import 'package:ensemble/framework/tv/apple_tv.dart';
import 'package:ensemble/framework/dotenv_bundle.dart';

/// DefinitionProvider that reads the app manifest from CDN
class CdnDefinitionProvider extends DefinitionProvider {
  CdnDefinitionProvider(
    this.appId, {
    super.initialForcedLocale,
  });

  final String appId;

  final String baseUrl = 'https://cdn.ensembleui.com/manifests/apps';

  // Artifact caches
  final Map<String, dynamic> _artifactCache = {};
  final Map<String, String> _screenNameMappings = {};
  String? _homeMapping;
  String? _themeMapping;

  // Localization & config
  String? _defaultLocale;
  UserAppConfig? _appConfig;

  // HTTP caching (ETag) + freshness
  String? _etag;
  int? _lastUpdatedAt;
  bool _shouldFetchAssetManifest = false;

  // Background update tracking
  bool _hasPendingUpdate = false;

  // True only while init() waits on the startup update check.
  bool _isStartupCheckRunning = false;

  // Serialize overlapping refresh calls (cold start + lifecycle background).
  Future<void> _refreshSerial = Future.value();

  // Persistent cache key
  String get _artifactCacheKey => 'cdn_provider_state_$appId';

  static const String _i18nPrefix = 'i18n_';

  // Cached env entries read from assets (so we can read `.env.secrets` even if
  // dotenv was already initialized elsewhere, often from `.env`).
  Map<String, String>? _assetEnv;

  // Secrets hydrated from encrypted-manifest.json (artifacts.secrets).
  final Map<String, String> _runtimeSecrets = {};

  @override
  Future<DefinitionProvider> init() async {
    // Ensure we can decide which manifest to fetch based on
    // ENSEMBLE_ENCRYPTION_KEY, regardless of whether dotenv was already
    // initialized (e.g. from `.env`).
    await _initEnvFromAssets();
    await _initializeAssetCache();

    await _loadCachedState();
    if (_artifactCache.isNotEmpty) {
      if (!CdnAssetCache.instance.hasAssetManifest) {
        await _fetchAndSaveAssetManifest();
      }
      // Load any CDN update before the first render, so screens don't reload
      // once it arrives.
      _isStartupCheckRunning = true;
      try {
        await _refreshIfStale();
      } finally {
        _isStartupCheckRunning = false;
      }
      return this;
    }

    await _loadManifest();
    return this;
  }

  @override
  Future<ScreenDefinition> getDefinition(
      {String? screenId, String? screenName}) async {
    YamlMap? content;
    if (screenId != null) {
      final cached = _artifactCache[screenId];
      if (cached is YamlMap) content = cached;
    } else if (screenName != null) {
      final id = _screenNameMappings[screenName];
      final cached = id != null ? _artifactCache[id] : null;
      if (cached is YamlMap) content = cached;
    } else if (_homeMapping != null) {
      final cached = _artifactCache[_homeMapping];
      if (cached is YamlMap) content = cached;
    }
    final definition = content ?? YamlMap();
    unawaited(CdnAssetPrefetcher.instance.prefetchNextScreenAssets(definition));
    return ScreenDefinition(definition);
  }

  @override
  FlutterI18nDelegate? getI18NDelegate({Locale? forcedLocale}) {
    final defaultLoc = _localeFromString(_defaultLocale) ?? const Locale('en');
    return FlutterI18nDelegate(
      translationLoader: DataTranslationLoader(
        getTranslationMap: _getTranslationMap,
        defaultLocale: defaultLoc,
        forcedLocale: forcedLocale ?? initialForcedLocale,
      ),
    );
  }

  Map? _getTranslationMap(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    final country = locale.countryCode?.toUpperCase();
    if (country != null && country.isNotEmpty) {
      final fullKey = '$_i18nPrefix$lang-$country';
      final full = _artifactCache[fullKey];
      if (full is Map) return full;
    }
    final simple = _artifactCache['$_i18nPrefix$lang'];
    if (simple is Map) return simple;
    return null;
  }

  @override
  Future<AppBundle> getAppBundle({bool? bypassCache = false}) async {
    return AppBundle(
      theme: _themeMapping != null ? _artifactCache[_themeMapping] : null,
      resources: _artifactCache[ArtifactType.resources.name],
    );
  }

  @override
  UserAppConfig? getAppConfig() => _appConfig;

  @override
  Map<String, String> getSecrets() {
    final out = <String, String>{};
    out.addAll(_runtimeSecrets);
    if (dotenv.isInitialized) {
      out.addAll(dotenv.env);
    }
    return out;
  }

  /// Replaces the runtime secrets with [secrets] (artifacts.secrets of the
  /// current manifest), so deleted keys don't linger after a refresh.
  void _applySecrets(Map<String, String> secrets) {
    _clearRuntimeSecrets();
    if (secrets.isEmpty) return;
    _runtimeSecrets.addAll(secrets);

    // Make secrets visible to `_getSecret()` and any legacy dotenv lookups.
    _assetEnv ??= <String, String>{};
    _assetEnv!.addAll(_runtimeSecrets);
  }

  void _clearRuntimeSecrets() {
    if (_runtimeSecrets.isEmpty) return;
    _assetEnv?.removeWhere((k, _) => _runtimeSecrets.containsKey(k));
    _runtimeSecrets.clear();
  }

  @override
  List<String> getSupportedLanguages() => _artifactCache.keys
      .where((k) => k.startsWith(_i18nPrefix))
      .map((k) => k.substring(_i18nPrefix.length))
      .toList();

  @override
  String? getHomeScreenName() {
    // Find the screen name that maps to the homeMapping ID
    if (_homeMapping != null) {
      return _screenNameMappings.entries
          .where((entry) => entry.value == _homeMapping)
          .map((entry) => entry.key)
          .firstOrNull;
    }
    return null;
  }

  @override
  void onAppLifecycleStateChanged(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // When app goes to background, fetch and update cache but DON'T fire events
      unawaited(_refreshIfStale());
    } else if (state == AppLifecycleState.resumed) {
      // When app comes to foreground, only fire events if enabled and we have pending updates
      if (isArtifactRefreshEnabled() && _hasPendingUpdate) {
        unawaited(_handlePendingUpdate());
      }
    }
  }

  /// Whether a stale CDN refresh should apply immediately (cold start after init)
  /// instead of deferring until the next app resume.
  @visibleForTesting
  bool shouldApplyCdnStaleRefreshImmediately({
    required bool artifactRefreshEnabled,
    required bool hasEnsembleConfig,
  }) =>
      artifactRefreshEnabled && hasEnsembleConfig;

  Future<void> _applyStaleRefreshOutcome() async {
    // Nothing has rendered yet, so there is nothing to refresh or defer.
    if (_isStartupCheckRunning) return;

    if (shouldApplyCdnStaleRefreshImmediately(
      artifactRefreshEnabled: isArtifactRefreshEnabled(),
      hasEnsembleConfig: Ensemble().getConfig() != null,
    )) {
      await _handlePendingUpdate();
    } else {
      _hasPendingUpdate = true;
    }
  }

  /// Handles pending CDN updates when app resumes.
  /// CRITICAL: Must update appBundle and translations BEFORE firing refresh event
  /// to ensure screens rebuild with the new resources (fixes race condition).
  Future<void> _handlePendingUpdate() async {
    // FIRST: Update appBundle with new resources from _artifactCache
    await Ensemble().notifyAppBundleChanges();

    // SECOND: Refresh translations - ensures FlutterI18n's decodedMap is updated
    // This is needed because _refreshTranslationsAtRuntime() in _refreshIfStale()
    // may have been skipped if context was null during background refresh
    await _refreshTranslationsAtRuntime();

    // THIRD: Fire refresh event - screens will now rebuild with NEW resources AND translations
    _fireManifestRefreshEvent();

    _hasPendingUpdate = false;
  }

  // --------------------------------------------------------
  // Persistent caching
  // --------------------------------------------------------

  Future<void> _loadCachedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load cached ETag and lastUpdatedAt
      final batched = prefs.getStringList(_artifactCacheKey);
      String? cachedManifest;
      if (batched != null && batched.length == 3) {
        _etag = batched[0];
        _lastUpdatedAt = int.tryParse(batched[1]);
        cachedManifest = batched[2];
      }

      if (isAppleTV && batched != null) {
        cachedManifest = await _readAppleTVManifest();
        if (cachedManifest == null) {
          // The file was purged or never written. Forget the ETag and
          // timestamp too, or the next check would skip the fetch (or get a
          // 304) and leave the app without a manifest.
          _etag = null;
          _lastUpdatedAt = null;
        }
      }

      if (cachedManifest != null && cachedManifest.isNotEmpty) {
        try {
          await _rebuildFromJson(cachedManifest);
        } catch (e) {
          // Clear invalid cache
          await _clearCache();
        }
      }
    } catch (e) {
      debugPrint('CdnProvider: Failed to load cached state: $e');
    }
  }

  Future<void> _saveCachedState(
    String manifestJson, {
    required String? etag,
    required int? lastUpdatedAt,
    String? encryptedEnvelope,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (isAppleTV) {
        // tvOS aborts the app when SharedPreferences grows past ~1 MB, and
        // the manifest is usually bigger. Keep it in a file and only the
        // ETag and timestamp in prefs. The file holds the encrypted envelope
        // as fetched, so the manifest's secrets are not on disk in plain text.
        await _writeAppleTVManifest(encryptedEnvelope ?? manifestJson);
        manifestJson = '';
      }
      await prefs.setStringList(
        _artifactCacheKey,
        cdnPersistedCacheEntry(
          etag: etag,
          lastUpdatedAt: lastUpdatedAt,
          manifestJson: manifestJson,
        ),
      );
    } catch (e) {
      debugPrint('CdnProvider: Failed to save cached state: $e');
    }
  }

  Future<void> _clearCache() async {
    _clearRuntimeSecrets();
    _artifactCache.clear();
    _screenNameMappings.clear();
    _homeMapping = null;
    _themeMapping = null;
    _defaultLocale = null;
    _appConfig = null;
    _etag = null;
    _lastUpdatedAt = null;
    _hasPendingUpdate = false;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_artifactCacheKey);
      if (isAppleTV) {
        final file = await _appleTVManifestFile();
        if (file != null && await file.exists()) await file.delete();
      }
      await CdnAssetCache.instance.clearAssetManifest(removeCachedAssets: true);
    } catch (e) {
      debugPrint('CdnProvider: Failed to clear cache: $e');
    }
  }

  /// Apple TV only: where the manifest is kept instead of SharedPreferences.
  Future<io.File?> _appleTVManifestFile() async {
    final dir = await appleTVStorageDirectory();
    if (dir == null) return null;
    return io.File('${dir.path}/ensemble_cdn/$appId/manifest.json');
  }

  Future<String?> _readAppleTVManifest() async {
    try {
      final file = await _appleTVManifestFile();
      if (file == null || !await file.exists()) return null;
      final content = await file.readAsString();
      if (content.isEmpty) return null;
      if (_isEncryptedEnvelope(content)) {
        return await _decryptEncryptedManifestEnvelope(content);
      }
      return content;
    } catch (e) {
      // Includes a failed decrypt, e.g. after the key changed: the caller
      // treats it as no cache and fetches again.
      debugPrint('CdnProvider: Failed to read cached manifest: $e');
      return null;
    }
  }

  static bool _isEncryptedEnvelope(String content) {
    try {
      final decoded = jsonDecode(content);
      return decoded is Map &&
          decoded.containsKey('iv') &&
          decoded.containsKey('tag') &&
          decoded.containsKey('ciphertext');
    } catch (_) {
      return false;
    }
  }

  Future<void> _writeAppleTVManifest(String manifestJson) async {
    final file = await _appleTVManifestFile();
    if (file == null) return;
    await file.parent.create(recursive: true);
    // Write a temp file and rename it, so a kill mid-write can't leave a
    // truncated manifest behind.
    final temp = io.File('${file.path}.tmp');
    await temp.writeAsString(manifestJson, flush: true);
    await temp.rename(file.path);
  }

  // --------------------------------------------------------
  // Networking / manifest loading
  // --------------------------------------------------------

  Future<void> _initEnvFromAssets() async {
    if (_assetEnv != null) return;

    final merged = <String, String>{};

    Future<void> tryLoad(String assetPath) async {
      try {
        final content = await rootBundle.loadString(assetPath);
        merged.addAll(parseDotEnvBundleContent(content));
      } catch (_) {
        // ignore missing/invalid asset
      }
    }

    // Mirror SecretsStore.initialize() intent for dotenv-based secrets.
    await tryLoad('ensemble/.env.secrets');
    await tryLoad('.env.secrets');
    await tryLoad('.env');

    // Also merge whatever dotenv already has (if another part of the app loaded it).
    if (dotenv.isInitialized) {
      merged.addAll(dotenv.env);
    }

    _assetEnv = merged;
  }

  bool _hasEncryptionKey() {
    final fromAssets = (_assetEnv ?? const {})['ENSEMBLE_ENCRYPTION_KEY'];
    if (fromAssets != null && fromAssets.trim().isNotEmpty) return true;

    if (!dotenv.isInitialized) return false;
    final fromDotenv = dotenv.env['ENSEMBLE_ENCRYPTION_KEY'];
    return fromDotenv != null && fromDotenv.trim().isNotEmpty;
  }

  String? _getSecret(String name) {
    final fromAssets = (_assetEnv ?? const {})[name];
    if (fromAssets != null) return fromAssets;

    if (!dotenv.isInitialized) return null;
    return dotenv.env[name];
  }

  static Uint8List _b64UrlDecode(String input) {
    final normalized = input.trim().replaceAll('-', '+').replaceAll('_', '/');
    final pad = (4 - (normalized.length % 4)) % 4;
    return base64.decode(normalized + ('=' * pad));
  }

  static Uint8List _b64Decode(String input) => base64.decode(input.trim());

  static Uint8List _b64AnyDecode(String input) {
    final trimmed = input.trim();
    // prefer url-safe decode first since it works for standard base64 too
    try {
      return _b64UrlDecode(trimmed);
    } catch (_) {
      return _b64Decode(trimmed);
    }
  }

  static Map<String, dynamic> _decodeManifestRoot(String jsonString) {
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map) {
      throw const FormatException('Manifest root is not a JSON object.');
    }

    // Expected shape is: { artifacts: { ... } }
    if (decoded.containsKey('artifacts')) {
      return Map<String, dynamic>.from(decoded);
    }

    // Some endpoints wrap the real manifest under `manifest`.
    final manifest = decoded['manifest'];
    if (manifest is Map && manifest.containsKey('artifacts')) {
      return Map<String, dynamic>.from(manifest);
    }
    if (manifest is String && manifest.trim().isNotEmpty) {
      final inner = jsonDecode(manifest);
      if (inner is Map && inner.containsKey('artifacts')) {
        return Map<String, dynamic>.from(inner);
      }
    }

    // Fall back to original map (better error messages downstream).
    return Map<String, dynamic>.from(decoded);
  }

  static Uint8List _hexDecode(String input) {
    final s = input.trim();
    if (s.length.isOdd) {
      throw const FormatException('Odd-length hex string.');
    }
    final out = Uint8List(s.length ~/ 2);
    for (var i = 0; i < s.length; i += 2) {
      final byteStr = s.substring(i, i + 2);
      out[i ~/ 2] = int.parse(byteStr, radix: 16);
    }
    return out;
  }

  static enc.Key _parseAesKey(String keyStr) {
    final trimmed = keyStr.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Empty key.');
    }

    // Accept common encodings:
    // - hex (32/48/64 chars => 16/24/32 bytes)
    // - base64/base64url (decodes to 16/24/32 bytes)
    // - raw UTF-8 (16/24/32 bytes)
    final isHex = RegExp(r'^[0-9a-fA-F]+$').hasMatch(trimmed);
    if (isHex &&
        (trimmed.length == 32 ||
            trimmed.length == 48 ||
            trimmed.length == 64)) {
      final bytes = _hexDecode(trimmed);
      return enc.Key(bytes);
    }

    try {
      final bytes = _b64Decode(trimmed);
      if (bytes.length == 16 || bytes.length == 24 || bytes.length == 32) {
        return enc.Key(bytes);
      }
    } catch (_) {
      // ignore - fall through
    }

    try {
      final bytes = _b64UrlDecode(trimmed);
      if (bytes.length == 16 || bytes.length == 24 || bytes.length == 32) {
        return enc.Key(bytes);
      }
    } catch (_) {
      // ignore - fall through
    }

    final utf8Bytes = utf8.encode(trimmed);
    if (utf8Bytes.length == 16 ||
        utf8Bytes.length == 24 ||
        utf8Bytes.length == 32) {
      return enc.Key(Uint8List.fromList(utf8Bytes));
    }

    throw FormatException(
      'Invalid AES key length (${utf8Bytes.length} bytes). Provide a 16/24/32-byte key '
      '(AES-128/192/256), or hex (32/48/64 chars), or base64 that decodes to 16/24/32 bytes.',
    );
  }

  /// Decrypt encrypted-manifest envelope into manifest JSON string, on a
  /// background isolate (AES-GCM and brotli run in pure Dart).
  Future<String> _decryptEncryptedManifestEnvelope(String envelopeJson) async {
    final keyStr = _getSecret('ENSEMBLE_ENCRYPTION_KEY');
    if (keyStr == null || keyStr.trim().isEmpty) {
      throw ConfigError(
          'Encrypted manifest requested but ENSEMBLE_ENCRYPTION_KEY is missing.');
    }
    return _runOffUiIsolate(
      _decryptEnvelopeWithKey,
      [envelopeJson, keyStr],
      debugLabel: 'ensemble_cdn_decrypt_manifest',
    );
  }

  /// [args] is `[envelopeJson, key]`.
  static String _decryptEnvelopeWithKey(List<String> args) {
    final envelopeJson = args[0];
    final keyStr = args[1];
    final decoded = jsonDecode(envelopeJson);
    if (decoded is! Map) {
      throw ConfigError('Invalid encrypted manifest payload.');
    }

    final ivStr = decoded['iv']?.toString();
    final tagStr = decoded['tag']?.toString();
    final cipherStr = decoded['ciphertext']?.toString();

    if (ivStr == null || tagStr == null || cipherStr == null) {
      throw ConfigError('Encrypted manifest payload is missing fields.');
    }

    final ivBytes = _b64AnyDecode(ivStr);
    final tagBytes = _b64AnyDecode(tagStr);
    final cipherBytes = _b64AnyDecode(cipherStr);
    final combined = Uint8List.fromList([...cipherBytes, ...tagBytes]);

    try {
      final key = _parseAesKey(keyStr);
      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
      final decryptedBytes = encrypter.decryptBytes(
        enc.Encrypted(combined),
        iv: enc.IV(ivBytes),
      );

      try {
        return utf8.decode(decryptedBytes);
      } on FormatException {
        // Some deployments compress the plaintext manifest before encrypting.
        // Try brotli as a fallback before surfacing an error.
        final decompressed = brotliDecode(decryptedBytes);
        return utf8.decode(decompressed);
      }
    } catch (e) {
      throw ConfigError('Failed to decrypt encrypted manifest: $e');
    }
  }

  /// Check for updates and update cache if available
  /// Sets _hasPendingUpdate flag if updates were fetched
  Future<void> _refreshIfStale() {
    final refresh = _doRefreshIfStale();
    _refreshSerial = _refreshSerial
        .then((_) => refresh)
        .catchError((_) {});
    return refresh;
  }

  Future<void> _doRefreshIfStale() async {
    try {
      final shouldFetch = await _shouldFetchManifest();
      final shouldFetchAssetManifest =
          _shouldFetchAssetManifest || !CdnAssetCache.instance.hasAssetManifest;
      if (_shouldFetchAssetManifest ||
          !CdnAssetCache.instance.hasAssetManifest) {
        await _fetchAndSaveAssetManifest();
      }
      if (!shouldFetch) {
        if (shouldFetchAssetManifest) {
          _fireManifestRefreshEvent();
        }
        return;
      }

      final fetched = await _fetchManifest(ifNoneMatch: _etag);
      if (fetched == null) return;

      final jsonString = fetched['json'] as String?;
      if (jsonString == null) return;

      final newEtag = fetched['etag'] as String?;
      await _rebuildFromJson(jsonString);
      await _refreshTranslationsAtRuntime();
      final savedEtag = newEtag ?? _etag;
      final savedLastUpdatedAt = _lastUpdatedAt;
      _etag = savedEtag;

      // Save to persistent cache (snapshot etag/timestamp with manifest body)
      await _saveCachedState(
        jsonString,
        etag: savedEtag,
        lastUpdatedAt: savedLastUpdatedAt,
        encryptedEnvelope: fetched['envelope'] as String?,
      );

      await _applyStaleRefreshOutcome();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ CDN Provider: Refresh failed: $e');
      }
    }
  }

  /// Fire a global refresh event to trigger UI updates across all screens
  /// CDN fetches the entire manifest atomically, so we can't determine which
  /// specific screens changed. Therefore, we fire a global refresh event that
  /// triggers all mounted screens to refresh.
  void _fireManifestRefreshEvent() {
    // clear Ensemble's _parsedScriptCache (parsed JavaScript) as well
    Ensemble().getConfig()?.clearResourceCaches();
    AppEventBus().eventBus.fire(ResourceRefreshEvent(
      artifactId: 'cdn_manifest_$appId',
      artifactType: 'manifest',
    ));

    if (kDebugMode) {
      debugPrint('✅ CDN Provider: Global refresh event fired, all screens will update');
    }
  }

  Future<void> _loadManifest() async {
    final shouldFetch = await _shouldFetchManifest();
    if (_shouldFetchAssetManifest ||
        !CdnAssetCache.instance.hasAssetManifest) {
      await _fetchAndSaveAssetManifest();
    }
    if (!shouldFetch) {
      return;
    }

    final fetched = await _fetchManifest();
    if (fetched == null) return;

    final jsonString = fetched['json'] as String?;
    if (jsonString == null) return;

    final savedEtag = fetched['etag'] as String?;
    final savedLastUpdatedAt = _lastUpdatedAt;
    _etag = savedEtag;

    await _rebuildFromJson(jsonString);

    // Save to persistent cache (snapshot etag/timestamp with manifest body)
    await _saveCachedState(
      jsonString,
      etag: savedEtag,
      lastUpdatedAt: savedLastUpdatedAt,
      encryptedEnvelope: fetched['envelope'] as String?,
    );
  }

  Future<void> _initializeAssetCache() async {
    try {
      await CdnAssetCache.instance.initialize(
        appId: appId,
        baseUrl: baseUrl,
        headersProvider: _cdnRequestHeaders,
      );
    } catch (e) {
      debugPrint('CdnProvider: Failed to initialize asset cache: $e');
    }
  }

  Future<void> _fetchAndSaveAssetManifest() async {
    final uri = Uri.parse('$baseUrl/$appId/asset-manifest.json');
    try {
      final response = await http.get(uri, headers: await _cdnRequestHeaders());
      if (response.statusCode == 404) {
        await CdnAssetCache.instance
            .clearAssetManifest(removeCachedAssets: true);
        return;
      }
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return;
      }

      final jsonString = await _decodePossiblyBrotliOffUi(response);
      if (jsonString == null || jsonString.isEmpty) {
        return;
      }

      await CdnAssetCache.instance.saveAssetManifest(
        _hasEncryptionKey()
            ? await _decryptEncryptedManifestEnvelope(jsonString)
            : jsonString,
      );
    } catch (e) {
      debugPrint('CdnProvider: Failed to fetch asset manifest: $e');
    }
  }

  Future<bool> _shouldFetchManifest() async {
    final lastUpdateUri = Uri.parse('$baseUrl/$appId/lastUpdateTime.json');
    _shouldFetchAssetManifest = false;

    try {
      final headers = await _cdnRequestHeaders();
      final resp = await http.get(lastUpdateUri, headers: headers);
      if (resp.statusCode != 200) {
        _shouldFetchAssetManifest = true;
        return true;
      }

      final jsonString = _decodePossiblyBrotli(resp);
      if (jsonString == null || jsonString.isEmpty) {
        _shouldFetchAssetManifest = true;
        return true;
      }

      final lastUpdateData = jsonDecode(jsonString) as Map<String, dynamic>;
      final num? remoteLastUpdateNum = lastUpdateData['lastUpdatedAt'] as num?;
      final int? remoteLastUpdate = remoteLastUpdateNum?.toInt();
      final num? remoteAssetsUpdateNum =
          lastUpdateData['assetsUpdatedAt'] as num?;
      final int? remoteAssetsUpdate = remoteAssetsUpdateNum?.toInt();

      if (remoteLastUpdate == null) {
        _shouldFetchAssetManifest = true;
        return true;
      }

      _shouldFetchAssetManifest = _isIncomingNewer(
        remoteAssetsUpdate,
        CdnAssetCache.instance.assetManifestUpdatedAt,
      );

      if (_lastUpdatedAt == null) {
        _lastUpdatedAt = remoteLastUpdate;
        return true;
      }

      final shouldFetch = _isIncomingNewer(remoteLastUpdate, _lastUpdatedAt);

      _lastUpdatedAt = remoteLastUpdate;

      return shouldFetch;
    } catch (e) {
      debugPrint(
          'CdnProvider: Error checking lastUpdateTime: $e, will fetch manifest');
      _shouldFetchAssetManifest = true;
      return true;
    }
  }

  Future<Map<String, Object>?> _fetchManifest({String? ifNoneMatch}) async {
    final shouldUseEncrypted = _hasEncryptionKey();
    final encryptedUri = Uri.parse('$baseUrl/$appId/encrypted-manifest.json');
    final plainUri = Uri.parse('$baseUrl/$appId/manifest.json');

    final headers = await _cdnRequestHeaders(ifNoneMatch: ifNoneMatch);

    http.Response resp;
    var fetchedEncrypted = false;
    if (shouldUseEncrypted) {
      final encryptedHeaders = Map<String, String>.from(headers);
      final manifestKey = _getSecret('ENSEMBLE_MANIFEST_KEY');
      if (manifestKey != null && manifestKey.trim().isNotEmpty) {
        encryptedHeaders['x-manifest-key'] = manifestKey.trim();
      }

      resp = await http.get(encryptedUri, headers: encryptedHeaders);
      fetchedEncrypted = resp.statusCode != 404;
      // If encrypted manifest doesn't exist for this app, fall back to plain.
      if (resp.statusCode == 404) {
        resp = await http.get(plainUri, headers: headers);
      }
    } else {
      resp = await http.get(plainUri, headers: headers);
    }

    if (resp.statusCode == 304) return null;
    if (resp.statusCode != 200 || resp.bodyBytes.isEmpty) {
      throw ConfigError(
          "Failed to fetch manifest from CDN. Please check your appId and make sure to sync app to CDN.");
    }

    // Decode transport-level brotli first (Content-Encoding: br).
    // This applies to BOTH plain and encrypted-manifest endpoints.
    final decodedBody = await _decodePossiblyBrotliOffUi(resp);
    if (decodedBody == null || decodedBody.isEmpty) return null;

    String jsonString = decodedBody;

    // If we fetched the encrypted-manifest endpoint successfully, decrypt it.
    if (shouldUseEncrypted && fetchedEncrypted) {
      jsonString = await _decryptEncryptedManifestEnvelope(decodedBody);
    }
    if (jsonString.isEmpty) return null;

    final etag = resp.headers['etag'] ?? resp.headers['ETag'];
    return {
      'json': jsonString,
      'etag': etag ?? '',
      if (shouldUseEncrypted && fetchedEncrypted) 'envelope': decodedBody,
    };
  }

  /// [_decodePossiblyBrotli] for large bodies (manifests): decompresses on a
  /// background isolate.
  Future<String?> _decodePossiblyBrotliOffUi(http.Response resp) async {
    if (!_isBrotli(resp)) return resp.body;
    try {
      return await _runOffUiIsolate(
        _brotliToString,
        resp.bodyBytes,
        debugLabel: 'ensemble_cdn_brotli',
      );
    } catch (_) {
      return resp.body;
    }
  }

  static String _brotliToString(Uint8List bytes) =>
      utf8.decode(brotliDecode(bytes));

  static bool _isBrotli(http.Response resp) {
    final enc = (resp.headers['content-encoding'] ??
            resp.headers['Content-Encoding'] ??
            '')
        .toLowerCase();
    return enc.contains('br') || enc.contains('brotli');
  }

  String? _decodePossiblyBrotli(http.Response resp) {
    final enc = (resp.headers['content-encoding'] ??
            resp.headers['Content-Encoding'] ??
            '')
        .toLowerCase();
    if (enc.contains('br') || enc.contains('brotli')) {
      try {
        final decompressed = brotliDecode(resp.bodyBytes);
        return utf8.decode(decompressed);
      } catch (_) {
        return resp.body;
      }
    }
    return resp.body;
  }

  // --------------------------------------------------------
  // Rebuild pipeline
  // --------------------------------------------------------

  /// Parses [root] and applies it, all on the calling isolate. Used where the
  /// caller already holds a decoded map (tests, runtime manifest updates).
  void _rebuildFromRoot(Map<String, dynamic> root) {
    _applyParsedManifest(_parseManifestRoot(root));
  }

  /// Decodes and parses a manifest JSON string on a background isolate, then
  /// applies it here. Decoding the manifest and parsing every screen, widget,
  /// action and translation as YAML is the costly part of startup; on the UI
  /// isolate it drops frames on slower devices.
  Future<void> _rebuildFromJson(String jsonString) async {
    _applyParsedManifest(await _runOffUiIsolate(
      _parseManifestJson,
      jsonString,
      debugLabel: 'ensemble_cdn_parse_manifest',
    ));
  }

  /// Runs [callback] with [message] on a background isolate (inline on the
  /// web, which has no isolates). Errors thrown by [callback] come back as
  /// themselves, so callers handle them as before.
  static Future<R> _runOffUiIsolate<M, R>(
    FutureOr<R> Function(M) callback,
    M message, {
    required String debugLabel,
  }) =>
      compute(callback, message, debugLabel: debugLabel);

  static _ParsedManifest _parseManifestJson(String jsonString) =>
      _parseManifestRoot(_decodeManifestRoot(jsonString));

  void _applyParsedManifest(_ParsedManifest parsed) {
    _artifactCache
      ..clear()
      ..addAll(parsed.artifactCache);
    _screenNameMappings
      ..clear()
      ..addAll(parsed.screenNameMappings);
    _homeMapping = parsed.homeMapping;
    _themeMapping = parsed.themeMapping;
    _defaultLocale = parsed.defaultLocale;
    _applySecrets(parsed.secrets);

    _appConfig = null;
    if (parsed.envVars.isNotEmpty ||
        parsed.baseUrl != null ||
        parsed.useBrowserUrl != null) {
      _appConfig = UserAppConfig(
        baseUrl: parsed.baseUrl,
        useBrowserUrl: parsed.useBrowserUrl,
        envVariables: parsed.envVars,
      );
    }
  }

  // --------------------------------------------------------
  // Parsers (pure: they run on a background isolate)
  // --------------------------------------------------------

  static _ParsedManifest _parseManifestRoot(Map<String, dynamic> root) {
    final parsed = _ParsedManifest();
    final artifacts = _asMap(root['artifacts']);
    if (artifacts == null) return parsed;

    // Per requirement: artifacts.secrets is a flat key/value mapping.
    final rawSecrets = _asMap(artifacts['secrets']);
    rawSecrets?.forEach((k, v) {
      parsed.secrets[k.toString()] = v?.toString() ?? '';
    });

    // 1) config
    final configMap = _asMap(artifacts['config']);
    parsed.baseUrl = configMap?['baseUrl']?.toString();
    if (configMap != null && configMap.containsKey('useBrowserUrl')) {
      final v = configMap['useBrowserUrl'];
      parsed.useBrowserUrl =
          v is bool ? v : v.toString().toLowerCase() == 'true';
    }
    parsed.envVars.addAll(_asMap(configMap?['envVariables']) ?? const {});

    // 2) core artifacts
    _parseScreens(parsed, artifacts['screens']);
    _parseTheme(parsed, artifacts['theme']);
    _parseResources(parsed, artifacts['widgets'], artifacts['scripts'],
        artifacts['actions']);
    _parseTranslations(parsed, artifacts['translations']);
    return parsed;
  }

  static void _parseScreens(_ParsedManifest parsed, dynamic screensRaw) {
    final screens = screensRaw is List ? screensRaw : const [];
    for (final entry in screens) {
      final screen = _asMap(entry);
      if (screen == null) continue;
      final id = screen['id']?.toString();
      final name = screen['name']?.toString();
      final bool isRoot = screen['isRoot'] == true;
      final content = screen['content']?.toString();
      if (id == null || content == null) continue;

      final yaml = _tryLoadYaml(content);
      parsed.artifactCache[id] = yaml;
      if (name != null) parsed.screenNameMappings[name] = id;
      if (isRoot && parsed.homeMapping == null) parsed.homeMapping = id;
    }
  }

  static void _parseTheme(_ParsedManifest parsed, String themeRaw) {
    if (themeRaw.isNotEmpty) {
      final yaml = _tryLoadYaml(themeRaw);
      parsed.artifactCache["theme"] = yaml;
      parsed.themeMapping = "theme";
    }
  }

  static void _parseResources(_ParsedManifest parsed, dynamic widgetsRaw,
      dynamic scriptsRaw, dynamic actionsRaw) {
    final widgets = <String, dynamic>{};
    final code = <String, dynamic>{};
    final actions = <String, dynamic>{};

    if (widgetsRaw is Map) {
      widgetsRaw.forEach((k, v) {
        if (v is String && v.isNotEmpty) {
          final yaml = _tryLoadYaml(v);
          // IMPORTANT: Store the full YAML to preserve Import declarations
          if (yaml != null) widgets[k] = yaml;
        }
      });
    } else if (widgetsRaw is List) {
      for (final item in widgetsRaw) {
        final w = _asMap(item);
        if (w == null) continue;
        final name = w['name']?.toString();
        final content = w['content']?.toString();
        if (name != null && content != null) {
          final yaml = _tryLoadYaml(content);
          // IMPORTANT: Store the full YAML to preserve Import declarations
          if (yaml != null) widgets[name] = yaml;
        }
      }
    }

    if (scriptsRaw is Map) {
      scriptsRaw.forEach((k, v) {
        if (v is String) code[k] = v;
      });
    } else if (scriptsRaw is List) {
      for (final item in scriptsRaw) {
        final s = _asMap(item);
        if (s == null) continue;
        final name = s['name']?.toString();
        final content = s['content']?.toString();
        if (name != null && content != null) code[name] = content;
      }
    }

    // Parse reusable Actions
    if (actionsRaw is List) {
      for (final item in actionsRaw) {
        final a = _asMap(item);
        if (a == null) continue;
        final name = a['name']?.toString();
        final content = a['content'];
        if (name == null) continue;

        final YamlMap? yaml = _yamlFromUnknown(content);
        if (yaml == null) continue;

        // Flatten optional top-level "Action" wrapper and merge file-level
        // Import, Global, and API blocks into the action definition.
        final dynamic root = yaml['Action'] ?? yaml;
        actions[name] = ActionScopeUtil.mergeCdnActionContent(yaml, root);
      }
    }

    final resources = <String, dynamic>{
      ResourceArtifactEntry.Widgets.name: widgets,
      ResourceArtifactEntry.Scripts.name: code,
    };
    if (actions.isNotEmpty) {
      resources[ResourceArtifactEntry.Actions.name] = actions;
    }
    if (resources.isNotEmpty) {
      // Store as plain Map (not YamlMap) to match Ensemble provider behavior
      parsed.artifactCache[ArtifactType.resources.name] = resources;
    }
  }

  static void _parseTranslations(
      _ParsedManifest parsed, dynamic translationsRaw) {
    if (translationsRaw is! List) return;

    for (final item in translationsRaw) {
      final t = _asMap(item);
      if (t == null) continue;
      final id = t['id']?.toString();
      String langCode = '';
      if (id != null && id.startsWith(_i18nPrefix)) {
        langCode = _normalizeLocale(id.substring(_i18nPrefix.length));
      }

      final yaml = _yamlFromUnknown(t['content']);
      final unwrapped = _unwrapI18nYaml(yaml);
      if (unwrapped != null) {
        parsed.artifactCache['$_i18nPrefix$langCode'] = unwrapped;
      }

      if ((t['defaultLocale'] == true) && parsed.defaultLocale == null) {
        parsed.defaultLocale = langCode;
      }
    }
  }

  // --------------------------------------------------------
  // Helpers
  // --------------------------------------------------------

  static String? _cachedEnsembleVersion;

  Future<Map<String, String>> _cdnRequestHeaders({String? ifNoneMatch}) async {
    final runtimeVersion = await _loadEnsembleVersion();
    final platform = _cdnPlatform();
    final packageInfo = AppInfo().info;
    final appName = packageInfo?.appName;
    final appVersion = cdnAppVersion(
      version: packageInfo?.version,
      buildNumber: packageInfo?.buildNumber,
    );

    final headers = cdnEnsembleHeaders(
      appId: appId,
      runtimeVersion: runtimeVersion,
      platform: platform,
      appName: appName,
      appVersion: appVersion,
      userAgent: cdnUserAgent(
        version: runtimeVersion,
        platform: platform,
        appName: appName,
      ),
    );
    if (ifNoneMatch != null && ifNoneMatch.isNotEmpty) {
      headers['If-None-Match'] = ifNoneMatch;
    }
    return headers;
  }

  /// Same source as `ensemble.version` in app definitions.
  Future<String> _loadEnsembleVersion() async {
    if (_cachedEnsembleVersion != null) return _cachedEnsembleVersion!;
    try {
      final fileContent = await rootBundle.loadString(
        'packages/ensemble/pubspec.yaml',
      );
      final pubspecYaml = loadYaml(fileContent);
      _cachedEnsembleVersion = pubspecYaml['version']?.toString();
    } catch (_) {
      _cachedEnsembleVersion = null;
    }
    return _cachedEnsembleVersion ?? 'unknown';
  }

  String _cdnPlatform() =>
      Device().platform?.name ??
      (kIsWeb ? DevicePlatform.web.name : defaultTargetPlatform.name);

  /// Builds app version as `version+buildNumber`, e.g. `1.2.3+32`.
  @visibleForTesting
  static String? cdnAppVersion({String? version, String? buildNumber}) {
    final trimmedVersion = version?.trim();
    final trimmedBuild = buildNumber?.trim();
    if (trimmedVersion == null || trimmedVersion.isEmpty) return null;
    if (trimmedBuild == null || trimmedBuild.isEmpty) return trimmedVersion;
    return '$trimmedVersion+$trimmedBuild';
  }

  /// CDN request headers identifying the Ensemble runtime and host app.
  @visibleForTesting
  static Map<String, String> cdnEnsembleHeaders({
    required String appId,
    required String runtimeVersion,
    required String platform,
    String? appName,
    String? appVersion,
    required String userAgent,
  }) {
    final headers = <String, String>{
      'User-Agent': userAgent,
      'X-Ensemble-App-Id': appId,
      'X-Ensemble-Platform': platform,
      'X-Ensemble-Runtime-Version': runtimeVersion,
    };

    final trimmedAppName = appName?.trim();
    if (trimmedAppName != null && trimmedAppName.isNotEmpty) {
      headers['X-Ensemble-App-Name'] = trimmedAppName;
    }

    final trimmedAppVersion = appVersion?.trim();
    if (trimmedAppVersion != null && trimmedAppVersion.isNotEmpty) {
      headers['X-Ensemble-App-Version'] = trimmedAppVersion;
    }

    return headers;
  }

  /// Builds the CDN User-Agent with runtime, normalized platform, and host app,
  /// e.g. `Ensemble/1.2.44 (android; ensemble_live)`.
  @visibleForTesting
  static String cdnUserAgent({
    required String version,
    required String platform,
    String? appName,
  }) {
    final normalizedPlatform = platform.toLowerCase();
    final trimmedAppName = appName?.trim();
    final suffix = trimmedAppName != null && trimmedAppName.isNotEmpty
        ? '$normalizedPlatform; $trimmedAppName'
        : normalizedPlatform;
    return 'Ensemble/$version ($suffix)';
  }

  static bool _isIncomingNewer(int? incoming, int? current) =>
      incoming != null && (current == null || incoming > current);

  /// SharedPreferences tuple for CDN cache; etag and timestamp must match
  /// [manifestJson] or cold-start If-None-Match can serve a mismatched body.
  @visibleForTesting
  static List<String> cdnPersistedCacheEntry({
    required String? etag,
    required int? lastUpdatedAt,
    required String manifestJson,
  }) =>
      [etag ?? '', (lastUpdatedAt ?? 0).toString(), manifestJson];

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static YamlMap? _tryLoadYaml(String content) {
    try {
      return loadYaml(content);
    } catch (_) {
      return null;
    }
  }

  static YamlMap? _yamlFromUnknown(dynamic content) {
    if (content is String && content.isNotEmpty) return _tryLoadYaml(content);
    if (content is Map) return YamlMap.wrap(content);
    return null;
  }

  static Map? _unwrapI18nYaml(YamlMap? yaml) {
    if (yaml == null) return null;
    if (yaml.length == 1) {
      final key = yaml.keys.first;
      if (key is String && key.startsWith(_i18nPrefix)) {
        final inner = yaml[key];
        if (inner is Map) return inner;
      }
    }
    return yaml;
  }

  static String _normalizeLocale(String code) {
    final trimmed = code.trim();
    if (trimmed.contains('_')) {
      final parts = trimmed.split('_');
      if (parts.length >= 2) {
        return '${parts[0].toLowerCase()}-${parts[1].toUpperCase()}';
      }
    }
    if (trimmed.contains('-')) {
      final parts = trimmed.split('-');
      if (parts.length >= 2) {
        return '${parts[0].toLowerCase()}-${parts[1].toUpperCase()}';
      }
    }
    return trimmed.toLowerCase();
  }

  static Locale? _localeFromString(String? code) {
    if (code == null || code.isEmpty) return null;
    final normalized = _normalizeLocale(code);
    if (normalized.contains('-')) {
      final parts = normalized.split('-');
      return Locale(parts[0], parts[1]);
    }
    return Locale(normalized);
  }

  @visibleForTesting
  Future<void> applyRuntimeManifestForTesting(Map<String, dynamic> root) async {
    _rebuildFromRoot(root);
    await _refreshTranslationsAtRuntime();
  }

  @visibleForTesting
  Future<void> handlePendingUpdateForTesting() => _handlePendingUpdate();

  @visibleForTesting
  Future<void> applyStaleRefreshOutcomeForTesting() =>
      _applyStaleRefreshOutcome();

  @visibleForTesting
  set isStartupCheckRunningForTesting(bool value) =>
      _isStartupCheckRunning = value;

  @visibleForTesting
  bool get hasPendingUpdateForTesting => _hasPendingUpdate;

  @visibleForTesting
  set hasPendingUpdateForTesting(bool value) => _hasPendingUpdate = value;

  @visibleForTesting
  void rebuildManifestCacheForTesting(Map<String, dynamic> root) {
    _rebuildFromRoot(root);
  }

  @visibleForTesting
  Future<void> loadCachedStateForTesting() => _loadCachedState();

  @visibleForTesting
  int? get lastUpdatedAtForTesting => _lastUpdatedAt;

  @visibleForTesting
  Map<String, dynamic> get artifactCacheForTesting =>
      Map.unmodifiable(_artifactCache);

  @visibleForTesting
  Future<String?> decodeManifestBodyForTesting(http.Response resp) =>
      _decodePossiblyBrotliOffUi(resp);

  @visibleForTesting
  Future<void> saveCachedStateForTesting(
    String manifestJson, {
    required String? etag,
    required int? lastUpdatedAt,
    String? encryptedEnvelope,
  }) =>
      _saveCachedState(
        manifestJson,
        etag: etag,
        lastUpdatedAt: lastUpdatedAt,
        encryptedEnvelope: encryptedEnvelope,
      );

  @visibleForTesting
  Future<void> refreshIfStaleForTesting() => _refreshIfStale();

  Future<void> _refreshTranslationsAtRuntime() async {
    try {
      final context = Utils.globalAppKey.currentContext;
      if (context == null) {
        if (kDebugMode) {
          debugPrint(
              'CdnProvider: Skip i18n runtime refresh (no app context available)');
        }
        return;
      }

      await FlutterI18n.refresh(context, Ensemble().locale);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('CdnProvider: Failed to refresh i18n runtime state: $e');
      }
    }
  }
}

/// A manifest parsed off the UI isolate: plain data, so it can be sent back.
class _ParsedManifest {
  final Map<String, dynamic> artifactCache = {};
  final Map<String, String> screenNameMappings = {};
  String? homeMapping;
  String? themeMapping;
  String? defaultLocale;
  final Map<String, String> secrets = {};
  String? baseUrl;
  bool? useBrowserUrl;
  final Map<String, dynamic> envVars = {};
}
