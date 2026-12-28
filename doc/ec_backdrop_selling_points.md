# EcBackdrop 定位、優缺點與套件比較

整理 `EcBackdrop` 的核心特點、取捨與市場對照，供撰寫 `README.md` 與 pub.dev 說明參考。

## 定位摘要

- **中文**：純 Flutter 零依賴、零 `setState`、一行 `const` 使用的 28 種演算法動態背景庫。
- **English (pub.dev description)**：Zero-dependency, zero-`setState` algorithmic backdrop effects for Flutter. 28 procedural backgrounds with a one-line `const` API, SoA typed-data physics, and idle power saving.

## 優點與差異化

1. **低接入門檻**：統一 `const EcBackdrop.xxx(...)` 介面，無須 `StatefulWidget`、`TickerProviderStateMixin`、`vsync` 或手動管理 `AnimationController`；預設透明底，可直接疊加於任意 Widget。
2. **渲染與記憶體效能**：
   - `ValueNotifier` / `ChangeNotifier` 直接驅動 `CustomPainter(repaint: ...)`，跳過 Widget rebuild 與 Layout。
   - 外層隔離 `RepaintBoundary` + `ClipRect`，重繪不影響前景 UI。
   - SoA TypedData 預配、物件重用、Spatial Hash Grid（近似 $O(N)$）、`drawVertices` / `drawRawPoints` / 單 `Path` 批次繪製。
   - `speed: 0.0` 自動釋放 `Ticker`，並配合離屏 `TickerMode` 暫停。
3. **零外部依賴與免 Shader 設定**：僅依賴 Flutter SDK，無須在 `pubspec.yaml` 設定 `.frag` 資產或處理非同步載入，全平台（含 Web 與 `flutter test`）開箱即用。
4. **一站式 28 種效果**：
   - 自然/有機：`birds`、`flowField`、`fireflies`、`petals`、`rain`、`snow`、`starfield`、`bokeh`、`aurora`、`wave`、`caustics`、`metaballs`
   - 科技/幾何：`plexus`、`lowPoly`、`topographic`、`halftone`、`lissajous`、`gameOfLife`、`matrixRain`、`lightning`、`radar`、`warp`、`dnaHelix`
   - 質感/濾鏡：`blur`、`grid`、`ripple`、`tvNoise`、`vignette`

## 限制與取捨

- **純 Canvas / CPU 模擬**：不依賴自訂 GLSL Fragment Shader，雖然省去資產設定與跨平台相容問題，但在極高解析度或極複雜像素級著色場景下，上限不如原生 GPU Shader。
- **重構進度**：目前 28 種特效中已有 21 種（3 靜態 + 18 動態）符合零 `setState` 標準，其餘 7 種舊版特效待重構（詳見 [todo.md](todo.md)）。

## 與常見 Flutter 背景套件比較

| 比較項目 | 常見舊版 / 單一背景套件 | `EcBackdrop` |
| :--- | :--- | :--- |
| 效果數量 | 通常 1～5 種 | 28 種（自然 / 科技 / 質感） |
| 整合成本 | 需自管 `vsync` / `Controller` | 一行 `const EcBackdrop.xxx()` |
| 重繪機制 | 常見每幀 `setState()`、缺 `RepaintBoundary` | `Listenable` 直推重繪 + `RepaintBoundary` |
| 記憶體 / GC | 迴圈內新建 `Offset`/`Paint`/`Path`/`List` | SoA TypedData + 物件重用 + 空間網格 |
| GPU 濾鏡 | 常於粒子迴圈濫用 `MaskFilter.blur` | 除 `blur` 外，以幾何/同心層次取代 |
| 依賴與資產 | 常需第三方依賴或 `.frag` Shader 設定 | 0 外部依賴、0 資產設定、全平台含測試可用 |
| 靜止省電 | 速率為 0 仍空轉 `Ticker` | `speed: 0.0` 自動銷毀 `Ticker` |
| 文件與測試 | 常見缺少參數說明與自動化測試 | 完整 Dartdoc + Widget 測試覆蓋 |
