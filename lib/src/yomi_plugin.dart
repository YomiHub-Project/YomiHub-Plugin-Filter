/// Standard contract for YomiHub Method A plugins.
///
/// Method A keeps the host Flutter/Dart binary 100% Native AOT: plugin code
/// is compiled into the app as a Dart package, while [dataManifestUrl] points
/// to declarative data bundles (JSON rules, sandboxed JS shims, catalogs,
/// VPN templates) verified by SHA-256 before activation.
abstract interface class YomiPlugin {
  /// Unique plugin identifier matching `manifest.json` (`id`).
  String get id;

  /// Human-readable display name.
  String get name;

  /// Semantic version of the plugin package (`x.y.z`).
  String get version;

  /// Minimum compatible YomiHub host application version (`x.y.z`).
  String get minAppVersion;

  /// Remote HTTPS URL for this plugin's `manifest.json`.
  String get dataManifestUrl;

  /// Whether this plugin is currently enabled in the host application.
  bool get isEnabled;

  /// Enables the plugin and registers its routes, toggles, or data hooks.
  Future<void> enable();

  /// Disables the plugin and hides its entry points without deleting user data.
  Future<void> disable();
}

/// Metadata entry for a single downloadable data file in `manifest.json`.
class YomiPluginDataFile {
  final String path;
  final int size;
  final String sha256;

  const YomiPluginDataFile({
    required this.path,
    required this.size,
    required this.sha256,
  });

  factory YomiPluginDataFile.fromJson(Map<String, dynamic> json) {
    return YomiPluginDataFile(
      path: json['path'] as String,
      size: (json['size'] as num).toInt(),
      sha256: json['sha256'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'path': path,
        'size': size,
        'sha256': sha256,
      };
}

/// Parsed representation of a plugin repository's `manifest.json`.
class YomiPluginManifest {
  final String id;
  final String name;
  final String version;
  final String minAppVersion;
  final List<YomiPluginDataFile> dataFiles;
  final String changelog;

  const YomiPluginManifest({
    required this.id,
    required this.name,
    required this.version,
    required this.minAppVersion,
    required this.dataFiles,
    required this.changelog,
  });

  factory YomiPluginManifest.fromJson(Map<String, dynamic> json) {
    final rawFiles = (json['dataFiles'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    return YomiPluginManifest(
      id: json['id'] as String,
      name: json['name'] as String,
      version: json['version'] as String,
      minAppVersion: json['minAppVersion'] as String,
      dataFiles: rawFiles.map(YomiPluginDataFile.fromJson).toList(),
      changelog: json['changelog'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'version': version,
        'minAppVersion': minAppVersion,
        'dataFiles': dataFiles.map((f) => f.toJson()).toList(),
        'changelog': changelog,
      };
}
