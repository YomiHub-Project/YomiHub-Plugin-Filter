# Hướng dẫn tích hợp Bộ lọc Mới (`New Filter`) vào 5 loại tiện ích

Tài liệu này hướng dẫn tác giả tiện ích và lập trình viên cách khai báo bộ lọc chuẩn để hoạt động mượt mà với **sheet `New Filter` (`FilterV2Sheet`)** của `YomiHub-Plugin-Filter` trên cả 5 runtime mở rộng: **Mangayomi JS**, **Mihon / Aniyomi APK**, **Kotatsu**, **LNReader**, và **vBook**.

---

## 1. Quy tắc cốt lõi của `New Filter` (`FilterV2Sheet`)

1. **Cưỡng chế 100% lựa chọn là ô chọn (Checkbox-only):**
   - Từ YomiHub 0.6.0+, mọi lựa chọn trong bộ lọc **phải hiển thị dưới dạng ô chọn** (không dùng dropdown `DropdownButton`, chip chọn hoặc radio rời):
     - `SelectFilter` → `YomiSelectCheckboxes` (hỗ trợ chọn nhiều ô `SelectFilter.multi` / `yh_multi` trừ Sắp xếp & Tìm theo; ứng dụng tự chạy tìm kiếm từng ô rồi gộp kết quả).
     - `SortFilter` → `YomiSortCheckboxes` (ô chọn kèm mũi tên `↑`/`↓` khi bấm lại mục đang chọn).
     - `TriStateFilter` → `YomiTriCheckbox` (3 trạng thái: `0` tắt → `1` bao gồm → `2` loại trừ, tô màu lỗi).
     - `CheckBoxFilter` → `CheckboxListTile`.
   - Ngưỡng hiển thị mặc định (`filter_checkbox.dart`): `kYomiFilterOpenMax = 8` (tự mở sẵn nhóm ≤ 8 mục), `kYomiFilterSearchMin = 15` (tự bật ô tìm kiếm trong nhóm ≥ 15 mục), bọc trong `YomiFilterStorageScope` để tránh lỗi ép kiểu `PageStorage` khi cuộn.
2. **10 nhóm chính cố định + 1 nhóm `Khác` (`FilterV2Section`):**
   - Thứ tự cố định trong `kFilterV2PrimarySections`:
     1. `sort` (*Sắp Xếp*)
     2. `status` (*Tình Trạng*)
     3. `category` (*Danh Mục*)
     4. `contentRating` (*Phân Loại Nội Dung*)
     5. `country` (*Quốc Gia Phát Hành*)
     6. `releaseYear` (*Năm Phát Hành*)
     7. `searchBy` (*Tìm Theo*)
     8. `rating` (*Đánh Giá*)
     9. `translation` (*Bản Dịch*)
     10. `genre` (*Thể Loại*)
     11. `other` (*Khác* — chỉ hiện khi không khớp 10 nhóm trên)
3. **Cách bộ phân loại `groupFiltersV2` nhận diện nhóm:**
   - Ưu tiên 1: trường `type` khớp `kFilterV2TypeHints` (vd. `"sort"`, `"status"`, `"category"`, `"country"`, `"ratings"`, `"year"`, `"searchby"`, `"rating"`, `"lang"`, `"genre"`).
   - Ưu tiên 2: từ khóa trong `name` khớp `kFilterV2Keywords` (hỗ trợ tiếng Việt, Anh, Nhật, Trung, Hàn, Nga, Pháp, Tây Ban Nha, Bồ Đào Nha…).
   - `HeaderFilter` có tên khớp một nhóm sẽ gán ngữ cảnh cho các `CheckBoxFilter`/`TriStateFilter`/`SelectFilter`/`TextFilter` phẳng nằm ngay sau nó cho tới khi gặp `SeparatorFilter` hoặc `GroupFilter`.
   - `TriStateFilter` ở cấp ngoài cùng không khớp từ khóa nào khác mặc định đi vào `FilterV2Section.genre`.

---

## 2. Mangayomi JS (`MProvider`)

### Cách hoạt động trong YomiHub
`JsExtensionService` (`overlay/lib/eval/javascript/service.dart`) gọi `extention.getFilterList()` và chuyển JSON qua `fromJsonFilterValuesToList()` (`overlay/lib/eval/model/filter.dart`). Khi người dùng bấm **Áp dụng**, `search(query, page, filters)` nhận mảng JSON đã cập nhật `state`.

### Lưu ý chuẩn hóa cho `New Filter`
- Đặt `type` rõ ràng (không bắt buộc nhưng giúp `kFilterV2TypeHints` phân loại chính xác 100% bất kể ngôn ngữ).
- Với `SelectFilter`, có thể chọn nhiều ô nếu tên không thuộc nhóm `sort`/`searchBy`; `services/search.dart` sẽ gọi `search()` tuần tự theo từng chỉ số trong `SelectFilter.multi` rồi gộp kết quả.
- Tránh trả `getFilterList()` rỗng nếu nguồn có bộ lọc động theo trang web — hãy cache hoặc trả bộ lọc cơ bản ngay, phần thể loại tải động sẽ được `YomiFilterLoader.loadAll()` nạp tiếp.

### Ví dụ mã Mangayomi JS

```javascript
class DefaultExtension extends MProvider {
  getFilterList() {
    return [
      {
        type_name: "SortFilter",
        type: "sort",
        name: "Sắp xếp",
        state: { index: 0, ascending: false, type_name: "SortState" },
        values: [
          { type_name: "SelectOption", name: "Mới cập nhật", value: "updated" },
          { type_name: "SelectOption", name: "Lượt xem", value: "views" },
          { type_name: "SelectOption", name: "Đánh giá", value: "rating" }
        ]
      },
      {
        type_name: "SelectFilter",
        type: "status",
        name: "Tình trạng",
        state: 0,
        values: [
          { type_name: "SelectOption", name: "Tất cả", value: "all" },
          { type_name: "SelectOption", name: "Đang tiến hành", value: "ongoing" },
          { type_name: "SelectOption", name: "Hoàn thành", value: "completed" }
        ]
      },
      {
        type_name: "SelectFilter",
        type: "country",
        name: "Quốc gia phát hành",
        state: 0,
        values: [
          { type_name: "SelectOption", name: "Tất cả", value: "" },
          { type_name: "SelectOption", name: "Nhật Bản (Manga)", value: "jp" },
          { type_name: "SelectOption", name: "Hàn Quốc (Manhwa)", value: "kr" },
          { type_name: "SelectOption", name: "Trung Quốc (Manhua)", value: "cn" }
        ]
      },
      {
        type_name: "GroupFilter",
        type: "genre",
        name: "Thể loại",
        state: [
          { type_name: "TriState", name: "Action", value: "action", state: 0 },
          { type_name: "TriState", name: "Fantasy", value: "fantasy", state: 0 },
          { type_name: "TriState", name: "Comedy", value: "comedy", state: 0 }
        ]
      }
    ];
  }

  async search(query, page, filters) {
    let sort = "updated", status = "all", country = "";
    const incGenres = [], excGenres = [];
    for (const f of filters || []) {
      if (f.type_name === "SortFilter") {
        const opt = f.values[f.state.index];
        if (opt) sort = opt.value;
      } else if (f.type_name === "SelectFilter") {
        const opt = f.values[f.state];
        if (f.type === "status" && opt) status = opt.value;
        if (f.type === "country" && opt) country = opt.value;
      } else if (f.type_name === "GroupFilter" && f.type === "genre") {
        for (const g of f.state || []) {
          if (g.state === 1) incGenres.push(g.value);
          else if (g.state === 2) excGenres.push(g.value);
        }
      }
    }
    // Gọi API/HTML của nguồn bằng sort, status, country, incGenres, excGenres...
    return { list: [], hasNextPage: false };
  }
}
```

---

## 3. Mihon / Aniyomi APK (Kotlin Bridge / M-Extension-Server)

### Cách hoạt động trong YomiHub
`MihonExtensionService` (`overlay/lib/eval/mihon/service.dart`) giao tiếp với `M-Extension-Server` (hoặc Dalvik nhúng trên Android).
- Khi mở sheet bộ lọc có dòng `"Tap 'Reset' to load filters"`, `YomiFilterLoader.loadAll()` gọi `YomiFilterRefresh.load()` (giới hạn 90s, hỗ trợ retry qua Auto-Tor nếu bị nhà mạng chặn).
- Khi gửi sang bridge (`_convertFilters` tại `overlay/lib/eval/mihon/service.dart:353`), lưu ý quy tắc đặc biệt của YomiHub 0.6.1+:
  - `CheckBoxFilter` ở cấp ngoài cùng được bọc thành `stateList: [{ name, stateBoolean, type: "CheckBoxFilter" }]` vì cầu nối Kotlin đọc `stateList[0].stateBoolean`.
  - `SelectFilter` gửi `stateInt`, `TriStateFilter` gửi `stateInt`, `SortFilter` gửi `stateSort: { ascending, index }`, `TextFilter` gửi `stateString`.

### Ví dụ mã Kotlin (Tiện ích Mihon / Aniyomi)

```kotlin
import eu.kanade.tachiyomi.source.model.Filter
import eu.kanade.tachiyomi.source.model.FilterList

class SortFilter : Filter.Sort(
    "Sort by",
    arrayOf("Latest", "Popular", "Rating"),
    Selection(0, ascending = false),
)

class StatusFilter : Filter.Select<String>(
    "Status",
    arrayOf("All", "Ongoing", "Completed"),
)

class CountryFilter : Filter.Select<String>(
    "Country of Origin",
    arrayOf("All", "Japan", "Korea", "China"),
)

class GenreFilter(name: String, val id: String) : Filter.TriState(name)

class GenreGroup(genres: List<GenreFilter>) : Filter.Group<GenreFilter>("Genres", genres)

override fun getFilterList(): FilterList = FilterList(
    SortFilter(),       // -> FilterV2Section.sort
    StatusFilter(),     // -> FilterV2Section.status
    CountryFilter(),    // -> FilterV2Section.country
    Filter.Header("Content Rating"),
    Filter.CheckBox("Safe"),   // -> FilterV2Section.contentRating (nhờ HeaderFilter)
    Filter.CheckBox("Mature"),
    GenreGroup(
        listOf(
            GenreFilter("Action", "1"),
            GenreFilter("Fantasy", "2"),
        ),
    ),                  // -> FilterV2Section.genre (TriState checkbox 3 trạng thái)
)
```

> **Mẹo tương thích:** Đặt tên nhóm bằng tiếng Anh hoặc tiếng Việt chuẩn (`Sort by`, `Status`, `Category`, `Content Rating`, `Country`, `Year`, `Author`, `Rating`, `Language`, `Genres`) để `kFilterV2Keywords` tự động xếp vào đúng 1 trong 10 thẻ chính của `FilterV2Sheet`.

---

## 4. Kotatsu (`kotatsu-parsers` + `kotatsu.js`)

### Cách hoạt động trong YomiHub
`KotatsuBridge` (`overlay/lib/yomihub/kotatsu/kotatsu_bridge.dart`) chạy parser Kotlin trên cổng loopback `47350` và sinh nguồn JS bọc bằng `overlay/assets/yomihub_extensions/kotatsu.js`.
- `kotatsu.js` chuyển đổi `KT_FILTERS` (sinh từ `MangaListFilterCapabilities` / `MangaListFilterOptions` của parser Kotatsu) thành cấu trúc `SelectFilter`, `TextFilter`, `GroupFilter` có gắn sẵn `type`:
  - `sort` → `FilterV2Section.sort`
  - `states` → `FilterV2Section.status`
  - `types`, `demographics` → `FilterV2Section.category`
  - `ratings` → `FilterV2Section.contentRating`
  - `year`, `yearFrom`, `yearTo` → `FilterV2Section.releaseYear`
  - `author` → `FilterV2Section.searchBy`
  - `locale`, `originalLocale` → `FilterV2Section.translation`
  - `tags` → `FilterV2Section.genre`
- Dù Kotatsu gốc hiển thị chip, trong YomiHub `FilterV2Sheet` và `KotatsuFilterView` đều **cưỡng chế toàn bộ thành ô chọn (`YomiSelectCheckboxes` / `YomiTriCheckbox`)**.

### Ví dụ mã Kotatsu Parser (Kotlin) & ánh xạ JS

```kotlin
// Trong MangaParser của Kotatsu:
override val availableSortOrders: Set<SortOrder> = EnumSet.of(
    SortOrder.UPDATED,
    SortOrder.POPULARITY,
    SortOrder.RATING,
)

override val filterCapabilities: MangaListFilterCapabilities
    get() = MangaListFilterCapabilities(
        isMultipleTagsSupported = true,
        isTagsExclusionSupported = true,
        isSearchSupported = true,
        isSearchWithFiltersSupported = true,
        isYearSupported = true,
        isAuthorSearchSupported = true,
    )

override suspend fun getFilterOptions(): MangaListFilterOptions = MangaListFilterOptions(
    availableTags = fetchAvailableTags(),
    availableStates = EnumSet.of(MangaState.ONGOING, MangaState.FINISHED),
    availableContentRating = EnumSet.of(ContentRating.SAFE, ContentRating.ADULT),
    availableDemographics = EnumSet.of(Demographic.SHOUNEN, Demographic.SEINEN),
    availableLocales = setOf(Locale("vi"), Locale("en")),
)
```

Khi vào `kotatsu.js`, các nhóm `GroupFilter` với `type: "tags"` tự sinh `TriStateFilter` khi `KT_FILTERS.excludeTag == true`, giúp người dùng tích bao gồm (`state = 1`) hoặc loại trừ (`state = 2`) ngay trong ô thẻ **Thể Loại** của `New Filter`.

---

## 5. LNReader (TypeScript / JS Plugin)

### Cách hoạt động trong YomiHub
`LNReaderExtensionService` (`overlay/lib/eval/lnreader/service.dart:500-577`) đọc thuộc tính `filters` của plugin LNReader và ánh xạ 5 kiểu `FilterTypes` (`@libs/filterInputs`) sang mô hình bộ lọc của YomiHub:

| LNReader `FilterTypes` | YomiHub Filter | Hiển thị trong `New Filter` |
|---|---|---|
| `FilterTypes.Picker` | `SelectFilter` | Danh sách ô chọn (checkbox) |
| `FilterTypes.TextInput` | `TextFilter` | Ô nhập liệu trong nhóm tương ứng |
| `FilterTypes.Switch` | `CheckBoxFilter` | Ô chọn bật/tắt |
| `FilterTypes.CheckboxGroup` (`Checkbox`) | `GroupFilter` chứa `CheckBoxFilter` | Thẻ gập/mở gồm các ô chọn |
| `FilterTypes.ExcludableCheckboxGroup` (`XCheckbox`) | `GroupFilter` chứa `TriStateFilter` | Thẻ gập/mở gồm các ô chọn 3 trạng thái |

### Ví dụ mã Plugin LNReader (TypeScript / JS)

```typescript
import { FilterTypes, Filters } from '@libs/filterInputs';

filters = {
  sort: {
    type: FilterTypes.Picker,
    label: 'Sắp xếp',
    value: 'latest',
    options: [
      { label: 'Mới cập nhật', value: 'latest' },
      { label: 'Xem nhiều', value: 'popular' },
      { label: 'Đánh giá cao', value: 'rating' },
    ],
  },
  status: {
    type: FilterTypes.Picker,
    label: 'Tình trạng',
    value: 'all',
    options: [
      { label: 'Tất cả', value: 'all' },
      { label: 'Đang ra', value: 'ongoing' },
      { label: 'Hoàn thành', value: 'completed' },
    ],
  },
  country: {
    type: FilterTypes.CheckboxGroup,
    label: 'Quốc gia',
    value: [],
    options: [
      { label: 'Nhật Bản', value: 'jp' },
      { label: 'Trung Quốc', value: 'cn' },
      { label: 'Hàn Quốc', value: 'kr' },
    ],
  },
  genres: {
    type: FilterTypes.ExcludableCheckboxGroup,
    label: 'Thể loại',
    value: { include: [], exclude: [] },
    options: [
      { label: 'Isekai', value: 'isekai' },
      { label: 'Fantasy', value: 'fantasy' },
      { label: 'Harem', value: 'harem' },
    ],
  },
} satisfies Filters;

async popularNovels(pageNo: number, { filters }: Plugin.PopularNovelsOptions) {
  const sort = filters?.sort?.value ?? 'latest';
  const status = filters?.status?.value ?? 'all';
  const incGenres = filters?.genres?.value?.include ?? [];
  const excGenres = filters?.genres?.value?.exclude ?? [];
  // Gửi yêu cầu HTTP với fetchApi(...)
  return [];
}
```

> **Lưu ý quan trọng:** Đặt key của đối tượng `filters` trùng với `kFilterV2TypeHints` (`sort`, `status`, `category`, `country`, `year`, `rating`, `lang`, `genres`) vì `LNReaderExtensionService` truyền chính key đó làm `filter.type` vào `SelectFilter` / `GroupFilter` / `TextFilter`.

---

## 6. vBook (`plugin.json` + `home.js` + `genre.js` + `vbook.js`)

### Cách hoạt động trong YomiHub
`VBookBridge` (`overlay/lib/yomihub/vbook/vbook_bridge.dart`) chuyển gói `plugin.zip` của vBook thành nguồn JavaScript chạy cùng runtime `overlay/assets/yomihub_extensions/vbook.js`.
Trong `vbook.js:929-941`:
- Các mục khai báo ở `home.js` (`execute()` trả danh sách tab `{ title, input, script }`) được chuyển thành `SelectFilter` có `type: "vb_tab"`, `name: "Danh mục"` → `kFilterV2TypeHints['vb_tab']` tự xếp vào nhóm **Danh Mục (`FilterV2Section.category`)**.
- Kết quả của `genre.js` (`execute()` trả danh sách `{ title, input, script }`) được lưu cache vào `SharedPreferences` (`VB_KEY + "_genres"`) và chuyển thành `SelectFilter` có `type: "vb_genre"`, `name: "Thể loại"` → `kFilterV2TypeHints['vb_genre']` tự xếp vào nhóm **Thể Loại (`FilterV2Section.genre`)**.
- Khi người dùng tích chọn nhiều ô trong `SelectFilter` (tính năng chọn nhiều ô của `New Filter`), `services/search.dart` gọi `search()` lần lượt cho từng tab/thể loại đã chọn rồi gộp kết quả.

### Ví dụ mã Tiện ích vBook

**1) `plugin.json`**
```json
{
  "metadata": {
    "name": "Example Novel",
    "author": "YomiHub",
    "version": 1,
    "source": "https://example.com",
    "regexp": "example\\.com/truyen/[^/]+/?$",
    "description": "Ví dụ tiện ích vBook tương thích New Filter",
    "locale": "vi_VN",
    "type": "novel"
  },
  "script": {
    "home": "home.js",
    "genre": "genre.js",
    "detail": "detail.js",
    "search": "search.js",
    "toc": "toc.js",
    "chap": "chap.js"
  }
}
```

**2) `src/home.js`** (tự động lên thẻ **Danh Mục** của `New Filter` dạng ô chọn)
```javascript
function execute() {
  return Response.success([
    { title: "Truyện Mới Cập Nhật", input: "https://example.com/moi-cap-nhat", script: "gen.js" },
    { title: "Truyện Hot", input: "https://example.com/hot", script: "gen.js" },
    { title: "Truyện Hoàn Thành", input: "https://example.com/hoan-thanh", script: "gen.js" }
  ]);
}
```

**3) `src/genre.js`** (tự động lên thẻ **Thể Loại** của `New Filter` dạng ô chọn)
```javascript
load("config.js");

function execute() {
  let response = fetch(BASE_URL + "/the-loai");
  if (!response.ok) return null;
  let doc = response.html();
  let genres = [];
  doc.select(".genre-list a").forEach(e => {
    genres.push({
      title: e.text().trim(),
      input: e.attr("href"),
      script: "gen.js"
    });
  });
  return Response.success(genres);
}
```

**4) Lưu ý khi dùng trên `New Filter`:**
- Vì vBook không kết hợp từ khóa tìm kiếm với duyệt danh mục/thể loại trong cùng một hàm `search.js`, `vbook.js` tự chèn `HeaderFilter("Bộ lọc chỉ dùng khi ô tìm kiếm để trống")`.
- Nếu `genre.js` chưa có sẵn trong cache ở lần mở đầu tiên, hãy bấm nút **Nạp bộ lọc** trên thanh đầu của `FilterV2Sheet` sau khi `this._genres()` chạy xong để hiển thị đủ danh sách thể loại dạng ô chọn.
