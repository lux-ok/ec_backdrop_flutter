# EcBackdrop Design & Performance Guide

本文件定義 `flutter_ec_layout` 中 `EcBackdrop` 模組的**架構標準、效能紅線、競爭差異化原則**，以及**既有舊版特效的重構清單**。凡未來新增或重構任何 `EcBackdrop` 特效，均須遵守本指南。

---

## 1. 現況盤點（共 28 種特效）

### A. 靜態無動畫特效（3 種 — 無 `Ticker`、無 `setState`）
- `EcBlurBackdrop` (`EcBackdrop.blur`)
- `EcGridBackdrop` (`EcBackdrop.grid`)
- `EcVignetteBackdrop` (`EcBackdrop.vignette`)

### B. 現代高效能架構（18 種 — 零 `setState`、`RepaintBoundary`、極低 GC）
皆已採用 `ChangeNotifier` / `ValueNotifier` 驅動 `CustomPainter(repaint: ...)`、預配 TypedData 緩衝區與重用 `Path`/`Paint`：
- `EcBirdsBackdrop` (`birds`)
- `EcFlowFieldBackdrop` (`flowField`)、`EcFirefliesBackdrop` (`fireflies`)、`EcPetalsBackdrop` (`petals`)
- `EcPlexusBackdrop` (`plexus`)、`EcLowPolyBackdrop` (`lowPoly`)、`EcLissajousBackdrop` (`lissajous`)、`EcGameOfLifeBackdrop` (`gameOfLife`)
- `EcMetaballsBackdrop` (`metaballs`)、`EcCausticsBackdrop` (`caustics`)
- `EcTopographicBackdrop` (`topographic`)、`EcBokehBackdrop` (`bokeh`)、`EcHalftoneBackdrop` (`halftone`)、`EcRainBackdrop` (`rain`)
- `EcLightningBackdrop` (`lightning`)、`EcRadarBackdrop` (`radar`)、`EcWarpBackdrop` (`warp`)、`EcDnaHelixBackdrop` (`dnaHelix`)

### C. 待重構的舊版動態特效（7 種 — 目前仍使用 `setState`）

| 檔案 | 目前問題 | 重構目標 |
| :--- | :--- | :--- |
| `ec_aurora_backdrop.dart` | 每幀 `setState()`；缺少 `RepaintBoundary`；迴圈內每幀 `new Paint()`；使用高耗能 `MaskFilter.blur(sigma: 56)`；空 `colors` 會觸發 `assert` | 改用 `ValueNotifier<double>` + `RepaintBoundary`；重用 `Paint`；以 `RadialGradient` 柔光球取代或降低 `MaskFilter.blur` 開銷；空色盤安全略過 |
| `ec_matrix_rain_backdrop.dart` | 每幀 `setState()`；缺少 `RepaintBoundary`；每幀新建 `Paint` | 改用 `ValueNotifier<double>` + `RepaintBoundary`；重用 `Paint` 與預配 TypedData 欄位資料 |
| `ec_ripple_backdrop.dart` | 每幀 `setState()`；缺少 `RepaintBoundary`；每幀新建 `Paint` | 改用 `ValueNotifier<double>` + `RepaintBoundary`；重用 `Paint` |
| `ec_snow_backdrop.dart` | 每幀 `setState()`；缺少 `RepaintBoundary`；前景雪花使用 `MaskFilter.blur`；使用 `List<Record>` | 改用 `ValueNotifier<double>` + `RepaintBoundary`；改以 SoA `Float64List` 儲存雪花；用雙層同心透明圓取代 `MaskFilter.blur` |
| `ec_starfield_backdrop.dart` | 每幀 `setState()`；缺少 `RepaintBoundary`；每幀新建 `Paint`；使用 `List<Record>` | 改用 `ValueNotifier<double>` + `RepaintBoundary`；改以 SoA `Float64List` + 重用 `Paint` |
| `ec_tv_noise_backdrop.dart` | 每幀 `setState()`；缺少 `RepaintBoundary` 與 `ClipRect`；**每幀於 `paint()` 內重新配置兩個 `Float32List(count * 2)`（高 GC 壓力）**；掃描線每幀重建 `Paint` | 改用 `ValueNotifier<int>` + `RepaintBoundary` + `ClipRect`；預配並重用 `brightPoints` / `dimPoints` 兩個 `Float32List`；合併掃描線進重用 `Path` |
| `ec_wave_backdrop.dart` | 每幀 `setState()`；缺少 `RepaintBoundary`；每幀每層新建 `Path` 與 `Paint` | 改用 `ValueNotifier<double>` + `RepaintBoundary`；預配並重用單一 `Path` 與 `Paint` |

> **補充（靜態特例檢查）**：`ec_grid_backdrop.dart` 的 `.dots` 模式目前在每次 `paint()` 也會新建 `Float32List`；雖然是靜態元件重繪頻率低，重構時可一併在 painter 內依 `Size` 快取 `Float32List` 並加上 `RepaintBoundary`。

---

## 2. 高效能設計標準（所有新增與重構特效必守規範）

### 規範 1：嚴禁以 `setState()` 驅動動畫幀
- **禁止**在 `Ticker` 回呼內呼叫 `setState()`，避免每幀重建 Widget tree、重建 `CustomPainter` 物件並觸發 Element reconciliation。
- **標準寫法**：
  - 無狀態解析式特效（只依賴時間 `t`）：使用 `ValueNotifier<double>` 傳入 `CustomPainter(repaint: _time)`。
  - 有狀態模擬特效（如 Boids、Flow Field、Game of Life）：建立繼承 `ChangeNotifier` 的輕量模擬器（例如 `_BoidFlock`），由 `Ticker` 呼叫 `step(dt)` 後 `notifyListeners()`。
- 所有動態背景外層**必須**包覆 `RepaintBoundary(child: ClipRect(child: CustomPaint(...)))`，徹底隔離重繪髒區域（dirty rect），避免影響上層 `EcDrawer` 或頁面內容。

### 規範 2：零耗電靜止模式（Idle / Frozen Mode）
- 當速度參數為 `0.0`（或所有動畫速率參數皆為 `0.0`，如 `speed == 0.0 && flapSpeed == 0.0`）時，**必須停用並釋放 `Ticker`**（`_ticker?.dispose(); _ticker = null;`）。
- 靜止狀態下仍須正常渲染第 0 幀的完整畫面，且在 Widget test 中 `await tester.pumpAndSettle()` 必須能立即結束（證明沒有殘留的排程幀）。
- 與 `EcDrawerStack` 的離屏 `TickerMode` 機制天然協同，抽屜關閉時零 CPU 耗電。

### 規範 3：模擬熱迴圈零配置（SoA TypedData + 物件重用）
- **資料結構優先使用 SoA（Structure of Arrays）**：以預先配置的 `Float64List`、`Float32List`、`Uint8List`、`Uint16List`、`Int32List` 儲存粒子或網格狀態，僅在數量或解析度變更時重新配置。
- **重用繪圖物件**：`Path` 與 `Paint` 應宣告為 `CustomPainter` 的 `final` 成員並於每幀呼叫 `_path.reset()`，**嚴禁**在每幀或粒子迴圈內 `new Path()`、`new Paint()`、`new List()`、`new Map()`。
- 避免在 $O(N^2)$ 內層迴圈產生任何 `Offset`、`Rect` 或 Record 物件；距離判斷一律先比較距離平方 `distSq`，確認命中後才開根號 `math.sqrt`。

### 規範 4：鄰居查詢演算法縮放（$O(N)$ 優先於 $O(N^2)$）
- 凡涉及粒子間鄰居互動或連線（如 `birds`、`plexus`），當數量超過門檻（如 `N > 48`）時，**必須使用零配置 Spatial Hash Grid**（以固定長度 `Int32List cellHead` + `Int32List nextItem` 實作鏈結串列，每幀僅做 `cellHead.fillRange(0, totalCells, -1)`），將鄰居搜尋壓低至近似 $O(N)$。

### 規範 5：GPU 友善的批次繪製
依圖形類型選擇最低 draw-call 方案：
1. **三角網格 / 連續場著色**（如 `lowPoly`、`caustics`）：優先使用 `canvas.drawVertices(ui.Vertices.raw(...))`，**單次 GPU draw call** 繪製完整網格。
2. **均勻點雲**（如 `plexus` 節點、`tvNoise`、`grid.dots`）：使用 `canvas.drawRawPoints(ui.PointMode.points, float32Buffer, paint)`。
3. **大量同色向量圖形**（如 `birds`、`petals`、`flowField`、`rain`、`warp`、`topographic`、`metaballs`）：按顏色分組並合併至單一 `Path`，**每種顏色每幀僅呼叫 1 次 `canvas.drawPath`**。
4. **避免每粒子矩陣堆疊**：旋轉/縮放優先用單位前向向量 `(fx, fy)` 與垂直向量 `(-fy, fx)` 直接做 2D 基底投影，避免每隻粒子呼叫 `canvas.save()/translate()/rotate()/restore()` 與 `atan2`。
5. **嚴禁在粒子迴圈中使用 `MaskFilter.blur` 或 `canvas.saveLayer`**：光暈效果改用 2～3 層同心低透明度圓形或雙層筆觸（粗淡外光 + 細亮內芯）模擬，GPU 成本低一個數量級。

### 規範 6：安全的時間步進（`dt`）與自適應縮放
- 所有有狀態模擬的幀時間差 `dt` **必須限制上限**（`dt > 0.05 ? 0.05 : dt`），防止 App 切回背景再恢復時粒子瞬間飛出或物理爆炸。
- 視窗尺寸變更時，於 `ensureSize(size)` 內按比例縮放既有座標（且**不可**在 `paint()` 期間呼叫 `notifyListeners()`），確保視窗縮放或螢幕旋轉時畫面平滑連續。

### 規範 7：統一的 API、無障礙與測試標準
- **建構子風格**：使用 Dart 3 primary constructor `class const EcXxxBackdrop(...) extends StatefulWidget implements EcBackdrop`，並在 `EcBackdrop` 補上對應 `const factory EcBackdrop.xxx(...) = EcXxxBackdrop;`（依字母排序）。
- **透明底原則**：除全覆蓋網格（如 `lowPoly`）外，預設背景皆須為透明，方便直接疊在 `EcDrawerScrim.background`、`EcDrawer.background`、`EcFlexItem.background` 或任意圖片之上。
- **安全的 `const` 斷言**：禁止在 `const` 建構子 `assert` 中呼叫非 const 屬性（如 `colors.isNotEmpty`）；空色盤須於執行期安全略過而不拋例外。
- **完整 Dartdoc**：類別、enum、typedef 與每個參數皆須撰寫 `///` 文件（含預設值、範圍與可直接複製的程式碼範例）。
- **必備測試項目**：每個特效至少包含「動態多幀渲染 + 參數/尺寸動態更新」與「`speed: 0.0` 下 `pumpAndSettle()` 立即完成」兩項測試。

---

## 3. 與 pub.dev 低品質套件的差異化護城河

市面上多數 Flutter 背景套件（如老牌 `animated_background` 或單一粒子套件）常見以下痛點，本庫以這些對比作為長期品質標準：

| 維度 | 常見低品質 pub.dev 套件 | `EcBackdrop` 標準 |
| :--- | :--- | :--- |
| **API 整合成本** | 要求呼叫端寫 `StatefulWidget`、`TickerProviderStateMixin` 並手動傳 `vsync` 或管理 `Controller` | 全系列統一 `const EcBackdrop.xxx()`，零樣板程式碼 |
| **渲染驅動方式** | 每幀呼叫 `setState()` 重建整個子樹，或缺乏 `RepaintBoundary` 導致整頁重繪 | `ChangeNotifier`/`ValueNotifier` 綁定 `repaint` + `RepaintBoundary` 隔離 |
| **記憶體與 GC** | 迴圈內每幀 `new Offset`/`Paint`/`Path`/`List`，高刷新率手機易卡頓 | SoA TypedData 預配 + 空間雜湊網格 + 批次 `Path` / `drawVertices` |
| **跨平台與依賴** | 依賴額外套件或 `.frag` Shader 資產設定，Web/測試環境容易報錯 | **零外部依賴、零 Shader 資產設定**，全平台含 `flutter test` 開箱即用 |
| **GPU 濾鏡濫用** | 對數十個粒子套用 `MaskFilter.blur` 或 `BackdropFilter` 導致低階機掉幀 | 除專用 `EcBackdrop.blur` 外，以光學幾何/同心層次取代模糊濾鏡 |
| **靜止與離屏省電** | 動畫參數為 0 仍空轉 `Ticker` | `speed: 0.0` 自動銷毀 `Ticker`，並原生配合 `EcDrawerStack` 離屏休眠 |
| **文件與測試** | 缺乏參數說明、無自動化測試 | 全參數完整 Dartdoc + 完整 Widget 測試覆蓋 |

---

## 4. 舊版 7 個特效重構計畫（待確認後執行）

重構順序建議（由 GC / GPU 收益最高者開始）：
1. **`ec_tv_noise_backdrop.dart`**：移除 `setState()`、加上 `RepaintBoundary` + `ClipRect`、預配重用 `Float32List`（消除每幀 ~96 KB 配置）、掃描線改批次 `Path`。
2. **`ec_aurora_backdrop.dart`**：移除 `setState()`、加上 `RepaintBoundary`、重用 `Paint`、以 `RadialGradient` 柔光球優化大面積 `MaskFilter.blur`、支援空色盤安全略過。
3. **`ec_snow_backdrop.dart`**：移除 `setState()`、加上 `RepaintBoundary`、改用 SoA `Float64List`、前景雪花光暈改以雙層透明圓取代 `MaskFilter.blur`。
4. **`ec_starfield_backdrop.dart`**：移除 `setState()`、加上 `RepaintBoundary`、改用 SoA `Float64List` + 重用 `Paint`。
5. **`ec_wave_backdrop.dart`**：移除 `setState()`、加上 `RepaintBoundary`、重用單一 `Path` + `Paint`。
6. **`ec_matrix_rain_backdrop.dart`**：移除 `setState()`、加上 `RepaintBoundary`、重用 `Paint` 與預配緩衝區。
7. **`ec_ripple_backdrop.dart`**：移除 `setState()`、加上 `RepaintBoundary`、重用 `Paint`。
8. **補齊測試**：為全部 7 個重構後的舊特效補上 `test/ec_backdrops_test.dart` 動畫與 `speed: 0.0` 靜止測試，確保 28 套特效 100% 通過統一標準。
