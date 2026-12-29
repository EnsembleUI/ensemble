import 'package:ensemble/framework/dotenv_bundle.dart';
import 'package:ensemble/util/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

class LocalAssetsService {
  static List<String> localAssets = [];

  /// Bundle path for each filename discovered during [initialize].
  /// Image loading uses this so a file found under the local app directory
  /// still resolves when definitions come from CDN, Ensemble, or remote.
  static final Map<String, String> bundledAssetPaths = {};
  static bool _isInitialized = false;

  /// Builds the env map used for local asset discovery.
  /// Values from `.env.assets` intentionally override app config values so
  /// local assets can replace remote URLs during local development.
  static Map<String, dynamic> mergeAssetEnvVariables(
    Map<String, dynamic>? envVariables,
    Iterable<Map<String, String>> envAssetSources,
  ) {
    final Map<String, dynamic> assetEnvVariables = {};
    if (envVariables != null) {
      assetEnvVariables.addAll(envVariables);
    }
    for (final source in envAssetSources) {
      assetEnvVariables.addAll(source);
    }
    return assetEnvVariables;
  }

  /// Clears the scan so tests can run startup more than once.
  @visibleForTesting
  static void reset() {
    localAssets = [];
    bundledAssetPaths.clear();
    _isInitialized = false;
  }

  /// Scans configured asset environment values and records only the assets
  /// that are actually bundled with the app.
  ///
  /// Returns the `.env.assets` entries that were applied.
  static Future<Map<String, String>> initialize(
      Map<String, dynamic>? envVariables, YamlMap definations) async {
    bundledAssetPaths.clear();
    final Map<String, String> envAssets = await _loadEnvAssets(definations);
    if (envVariables != null && envAssets.isNotEmpty) {
      envVariables.addAll(envAssets);
    }
    final Map<String, dynamic> assetEnvVariables = mergeAssetEnvVariables(
      envVariables,
      [envAssets],
    );

    List<String> foundAssets = [];
    if (assetEnvVariables.isNotEmpty) {
      // Read the bundle's asset list once, so checking a bundled file does not
      // read the whole file into memory.
      final Set<String>? bundleAssetKeys = await _loadBundleAssetKeys();
      for (var entry in assetEnvVariables.entries) {
        // App configuration may include numeric and boolean settings alongside
        // asset URLs. Only string values can name an asset; passing another
        // value to getAssetName throws during otherwise normal app startup.
        if (entry.value is! String || entry.value.isEmpty) continue;
        String assetName = Utils.getAssetName(entry.value as String);
        // A base URL such as `https://.../assets/` has no filename. Treating
        // its empty last path segment as a bundled asset can mark the assets
        // directory itself as an image and later try to decode that directory.
        if (assetName.isEmpty) continue;
        final String? assetPath =
            await _firstExistingAsset(definations, assetName, bundleAssetKeys);

        if (assetPath != null) {
          foundAssets.add(assetName); // Store only existing assets
          bundledAssetPaths[assetName] = assetPath;
        }
      }
    }

    localAssets = foundAssets;
    _isInitialized = true;
    return envAssets;
  }

  /// Loads bundled `.env.assets` for every definition provider.
  ///
  /// The file is a client-side override (it is not fetched from CDN, Ensemble,
  /// or a remote definition host). Precedence matches `.env.config`: the
  /// app-scoped file under `definitions.local.path` when that path is set,
  /// then `.env.assets`, then `ensemble/.env.assets`. Later files win.
  static Future<Map<String, String>> _loadEnvAssets(YamlMap definations) async {
    final Map<String, String> envAssets = {};

    void merge(Map<String, String> source) {
      if (source.isNotEmpty) {
        envAssets.addAll(source);
      }
    }

    final String? localPath = _localDefinitionPath(definations);
    if (localPath != null) {
      merge(await _readDotEnvAsset('$localPath/.env.assets'));
    }
    merge(await _readDotEnvAsset('.env.assets'));
    merge(await _readDotEnvAsset('ensemble/.env.assets'));
    return envAssets;
  }

  static Future<Map<String, String>> _readDotEnvAsset(String assetPath) async {
    try {
      // Do not cache. CachingAssetBundle keeps the failed future, so the
      // first miss would be reused for every later read of this path.
      final String content =
          await rootBundle.loadString(assetPath, cache: false);
      return parseDotEnvBundleContent(content);
    } catch (_) {
      return {};
    }
  }

  /// Local definitions keep using the app directory. Other providers check
  /// `ensemble/assets` first, then the app directory when `local.path` is set,
  /// so a bundled file still resolves if definitions are remote.
  static Future<String?> _firstExistingAsset(YamlMap definations,
      String assetName, Set<String>? bundleAssetKeys) async {
    for (final String assetPath
        in _bundledAssetCandidates(definations, assetName)) {
      if (await _assetExists(assetPath, bundleAssetKeys)) {
        return assetPath;
      }
    }
    return null;
  }

  static List<String> _bundledAssetCandidates(
      YamlMap definations, String assetName) {
    final String? provider = definations['definitions']?['from']?.toString();
    final String? localPath = _localDefinitionPath(definations);
    if (provider == 'local') {
      if (localPath == null) return const [];
      return ['$localPath/assets/$assetName'];
    }
    final List<String> candidates = ['ensemble/assets/$assetName'];
    if (localPath != null) {
      candidates.add('$localPath/assets/$assetName');
    }
    return candidates;
  }

  static String? _localDefinitionPath(YamlMap definations) {
    final dynamic path = definations['definitions']?['local']?['path'];
    if (path is! String || path.isEmpty) return null;
    return path.endsWith('/') ? path.substring(0, path.length - 1) : path;
  }

  /// Returns whether a candidate asset path can be loaded from Flutter's bundle.
  ///
  /// A path in the bundle's asset list exists, so its bytes are not read.
  /// Any other path is still loaded as a fallback; a missing file just fails.
  static Future<bool> _assetExists(
      String path, Set<String>? bundleAssetKeys) async {
    if (bundleAssetKeys != null && bundleAssetKeys.contains(path)) {
      return true;
    }
    try {
      await rootBundle.load(path);
      return true;
    } catch (e) {
      return false; // Asset does not exist
    }
  }

  /// Lists every asset key in the app bundle, or null when the list cannot be
  /// read (for example a test bundle without `AssetManifest.bin`). With null,
  /// [_assetExists] loads each candidate instead.
  static Future<Set<String>?> _loadBundleAssetKeys() async {
    try {
      final AssetManifest manifest =
          await AssetManifest.loadFromAssetBundle(rootBundle);
      final List<String> keys = manifest.listAssets();
      return keys.isEmpty ? null : keys.toSet();
    } catch (_) {
      return null;
    }
  }

  /// Used by startup code to avoid repeating bundle scans.
  static bool get isInitialized => _isInitialized;
}
