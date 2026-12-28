# EcBackdrop TODO

## 舊版動態特效重構（按 GC / GPU 收益排序）

共同目標：移除每幀 `setState()`、加上 `RepaintBoundary`（與 `ClipRect`）、重用 `Paint`/`Path`、補齊空色盤安全處理與靜止模式。

- [ ] `ec_tv_noise_backdrop.dart`：改用 `ValueNotifier<int>`；預配並重用 `brightPoints` / `dimPoints` 兩個 `Float32List`（消除每幀 ~96 KB 配置）；掃描線合併至重用 `Path`。
- [ ] `ec_aurora_backdrop.dart`：改用 `ValueNotifier<double>`；以 `RadialGradient` 柔光球取代或降低 `MaskFilter.blur(sigma: 56)` 開銷；移除空 `colors` 的 `assert` 並安全略過。
- [ ] `ec_snow_backdrop.dart`：改用 `ValueNotifier<double>`；以 SoA `Float64List` 取代 `List<Record>`；前景雪花改以雙層同心透明圓取代 `MaskFilter.blur`。
- [ ] `ec_starfield_backdrop.dart`：改用 `ValueNotifier<double>`；以 SoA `Float64List` 取代 `List<Record>`。
- [ ] `ec_wave_backdrop.dart`：改用 `ValueNotifier<double>`；預配並重用單一 `Path` 與 `Paint`。
- [ ] `ec_matrix_rain_backdrop.dart`：改用 `ValueNotifier<double>`；預配 TypedData 欄位資料並重用 `Paint`。
- [ ] `ec_ripple_backdrop.dart`：改用 `ValueNotifier<double>`；重用 `Paint`。

## 靜態特效優化

- [ ] `ec_grid_backdrop.dart`：`.dots` 模式在 painter 內依 `Size` 快取 `Float32List` 並加上 `RepaintBoundary`。

## 測試與發布準備

- [ ] 為上述 7 個重構後特效補齊 `test/ec_backdrops_test.dart`（多幀動態渲染、參數/尺寸更新、`speed: 0.0` `pumpAndSettle()` 靜止測試）。
- [ ] 建立視覺預覽（Flutter Web 互動頁或輕量動圖/WebP）。
- [ ] 補上 Profile 模式 120Hz 實測數據（單幀 CPU 耗時與 GC 分配）。
- [ ] 補齊 `example/`、Dartdoc、零 analyzer warning，確保 100% pub points。
