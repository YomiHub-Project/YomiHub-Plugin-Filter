import 'yomi_plugin.dart';

/// Entry point for `YomiHub-Plugin-Filter` (Method A).
class YomiFilterPlugin implements YomiPlugin {
  bool _enabled = true;

  @override
  String get id => 'yomihub-plugin-filter';

  @override
  String get name => 'YomiHub Plugin Filter';

  @override
  String get version => '0.6.8';

  @override
  String get minAppVersion => '0.6.8';

  @override
  String get dataManifestUrl =>
      'https://raw.githubusercontent.com/YomiHub-Project/YomiHub-Plugin-Filter/main/manifest.json';

  @override
  bool get isEnabled => _enabled;

  @override
  Future<void> enable() async {
    _enabled = true;
  }

  @override
  Future<void> disable() async {
    _enabled = false;
  }

  /// All 10 primary sections + `other` in the New Filter sheet.
  static const List<String> sectionOrder = [
    'sort',
    'status',
    'category',
    'contentRating',
    'country',
    'releaseYear',
    'searchBy',
    'rating',
    'translation',
    'genre',
    'other',
  ];

  /// Enforces checkbox-only UI for SelectFilter, SortFilter, and TriStateFilter.
  bool get enforceCheckboxOnly => true;

  /// Supported extension runtimes documented in `docs/INTEGRATION_GUIDE.md`.
  static const List<String> supportedRuntimes = [
    'mangayomi_js',
    'mihon_aniyomi_apk',
    'kotatsu',
    'lnreader',
    'vbook',
  ];
}
