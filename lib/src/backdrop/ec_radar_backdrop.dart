// ec_radar_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Rotating radar sweep backdrop with concentric range rings and phosphor
/// persistence target blips.
///
/// Sweeps a rotating cached sweep-gradient wedge across batched concentric
/// rings; targets brighten when illuminated by the beam and decay smoothly like
/// a real CRT phosphor display.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.radar()
/// ```
///
/// ### Cyan telemetry radar preset
/// ```dart
/// const EcBackdrop.radar(
///   color: Color(0xFF38BDF8),
///   ringCount: 5,
///   blipCount: 16,
///   speed: 0.9,
/// )
/// ```
///
/// Set [speed] to `0.0` for a frozen radar sweep with no active [Ticker].
class const EcRadarBackdrop({
  super.key,

  /// Primary radar phosphor tint color. Defaults to emerald green.
  final Color color = const Color(0xFF34D399),

  /// Number of concentric range rings. Must be positive. Defaults to `4`.
  final int ringCount = 4,

  /// Number of radar target blips inside the sweep radius. Must be `>= 0`.
  /// Defaults to `12`.
  final int blipCount = 12,

  /// Angular width of the trailing sweep wedge in radians. Must be in
  /// `(0.0, 2 * pi)`. Defaults to `0.85`.
  final double sweepAngle = 0.85,

  /// Sweep rotation speed in radians per second. Set to `0.0` for a static
  /// radar with no active [Ticker]. Defaults to `1.1`.
  final double speed = 1.1,

  /// Whether to draw subtle horizontal and vertical reticle crosshairs.
  /// Defaults to `true`.
  final bool showCrosshair = true,

  /// Deterministic random seed for blip placement. Defaults to `127`.
  final int seed = 127,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = 1.0,

  /// Optional playback controller for imperative [EcBackdropController.start],
  /// [EcBackdropController.pause], [EcBackdropController.stop], and
  /// [EcBackdropController.restart] control. Defaults to `null`.
  @override final EcBackdropController? controller,

  /// Whether animation starts automatically when mounted. Ignored if
  /// [controller] already has an explicit playback status. Defaults to `true`.
  @override final bool autoStart = true,

  /// Duration of the opacity fade-in when transitioning from stopped to
  /// visible. Non-positive values (including [Duration.zero]) disable fade-in.
  /// Defaults to `Duration(milliseconds: 300)`.
  @override final Duration fadeInDuration = const Duration(milliseconds: 300),

  /// Duration of the opacity fade-out when transitioning from visible to
  /// stopped. Non-positive values (including [Duration.zero]) disable fade-out.
  /// Defaults to `Duration(milliseconds: 300)`.
  @override final Duration fadeOutDuration = const Duration(milliseconds: 300),
}) extends StatefulWidget implements EcAnimatedBackdrop {
  this
    : assert(ringCount > 0, 'ringCount must be positive.'),
      assert(blipCount >= 0, 'blipCount must be non-negative.'),
      assert(
        sweepAngle > 0.0 && sweepAngle < math.pi * 2.0,
        'sweepAngle must be between 0 and 2*pi.',
      ),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcRadarBackdrop> createState() => _EcRadarBackdropState();
}

class _EcRadarBackdropState extends State<EcRadarBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final ValueNotifier<double> _angle = ValueNotifier<double>(0.0);
  late Float64List _blipUnitX;
  late Float64List _blipUnitY;
  late Float64List _blipAngle;

  void _generateBlips() {
    final n = widget.blipCount;
    _blipUnitX = Float64List(n);
    _blipUnitY = Float64List(n);
    _blipAngle = Float64List(n);
    final rng = math.Random(widget.seed);
    for (var i = 0; i < n; i++) {
      final r = 0.16 + math.sqrt(rng.nextDouble()) * 0.78;
      final a = rng.nextDouble() * math.pi * 2.0;
      _blipAngle[i] = a;
      _blipUnitX[i] = r * math.cos(a);
      _blipUnitY[i] = r * math.sin(a);
    }
  }

  @override
  EcBackdropController? get backdropController => widget.controller;

  @override
  bool get backdropAutoStart => widget.autoStart;

  @override
  bool get backdropHasActiveRate => widget.speed > 0.0;

  @override
  double get backdropOpacity => widget.opacity;

  @override
  Duration get backdropFadeInDuration => widget.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => widget.fadeOutDuration;

  @override
  void onBackdropTick(double dt) {
    _angle.value = (_angle.value + dt * widget.speed) % (math.pi * 2.0);
  }

  @override
  void onBackdropReset() {
    _angle.value = 0.0;
  }

  @override
  void initState() {
    super.initState();
    _generateBlips();
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcRadarBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.blipCount != widget.blipCount ||
        oldWidget.seed != widget.seed) {
      _generateBlips();
    }
    updateBackdropPlayback(
      oldController: oldWidget.controller,
      oldAutoStart: oldWidget.autoStart,
      rateChanged:
          oldWidget.speed != widget.speed ||
          (oldWidget.opacity > 0.0) != (widget.opacity > 0.0),
    );
  }

  @override
  void dispose() {
    disposeBackdropPlayback();
    _angle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcRadarPainter(
            angle: _angle,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            ringCount: widget.ringCount,
            blipUnitX: _blipUnitX,
            blipUnitY: _blipUnitY,
            blipAngle: _blipAngle,
            sweepAngle: widget.sweepAngle,
            showCrosshair: widget.showCrosshair,
          ),
        ),
      ),
    ),
  );
}

class _EcRadarPainter extends CustomPainter {
  _EcRadarPainter({
    required this.angle,
    required this.color,
    required this.ringCount,
    required this.blipUnitX,
    required this.blipUnitY,
    required this.blipAngle,
    required this.sweepAngle,
    required this.showCrosshair,
  }) : super(repaint: angle) {
    final baseAlpha = color.a;
    _ringColor = color.withValues(alpha: (baseAlpha * 0.24).clamp(0.0, 1.0));
    _crosshairColor = color.withValues(
      alpha: (baseAlpha * 0.16).clamp(0.0, 1.0),
    );
    _beamColor = color.withValues(alpha: (baseAlpha * 0.85).clamp(0.0, 1.0));
    _sweepPaint.shader = ui.Gradient.sweep(
      Offset.zero,
      [
        color.withValues(alpha: 0.0),
        color.withValues(alpha: (baseAlpha * 0.36).clamp(0.0, 1.0)),
      ],
      null,
      ui.TileMode.clamp,
      0.0,
      sweepAngle,
    );
  }

  final ValueNotifier<double> angle;
  final Color color;
  final int ringCount;
  final Float64List blipUnitX;
  final Float64List blipUnitY;
  final Float64List blipAngle;
  final double sweepAngle;
  final bool showCrosshair;

  late final Color _ringColor;
  late final Color _crosshairColor;
  late final Color _beamColor;

  final Paint _linePaint = Paint()
    ..style = .stroke
    ..strokeWidth = 1.0
    ..isAntiAlias = true;
  final Paint _fillPaint = Paint()
    ..style = .fill
    ..isAntiAlias = true;
  final Paint _sweepPaint = Paint()
    ..style = .fill
    ..isAntiAlias = true;

  Size _cachedSize = Size.zero;
  final Path _ringsPath = Path();
  final Path _crosshairPath = Path();
  Rect _localArcRect = Rect.zero;
  double _cachedMaxR = 0.0;

  void _ensureGeometry(Size size) {
    if (_cachedSize == size) return;
    _cachedSize = size;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final center = Offset(cx, cy);
    final maxR = math.min(size.width, size.height) * 0.46;
    _cachedMaxR = maxR;
    _localArcRect = Rect.fromCircle(center: Offset.zero, radius: maxR);

    _ringsPath.reset();
    for (var i = 1; i <= ringCount; i++) {
      _ringsPath.addOval(
        Rect.fromCircle(center: center, radius: maxR * (i / ringCount)),
      );
    }

    _crosshairPath.reset();
    if (showCrosshair) {
      _crosshairPath
        ..moveTo(cx - maxR, cy)
        ..lineTo(cx + maxR, cy)
        ..moveTo(cx, cy - maxR)
        ..lineTo(cx, cy + maxR);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _ensureGeometry(size);

    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final maxR = _cachedMaxR;
    final beam = angle.value;
    final baseAlpha = color.a;

    // Concentric range rings (batched single draw call).
    _linePaint
      ..color = _ringColor
      ..strokeWidth = 1.0;
    canvas.drawPath(_ringsPath, _linePaint);

    // Optional reticle crosshairs (batched single draw call).
    if (showCrosshair) {
      _linePaint.color = _crosshairColor;
      canvas.drawPath(_crosshairPath, _linePaint);
    }

    // Trailing phosphor sweep wedge reusing cached origin-centered shader.
    final startAngle = beam - sweepAngle;
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(startAngle);
    canvas.drawArc(_localArcRect, 0.0, sweepAngle, true, _sweepPaint);
    canvas.restore();

    // Leading beam hairline.
    _linePaint
      ..color = _beamColor
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + math.cos(beam) * maxR, cy + math.sin(beam) * maxR),
      _linePaint,
    );

    // Phosphor blips: bright immediately after beam passes, then fade smoothly.
    const twoPi = math.pi * 2.0;
    for (var i = 0; i < blipUnitX.length; i++) {
      var delta = (beam - blipAngle[i]) % twoPi;
      if (delta < 0.0) delta += twoPi;
      final persistence = (1.0 - delta / (twoPi * 0.72)).clamp(0.0, 1.0);
      if (persistence <= 0.02) continue;

      final glow = persistence * persistence;
      final pos = Offset(cx + blipUnitX[i] * maxR, cy + blipUnitY[i] * maxR);

      _fillPaint.color = color.withValues(
        alpha: (baseAlpha * glow * 0.28).clamp(0.0, 1.0),
      );
      canvas.drawCircle(pos, 7.5 * (0.6 + 0.4 * glow), _fillPaint);

      _fillPaint.color = color.withValues(
        alpha: (baseAlpha * glow).clamp(0.0, 1.0),
      );
      canvas.drawCircle(pos, 2.6, _fillPaint);
    }
  }

  @override
  bool shouldRepaint(_EcRadarPainter oldDelegate) =>
      oldDelegate.angle != angle ||
      oldDelegate.color != color ||
      oldDelegate.ringCount != ringCount ||
      oldDelegate.blipUnitX != blipUnitX ||
      oldDelegate.blipUnitY != blipUnitY ||
      oldDelegate.blipAngle != blipAngle ||
      oldDelegate.sweepAngle != sweepAngle ||
      oldDelegate.showCrosshair != showCrosshair;
}
