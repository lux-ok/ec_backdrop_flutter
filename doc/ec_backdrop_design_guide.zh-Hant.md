# EcBackdrop Design Guide

> Language: [English](ec_backdrop_design_guide.md) | 繁體中文

新增或重構 `EcBackdrop` 特效時須遵守以下規範。

## 1. 動畫驅動與圖層隔離

- **禁止每幀 `setState()`**：
  - 純時間解析特效：以 `ValueNotifier<double>` 傳入 `CustomPainter(repaint: _time)`。
  - 有狀態模擬特效：建立繼承 `ChangeNotifier` 的模擬器，由 `Ticker` 呼叫 `step(dt)` 後 `notifyListeners()`。
- **強制隔離重繪**：所有動態背景外層須包覆 `RepaintBoundary(child: ClipRect(child: CustomPaint(...)))`。

## 2. 靜止省電（Idle Mode）

- 當所有速率參數為 `0.0`、`autoStart` 為 `false`，或透過 `EcBackdropController` 呼叫 `pause()` / `stop()` 時，必須停用並釋放 `Ticker`（`_ticker?.dispose(); _ticker = null;`）。
- `stopped`（`stop()` 或 `autoStart: false`）須隱藏背景（回傳 `const SizedBox.expand()`，跳過 `RepaintBoundary` 與 `CustomPaint`）、釋放 `Ticker`，並在任何 `fadeOutDuration` 完成後重置至第 0 幀。
- `paused` 保留當前幀並停用 `Ticker`；`speed == 0.0`（非 stopped 狀態）則靜態繪製第 0 幀。
- Widget test 中 `tester.pumpAndSettle()` 必須立即結束（或於淡出結束後立即結束）。

## 3. 記憶體與熱迴圈零配置

- **SoA 資料結構**：粒子/網格狀態以預配 TypedData（`Float64List`、`Float32List`、`Uint8List`、`Uint16List`、`Int32List`）儲存，僅在數量或解析度變更時重新配置。
- **重用繪圖物件**：`Path`、`Paint` 宣告為 `CustomPainter` 的 `final` 成員並以 `_path.reset()` 重用；禁止在每幀或粒子迴圈內建立 `Path`、`Paint`、`List`、`Map`、`Random`。
- **避免短命物件**：`O(N²)` 內層迴圈不建立 `Offset`、`Rect`、Record；距離判斷先比對 `distSq`，命中後才呼叫 `math.sqrt`。

## 4. 演算法與 GPU 繪製

- **鄰居查詢**：粒子互動/連線超過門檻（如 `N > 48`）時，須改用零配置 Spatial Hash Grid（固定長度 `Int32List` 鏈結串列，每幀 `fillRange(..., -1)`），維持近似 `O(N)`。
- **批次繪製**：
  - 三角網格 / 連續場：優先使用 `canvas.drawVertices(ui.Vertices.raw(...))`。
  - 均勻點雲：使用 `canvas.drawRawPoints(ui.PointMode.points, float32Buffer, paint)`。
  - 大量同色向量：按顏色合併至單一 `Path`，每色每幀僅呼叫一次 `canvas.drawPath`。
- **避免矩陣堆疊**：旋轉/縮放優先以單位前向向量 `(fx, fy)` 與垂直向量 `(-fy, fx)` 做 2D 基底投影，避免每粒子呼叫 `canvas.save/translate/rotate/restore` 與 `atan2`。
- **禁用粒子級模糊**：除專用 `EcBackdrop.blur` 外，禁止在粒子迴圈使用 `MaskFilter.blur` 或 `canvas.saveLayer`；光暈改用 2～3 層同心低透明度圓或雙層筆觸模擬。

## 5. 時間步進與尺寸自適應

- 有狀態模擬的 `dt` 須設上限（`dt > 0.05 ? 0.05 : dt`），避免切回前景時物理爆炸。
- 尺寸變更時於 `ensureSize(size)` 內按比例縮放既有座標，且不可在 `paint()` 期間呼叫 `notifyListeners()`。

## 6. API、依賴邊界、Demo、文件與測試

- **依賴邊界**：核心套件（`lib/ec_backdrop_flutter.dart`、`lib/src/backdrop/ec_*.dart`）僅能依賴 Dart SDK 與 Flutter `widgets` / `foundation` / `scheduler` / `rendering` 層，嚴禁引入任何第三方套件、`package:material_ui/material_ui.dart` 或 `package:flutter/material.dart`；只有 `lib/demo.dart` 與 `lib/src/demo/` 可引入 `package:material_ui/material_ui.dart`。
- **建構子與匯出**：使用 Dart 3 primary constructor `class const EcXxxBackdrop(...) extends StatefulWidget implements EcAnimatedBackdrop`（靜態特效使用 `extends StatelessWidget implements EcBackdrop`），在 `lib/src/backdrop/ec_backdrop.dart` 依字母順序補上 `const factory EcBackdrop.xxx(...) = EcXxxBackdrop;`，並依字母順序匯出至 `lib/ec_backdrop_flutter.dart`。
- **兩層介面與統一 `opacity`**：所有特效須實作 `EcBackdrop`（`double get opacity`，範圍 `[0.0, 1.0]`，預設 `1.0`）。於 `CustomPainter` 建構時使用 `ecScaleColorOpacity` / `ecScaleColorsOpacity` 預乘顏色 alpha（零 `saveLayer`、熱迴圈零配置）；`EcBlurBackdrop` 則直接縮放 `sigmaX`/`sigmaY` 與 tint alpha。`opacity == 0.0` 時必須跳過繪製並（動態特效）釋放 `Ticker`。所有動態特效須實作 `EcAnimatedBackdrop`（`controller`、`autoStart`、`fadeInDuration`、`fadeOutDuration`），不強制統一 `speed` 以保留無速率或多元速率特效的擴充彈性。
- **播放控制與可選淡入淡出**：所有動態特效須接受可選的 `EcBackdropController? controller` 與 `bool autoStart = true`，混入 `TickerProviderStateMixin, EcBackdropTickerMixin`，並以 `buildBackdropLayer(() => ...)` 包覆繪圖層，使 `stopped` 狀態跳過 `RepaintBoundary` 與 `CustomPaint`。相容的 `CustomPainter` 特效可暴露 `fadeInDuration` 與 `fadeOutDuration`（預設 `Duration(milliseconds: 300)`），由延遲建立的 `AnimationController` 驅動（掛載時與設為 `Duration.zero` 時零配置）。未來若新增使用 `BackdropFilter` 或與底圖混色 `BlendMode` 的特效，**不強制**支援 fade。
- **預設透明**：除全覆蓋網格（如 `lowPoly`）外，預設背景為透明，方便疊加於任意背景之上。
- **點擊事件穿透（Hit-test passthrough）**：純裝飾性背景必須忽略指標事件，確保點擊能穿透至底層元件（`EcBackdropBox.background`、`EcBackdropContainer.background` 或 `Stack` 下層元件）。動態特效透過 `EcBackdropTickerMixin.buildBackdropLayer` 自動包覆 `IgnorePointer`（`backdropIgnoresPointer` 預設 `true`）；靜態特效須於根部包覆 `IgnorePointer`。未來互動型特效可覆寫 `backdropIgnoresPointer => false`（若希望底層同時接收事件，建議使用 `HitTestBehavior.translucent`）。
- **安全 `const` 斷言**：禁止在 `const` 建構子 `assert` 呼叫非 const 屬性（如 `colors.isNotEmpty`）；空色盤於執行期安全略過。
- **互動 Demo**：新增特效須於 `lib/src/demo/widgets/ec_<name>_demo.dart` 補上互動示範與設定模型，匯出至 `lib/demo.dart`，並註冊至 `kEcBackdropDemos`（`lib/src/demo/ec_backdrop_demo_catalog.dart`）。
- **Dartdoc**：類別、enum、typedef 與所有參數須撰寫 `///` 文件（含預設值、範圍與範例）。
- **必備測試**：每個特效至少包含「多幀渲染 + 參數/尺寸動態更新」、「`speed: 0.0` 下 `pumpAndSettle()` 立即完成」，以及動態特效的 `autoStart: false` 與 `EcBackdropController` 生命週期測試。
