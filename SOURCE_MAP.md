# YomiHub-Plugin-Filter – mã nguồn bộ tính năng (YomiHub 0.6.8)

Thư mục `source/` là bản sao **mã nguồn bộ tính năng** lấy từ `overlay/` của
[YomiHub-Project](https://github.com/YomiHub-Project/YomiHub-Project) bản 0.6.8 (cùng đường dẫn tương đối).

- Theo phương án đã chốt (05/12/2026, "Phương án A"): Flutter không nạp được mã Dart mới lúc chạy, nên mã
  của bộ tính năng nằm trong repo này và được **dựng sẵn vào ứng dụng**; phần **dữ liệu** (`data/`, mô tả trong
  `manifest.json`) thì ứng dụng tự tải và cập nhật trong *Cài đặt › Bật/Tắt tính năng & Nguồn mở rộng › Plugin tính năng*
  (kiểm tra kích thước + SHA-256, giữ bản trước để khôi phục).
- Thư mục `lib/` là giao diện package `.` (`YomiPlugin`) dùng cho các bản sau, khi ứng dụng
  chuyển sang phụ thuộc trực tiếp vào package này.
- Bản này đồng bộ một chiều từ YomiHub; sửa mã thì sửa ở `overlay/` của YomiHub-Project rồi đồng bộ lại.

## Tệp (13)
- `source/lib/eval/model/filter.dart`
- `source/lib/modules/manga/home/widget/filter_widget.dart`
- `source/lib/services/get_filter_list.dart`
- `source/lib/yomihub/filters/filter_checkbox.dart`
- `source/lib/yomihub/filters/filter_loader.dart`
- `source/lib/yomihub/filters/filter_profiles.dart`
- `source/lib/yomihub/filters/filter_refresh.dart`
- `source/lib/yomihub/filters/filter_sheet.dart`
- `source/lib/yomihub/filters/filter_v2_classifier.dart`
- `source/lib/yomihub/filters/filter_v2_sheet.dart`
- `source/lib/yomihub/filters/genre_filter.dart`
- `source/lib/yomihub/filters/latest_emulation.dart`
- `source/lib/yomihub/filters/multi_select_search.dart`
