# EcBackdrop 產品定位與核心賣點參考

本文件整理 `EcBackdrop` 模組的核心優勢、差異化賣點與未來獨立發布至 pub.dev 時的定位文案，供日後整理 `README.md`、套件介紹與功能規劃時參考。

---

## 1. 一句話定位（Tagline）

- **中文**：純 Flutter 零依賴、零 `setState` 極低 GC、一行 `const` 開箱即用的 28 種高幀率演算法動態背景庫。
- **English (pub.dev description draft)**：
  > Zero-dependency, zero-`setState` algorithmic backdrop effects for Flutter. 28 high-FPS procedural backgrounds with one-line `const` API, typed-data SoA physics, and automatic idle power saving.

---

## 2. 三大核心賣點

### 賣點一：真・高效能（技術護城河）
- **零 `setState()` 重建**：動畫透過 `ValueNotifier` / `ChangeNotifier` 綁定 `CustomPainter(repaint: ...)` 直接觸發 `RenderCustomPaint.markNeedsPaint()`，跳過整個 Widget `build()`、Element diff 與 Layout 階段。
- **強制圖層隔離**：所有動態背景皆包覆 `RepaintBoundary` + `ClipRect`，確保背景動畫重繪絕不牽連前景 UI。
- **極低 GC 設計**：採用 Structure of Arrays（SoA）預先配置的 `Float64List` / `Float32List` / `Uint8List` / `Int32List` 緩衝區，重用 `Path` 與 `Paint`，熱迴圈避免配置短命物件，穩定跑滿 60 / 120fps。
- **演算法與 GPU 批次優化**：
  - 鄰居互動類特效（`birds`、`plexus`）在數量增加時自動切換零配置 Spatial Hash Grid，維持近似 $O(N)$。
  - 網格類特效（`lowPoly`、`caustics`）以 `canvas.drawVertices` 單次 GPU draw call 繪製。
  - 向量粒子類（`birds`、`petals`、`flowField`、`rain`、`warp`、`topographic`、`metaballs`）按顏色合併進單一 `Path` 批次繪製，並以 2D 基底投影取代 `canvas.save/rotate/restore`。
  - 避免在粒子迴圈中濫用高耗能 `MaskFilter.blur` 與 `saveLayer`。
- **自動省電休眠**：速度設為 `0.0` 時自動銷毀 `Ticker`（零 CPU 消耗），且原生配合離屏 `TickerMode` 暫停。

### 賣點二：零外部依賴、免 Shader 資產設定、全平台開箱即用
- **Zero Dependencies**：只依賴 Flutter SDK 與 Dart 標準庫，無任何第三方套件衝突風險。
- **免 `.frag` Shader 設定**：所有效果（包含液態融球 Marching Squares 與水底焦散 Voronoi）皆以純 Dart + Flutter Canvas / `drawVertices` 實現，使用者不需要在 `pubspec.yaml` 宣告 shader 資產，也不用處理非同步 `FragmentProgram` 載入閃爍。
- **全平台一致**：Android、iOS、macOS、Windows、Linux、Web 與 `flutter test` 皆開箱即用。

### 賣點三：一行 `const` API + 28 種一站式演算法背景
- **極簡接入**：統一收攏於 `const EcBackdrop.xxx(...)` 命名空間；呼叫端**不用**寫 `StatefulWidget`、**不用**混入 `TickerProviderStateMixin` 傳 `vsync`、**不用**手動管理 `AnimationController`。
- **預設透明、隨插即用**：可直接放入 `EcDrawerScrim.background`、`EcDrawer.background`、`EcFlexItem.background` 或任意 `Stack` / 圖片上方疊加。
- **涵蓋 28 種無重複視覺風格**，開發者不必為每種效果個別安裝維護狀態參差不齊的套件：
  - **自然與有機氛圍**：`birds`（Boids 群鳥）、`flowField`（流場絲帶）、`fireflies`（螢火蟲）、`petals`（3D 落櫻/落葉）、`rain`（斜雨+水花）、`snow`（景深雪花）、`starfield`（星光閃爍）、`bokeh`（鏡頭散景）、`aurora`（極光）、`wave`（流體波浪）、`caustics`（水底焦散）、`metaballs`（液態融球）
  - **科技、幾何與科幻**：`plexus`（星座連線網）、`lowPoly`（流動低多邊形晶格）、`topographic`（動態等高線）、`halftone`（動態網點波）、`lissajous`（諧振光絲）、`gameOfLife`（生命遊戲）、`matrixRain`（數位駭客雨）、`lightning`（分形閃電）、`radar`（雷達掃描）、`warp`（星際躍遷）、`dnaHelix`（3D 雙螺旋）
  - **基礎質感與濾鏡**：`blur`（毛玻璃）、`grid`（點陣/格線/十字）、`ripple`（同心漣漪）、`tvNoise`（復古電視雜訊）、`vignette`（徑向暗角）

---

## 3. 市場對比摘要（README 宣傳對照用）

| 比較項目 | 常見舊版 / 單一背景套件 | `EcBackdrop` |
| :--- | :--- | :--- |
| 效果數量 | 通常僅 1～5 種 | **28 種**涵蓋自然 / 科技 / 液態 / 質感 |
| 呼叫方式 | 需傳 `vsync` / 自管 `Controller` | 一行 `const EcBackdrop.xxx()` |
| 重繪機制 | 常見每幀 `setState()` | `Listenable` 直推 `markNeedsPaint()` + `RepaintBoundary` |
| 記憶體 / GC | 迴圈內常新建 `Offset`/`Paint`/`Path` | SoA TypedData + 物件重用 + 空間網格 |
| 外部依賴 / Shader | 常需外部套件或 `.frag` 資產設定 | 0 外部依賴、0 資產設定、全平台含測試可用 |
| 靜止省電 | 常忘記停 `Ticker` | `speed: 0.0` 自動銷毀 `Ticker` |

---

## 4. 日後獨立拆包發布（如 `flutter_ec_backdrop`）的加分清單

1. **完成舊 7 套重構**：依 [ec_backdrop_design_guide.md](ec_backdrop_design_guide.md) 消除全部 `setState()` 與不必要的 `MaskFilter.blur`，確保 28 套 100% 符合零重建標準。
2. **補齊視覺 Showcase**：建立 Flutter Web 線上互動預覽頁（或錄製輕量動圖/WebP 預覽格），pub.dev 視覺套件最吃第一眼印象。
3. **附上實測數據**：在 README 放上 Profile 模式 120Hz 實測的單幀 CPU 耗時（ms）與 GC 分配數據，讓「高性能」有客觀證據支撐。
4. **保持 100% pub points**：補齊完整 `example/`、Dartdoc、零 analyzer warning 與完整 `flutter test` 覆蓋率。
