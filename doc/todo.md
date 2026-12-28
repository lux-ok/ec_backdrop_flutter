# EcBackdrop TODO

## 舊版動態特效重構（按 GC / GPU 收益排序）

共同目標：移除每幀 `setState()`、加上 `RepaintBoundary`（與 `ClipRect`）、重用 `Paint`/`Path`、補齊空色盤安全處理與靜止模式。

- [x] `ec_tv_noise_backdrop.dart`：改用 `ValueNotifier<int>`；預配並重用 `brightPoints` / `dimPoints` 兩個 `Float32List`（消除每幀 ~96 KB 配置）；掃描線合併至重用 `Path`（並依 `Size` 快取）。
- [x] `ec_aurora_backdrop.dart`：改用 `ValueNotifier<double>`；以快取的 `RadialGradient` 柔光球取代 `MaskFilter.blur(sigma: 56)`；移除空 `colors` 的 `assert` 並安全略過。
- [x] `ec_snow_backdrop.dart`：改用 `ValueNotifier<double>`；以 SoA `Float64List` 取代 `List<Record>`；以深度分桶 `drawRawPoints` 與雙層同心透明圓取代 `MaskFilter.blur`。
- [x] `ec_starfield_backdrop.dart`：改用 `ValueNotifier<double>`；以 SoA `Float64List` 取代 `List<Record>`，並重用 `Paint` 與分桶星芒 `Path`。
- [x] `ec_wave_backdrop.dart`：改用 `ValueNotifier<double>`；預配並重用單一 `Path`、`Paint` 與依 `Size` 快取的垂直漸層 `Shader`，支援空色盤安全略過。
- [x] `ec_matrix_rain_backdrop.dart`：改用 `ValueNotifier<double>`；預配 SoA TypedData 欄位資料，以單次 `drawVertices` 批次繪製漸層雨絲並以 `drawRawPoints` 分桶繪製光點。
- [x] `ec_ripple_backdrop.dart`：改用 `ValueNotifier<double>`；重用 `Paint` 並補上 `dt` 上限鉗制。

## 靜態特效優化

- [x] `ec_grid_backdrop.dart`：`.dots` / `.lines` / `.crosses` 模式於 painter 內依 `Size` 快取 `Float32List` / `Path`，並加上 `RepaintBoundary` 與 `ClipRect`。

## 測試與發布準備

- [x] 為重構的 7 個動態特效、`EcGridBackdrop`、`EcBlurBackdrop`、`EcVignetteBackdrop` 補齊 `test/ec_backdrops_test.dart`（`flutter test` 57/57 通過，28/28 特效皆已覆蓋）。
- [ ] 建立視覺預覽（Flutter Web 互動頁或輕量動圖/WebP）。
- [ ] 補上 Profile 模式 120Hz 實測數據（單幀 CPU 耗時與 GC 分配）。
- [ ] 補齊 `example/` 與確認 100% pub points（`flutter analyze` 已 0 issues；全部 28 套特效與 `flutter_ec_backdrop.dart` Dartdoc 已補齊）。
