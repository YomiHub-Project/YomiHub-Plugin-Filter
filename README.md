# YomiHub-Plugin-Filter (`yomihub_plugin_filter`)

## Tiếng Việt (VI)

Plugin giao diện Bộ Lọc Mới (New Filter) ép buộc 100% ô chọn (checkbox / tri-state) và bộ phân loại 10+1 nhóm cho mọi tiện ích (Mangayomi JS, Mihon/Aniyomi APK, Kotatsu, LNReader, vBook).

- **Kiến trúc:** Phương án A (Flutter/Dart package `yomihub_plugin_*` + dữ liệu tải được qua `manifest.json` kiểm tra SHA-256; ứng dụng chính giữ 100% Native AOT).
- **Điểm vào Dart:** `package:yomihub_plugin_filter/yomihub_plugin_filter.dart` (`YomiFilterPlugin` thực thi `YomiPlugin`).
- **Tương thích nền tảng:** Supported on Mobile, Windows, and Android TV (Film & Movie source filters).
- **Giấy phép:** GPL-3.0 (theo tệp LICENSE của repo).

### Tệp nguồn tương ứng trong `overlay/`
- `overlay/lib/yomihub/filters/filter_checkbox.dart`
- `overlay/lib/yomihub/filters/filter_v2_classifier.dart`
- `overlay/lib/yomihub/filters/filter_v2_sheet.dart`
- `overlay/lib/yomihub/filters/filter_sheet.dart`
- `overlay/lib/yomihub/filters/filter_loader.dart`
- `overlay/lib/yomihub/filters/filter_refresh.dart`
- `overlay/lib/yomihub/filters/filter_profiles.dart`
- `overlay/lib/yomihub/filters/genre_filter.dart`
- `overlay/lib/yomihub/filters/latest_emulation.dart`
- `overlay/lib/yomihub/filters/multi_select_search.dart`

---

## English (EN)

Provides the unified New Filter sheet (100% checkbox/tri-state enforced) and 10+1 section classifier across Mangayomi JS, Mihon/Aniyomi APK, Kotatsu, LNReader, and vBook runtimes.

- **Architecture:** Method A (compiled Dart/Flutter package `yomihub_plugin_*` + downloadable data bundle via SHA-256 verified `manifest.json`; host app remains 100% Native AOT).
- **Dart Entrypoint:** `package:yomihub_plugin_filter/yomihub_plugin_filter.dart` (`YomiFilterPlugin` implementing `YomiPlugin`).
- **Platform Support:** Supported on Mobile, Windows, and Android TV (Film & Movie source filters).
- **License:** GPL-3.0 (see the repository LICENSE file).
