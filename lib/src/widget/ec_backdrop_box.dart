// ec_backdrop_box.dart

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop_size_behavior.dart';

/// A lightweight single-[RenderBox] host that layers a solid [color], an
/// optional [background], an optional [backdrop], and a padded [child].
///
/// Aside from [sizeBehavior] (and the additional [background] and [backdrop]
/// slots), all sizing and layout behavior matches Flutter's native [SizedBox]:
/// - When [width] or [height] is provided, the corresponding axis is tightly
///   constrained (clamped to incoming parent constraints).
/// - [padding] applies only to [child], never to [background] or [backdrop].
/// - [backdrop] is always sized passively to fill the resulting box size
///   (`BoxConstraints.tight(size)`).
///
/// ### Effect of [sizeBehavior]
/// - [EcBackdropSizeBehavior.fallback] (default): sizes to [child] (plus
///   [padding]) when non-null; falls back to [background] (full-bleed, without
///   [padding]) when [child] is `null`; falls back to native [SizedBox]
///   empty-box sizing (`childConstraints.smallest`) when both are `null`.
/// - [EcBackdropSizeBehavior.child]: strictly uses [child] (plus [padding])
///   for sizing. When [child] is `null`, [background] is ignored for sizing and
///   the box collapses to `childConstraints.smallest`.
/// - [EcBackdropSizeBehavior.background]: strictly uses [background]
///   (full-bleed, without [padding]) for sizing. When [child] is also
///   provided, it is laid out inside the box deflated by [padding]. When
///   [background] is `null`, [child] is ignored for sizing and the box
///   collapses to `childConstraints.smallest`.
///
/// ### Guaranteeing a visible [backdrop] when empty
/// Just like [SizedBox], when neither [child] nor [background] is provided (or
/// when the slot selected by [sizeBehavior] is `null`), this box collapses to
/// `0×0` under loose parent constraints. To guarantee [backdrop] remains
/// visible without collapsing, provide explicit dimensions via [width] /
/// [height], use [EcBackdropBox.expand], [EcBackdropBox.square], or
/// [EcBackdropBox.fromSize], or place the box inside tight parent constraints.
///
/// Painting order from bottom to top: [color] -> [background] -> [backdrop] ->
/// [child]. Hit-testing runs in reverse order: [child] -> [backdrop] ->
/// [background].
///
/// Because [backdrop] occupies its own child slot rather than being painted
/// inside a [CustomPaint], any `RepaintBoundary` owned by an `EcBackdrop`
/// stays intact and high-frequency backdrop animations never force [color],
/// [background], or [child] to repaint.
///
/// ### Basic usage
/// ```dart
/// const EcBackdropBox(
///   height: 160,
///   padding: EdgeInsets.all(24),
///   color: Color(0xFF0B1120),
///   backdrop: EcBackdrop.aurora(),
///   child: Center(child: Text('Hello World')),
/// )
/// ```
///
/// For `decoration`, `foregroundDecoration`, `clipBehavior`, `alignment`,
/// `constraints`, `margin`, or `transform`, see [EcBackdropContainer].
class const EcBackdropBox({
  super.key,

  /// Explicit width of the box. Must be non-negative when provided.
  ///
  /// Behaves identically to [SizedBox.width].
  final double? width,

  /// Explicit height of the box. Must be non-negative when provided.
  ///
  /// Behaves identically to [SizedBox.height].
  final double? height,

  /// Empty space to inscribe around [child].
  ///
  /// Serves **only [child]** — never applied to [background] or [backdrop].
  /// Supports directional padding such as [EdgeInsetsDirectional] using the
  /// ambient [Directionality], and is ignored for sizing when [child] does not
  /// drive the box size.
  final EdgeInsetsGeometry? padding,

  /// Solid background color painted beneath [background] and [backdrop].
  final Color? color,

  /// Controls which slot determines the layout size along axes that are not
  /// tightly constrained.
  ///
  /// Defaults to [EcBackdropSizeBehavior.fallback].
  final EcBackdropSizeBehavior sizeBehavior = .fallback,

  /// Optional widget laid out beneath [backdrop] and [child].
  ///
  /// Fills the entire box passively when [child] drives sizing, or determines
  /// the box size full-bleed (without [padding]) when selected by
  /// [sizeBehavior].
  final Widget? background,

  /// Optional backdrop widget always sized passively to fill the entire box
  /// between [background] and [child].
  final Widget? backdrop,

  /// Optional foreground widget laid out inside [padding] above [backdrop].
  final Widget? child,
}) extends StatelessWidget {
  this
    : assert(width == null || width >= 0.0, 'width must be non-negative.'),
      assert(height == null || height >= 0.0, 'height must be non-negative.');

  /// Creates a box that expands to fill the incoming parent constraints.
  ///
  /// Mirrors [SizedBox.expand].
  const new expand({
    Key? key,
    EdgeInsetsGeometry? padding,
    Color? color,
    EcBackdropSizeBehavior sizeBehavior = .fallback,
    Widget? background,
    Widget? backdrop,
    Widget? child,
  }) : this(
         key: key,
         width: double.infinity,
         height: double.infinity,
         padding: padding,
         color: color,
         sizeBehavior: sizeBehavior,
         background: background,
         backdrop: backdrop,
         child: child,
       );

  /// Creates a box that shrinks to the smallest size allowed by its parent.
  ///
  /// Mirrors [SizedBox.shrink].
  const new shrink({
    Key? key,
    EdgeInsetsGeometry? padding,
    Color? color,
    EcBackdropSizeBehavior sizeBehavior = .fallback,
    Widget? background,
    Widget? backdrop,
    Widget? child,
  }) : this(
         key: key,
         width: 0.0,
         height: 0.0,
         padding: padding,
         color: color,
         sizeBehavior: sizeBehavior,
         background: background,
         backdrop: backdrop,
         child: child,
       );

  /// Creates a box whose [width] and [height] are both equal to [dimension].
  ///
  /// Mirrors [SizedBox.square].
  const new square({
    Key? key,
    double? dimension,
    EdgeInsetsGeometry? padding,
    Color? color,
    EcBackdropSizeBehavior sizeBehavior = .fallback,
    Widget? background,
    Widget? backdrop,
    Widget? child,
  }) : this(
         key: key,
         width: dimension,
         height: dimension,
         padding: padding,
         color: color,
         sizeBehavior: sizeBehavior,
         background: background,
         backdrop: backdrop,
         child: child,
       );

  /// Creates a box with the dimensions given by [size].
  ///
  /// Mirrors [SizedBox.fromSize].
  new fromSize({
    Key? key,
    Size? size,
    EdgeInsetsGeometry? padding,
    Color? color,
    EcBackdropSizeBehavior sizeBehavior = .fallback,
    Widget? background,
    Widget? backdrop,
    Widget? child,
  }) : this(
         key: key,
         width: size?.width,
         height: size?.height,
         padding: padding,
         color: color,
         sizeBehavior: sizeBehavior,
         background: background,
         backdrop: backdrop,
         child: child,
       );

  @override
  Widget build(BuildContext context) {
    assert(
      padding == null || padding!.isNonNegative,
      'padding must be non-negative.',
    );
    final textDirection = padding != null
        ? Directionality.maybeOf(context)
        : null;

    return _EcBackdropBoxRenderWidget(
      width: width,
      height: height,
      padding: padding,
      textDirection: textDirection,
      color: color,
      sizeBehavior: sizeBehavior,
      background: background,
      backdrop: backdrop,
      child: child,
    );
  }
}

enum _EcBackdropBoxSlot { background, backdrop, child }

enum _BoxSizeDriver { child, background, none }

class const _EcBackdropBoxRenderWidget({
  required final double? width,
  required final double? height,
  required final EdgeInsetsGeometry? padding,
  required final TextDirection? textDirection,
  required final Color? color,
  required final EcBackdropSizeBehavior sizeBehavior,
  required final Widget? background,
  required final Widget? backdrop,
  required final Widget? child,
}) extends SlottedMultiChildRenderObjectWidget<_EcBackdropBoxSlot, RenderBox> {
  @override
  Iterable<_EcBackdropBoxSlot> get slots => _EcBackdropBoxSlot.values;

  @override
  Widget? childForSlot(_EcBackdropBoxSlot slot) => switch (slot) {
    .background => background,
    .backdrop => backdrop,
    .child => child,
  };

  @override
  _RenderEcBackdropBox createRenderObject(BuildContext context) =>
      _RenderEcBackdropBox(
        width: width,
        height: height,
        padding: padding,
        textDirection: textDirection,
        color: color,
        sizeBehavior: sizeBehavior,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderEcBackdropBox renderObject,
  ) {
    renderObject
      ..width = width
      ..height = height
      ..padding = padding
      ..textDirection = textDirection
      ..color = color
      ..sizeBehavior = sizeBehavior;
  }
}

class _RenderEcBackdropBox extends RenderBox
    with SlottedContainerRenderObjectMixin<_EcBackdropBoxSlot, RenderBox> {
  _RenderEcBackdropBox({
    required double? width,
    required double? height,
    required this._padding,
    required this._textDirection,
    required this._color,
    required this._sizeBehavior,
  }) : _width = width,
       _height = height,
       _additionalConstraints = BoxConstraints.tightFor(
         width: width,
         height: height,
       );

  double? _width;
  double? _height;
  BoxConstraints _additionalConstraints;
  EdgeInsetsGeometry? _padding;
  TextDirection? _textDirection;
  Color? _color;
  EcBackdropSizeBehavior _sizeBehavior;

  EdgeInsets? _resolvedPaddingCache;
  Paint? _bgPaint;

  set width(double? value) {
    if (_width == value) return;
    _width = value;
    _additionalConstraints = BoxConstraints.tightFor(
      width: _width,
      height: _height,
    );
    markNeedsLayout();
  }

  set height(double? value) {
    if (_height == value) return;
    _height = value;
    _additionalConstraints = BoxConstraints.tightFor(
      width: _width,
      height: _height,
    );
    markNeedsLayout();
  }

  set padding(EdgeInsetsGeometry? value) {
    if (_padding == value) return;
    _padding = value;
    _resolvedPaddingCache = null;
    markNeedsLayout();
  }

  set textDirection(TextDirection? value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _resolvedPaddingCache = null;
    markNeedsLayout();
  }

  set color(Color? value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  set sizeBehavior(EcBackdropSizeBehavior value) {
    if (_sizeBehavior == value) return;
    _sizeBehavior = value;
    markNeedsLayout();
  }

  EdgeInsets get _resolvedPadding {
    final cached = _resolvedPaddingCache;
    if (cached != null) return cached;
    final resolved = _padding?.resolve(_textDirection) ?? EdgeInsets.zero;
    assert(resolved.isNonNegative, 'padding must be non-negative.');
    _resolvedPaddingCache = resolved;
    return resolved;
  }

  RenderBox? get _background => childForSlot(.background);
  RenderBox? get _backdrop => childForSlot(.backdrop);
  RenderBox? get _child => childForSlot(.child);

  _BoxSizeDriver get _effectiveSizeDriver => switch (_sizeBehavior) {
    .fallback =>
      _child != null ? .child : (_background != null ? .background : .none),
    .child => _child != null ? .child : .none,
    .background => _background != null ? .background : .none,
  };

  @override
  Iterable<RenderBox> get children => [?_background, ?_backdrop, ?_child];

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final childConstraints = _additionalConstraints.enforce(constraints);
    return switch (_effectiveSizeDriver) {
      .child => () {
        final padding = _resolvedPadding;
        final childSize = _child!.getDryLayout(
          childConstraints.deflate(padding),
        );
        return childConstraints.constrain(
          Size(
            childSize.width + padding.horizontal,
            childSize.height + padding.vertical,
          ),
        );
      }(),
      .background => childConstraints.constrain(
        _background!.getDryLayout(childConstraints),
      ),
      .none => childConstraints.smallest,
    };
  }

  @override
  void performLayout() {
    final childConstraints = _additionalConstraints.enforce(constraints);
    switch (_effectiveSizeDriver) {
      case .child:
        final padding = _resolvedPadding;
        final child = _child!;
        child.layout(childConstraints.deflate(padding), parentUsesSize: true);
        size = childConstraints.constrain(
          Size(
            child.size.width + padding.horizontal,
            child.size.height + padding.vertical,
          ),
        );
        final tightSize = BoxConstraints.tight(size);
        _background?.layout(tightSize, parentUsesSize: false);
        _backdrop?.layout(tightSize, parentUsesSize: false);

      case .background:
        final background = _background!;
        background.layout(childConstraints, parentUsesSize: true);
        size = childConstraints.constrain(background.size);
        final tightSize = BoxConstraints.tight(size);
        _backdrop?.layout(tightSize, parentUsesSize: false);
        if (_child case final child?) {
          child.layout(
            tightSize.deflate(_resolvedPadding),
            parentUsesSize: false,
          );
        }

      case .none:
        size = childConstraints.smallest;
        final tightSize = BoxConstraints.tight(size);
        _background?.layout(tightSize, parentUsesSize: false);
        _backdrop?.layout(tightSize, parentUsesSize: false);
        if (_child case final child?) {
          child.layout(
            tightSize.deflate(_resolvedPadding),
            parentUsesSize: false,
          );
        }
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    if (_additionalConstraints.hasBoundedWidth &&
        _additionalConstraints.hasTightWidth) {
      return _additionalConstraints.minWidth;
    }
    final width = switch (_effectiveSizeDriver) {
      .child => () {
        final padding = _resolvedPadding;
        final effectiveHeight = _additionalConstraints.constrainHeight(height);
        final childHeight = effectiveHeight.isFinite
            ? math.max(0.0, effectiveHeight - padding.vertical)
            : effectiveHeight;
        return _child!.getMinIntrinsicWidth(childHeight) + padding.horizontal;
      }(),
      .background => _background!.getMinIntrinsicWidth(
        _additionalConstraints.constrainHeight(height),
      ),
      .none => 0.0,
    };
    return _additionalConstraints.constrainWidth(width);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    if (_additionalConstraints.hasBoundedWidth &&
        _additionalConstraints.hasTightWidth) {
      return _additionalConstraints.minWidth;
    }
    final width = switch (_effectiveSizeDriver) {
      .child => () {
        final padding = _resolvedPadding;
        final effectiveHeight = _additionalConstraints.constrainHeight(height);
        final childHeight = effectiveHeight.isFinite
            ? math.max(0.0, effectiveHeight - padding.vertical)
            : effectiveHeight;
        return _child!.getMaxIntrinsicWidth(childHeight) + padding.horizontal;
      }(),
      .background => _background!.getMaxIntrinsicWidth(
        _additionalConstraints.constrainHeight(height),
      ),
      .none => 0.0,
    };
    return _additionalConstraints.constrainWidth(width);
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    if (_additionalConstraints.hasBoundedHeight &&
        _additionalConstraints.hasTightHeight) {
      return _additionalConstraints.minHeight;
    }
    final height = switch (_effectiveSizeDriver) {
      .child => () {
        final padding = _resolvedPadding;
        final effectiveWidth = _additionalConstraints.constrainWidth(width);
        final childWidth = effectiveWidth.isFinite
            ? math.max(0.0, effectiveWidth - padding.horizontal)
            : effectiveWidth;
        return _child!.getMinIntrinsicHeight(childWidth) + padding.vertical;
      }(),
      .background => _background!.getMinIntrinsicHeight(
        _additionalConstraints.constrainWidth(width),
      ),
      .none => 0.0,
    };
    return _additionalConstraints.constrainHeight(height);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    if (_additionalConstraints.hasBoundedHeight &&
        _additionalConstraints.hasTightHeight) {
      return _additionalConstraints.minHeight;
    }
    final height = switch (_effectiveSizeDriver) {
      .child => () {
        final padding = _resolvedPadding;
        final effectiveWidth = _additionalConstraints.constrainWidth(width);
        final childWidth = effectiveWidth.isFinite
            ? math.max(0.0, effectiveWidth - padding.horizontal)
            : effectiveWidth;
        return _child!.getMaxIntrinsicHeight(childWidth) + padding.vertical;
      }(),
      .background => _background!.getMaxIntrinsicHeight(
        _additionalConstraints.constrainWidth(width),
      ),
      .none => 0.0,
    };
    return _additionalConstraints.constrainHeight(height);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    if (_child case final child?) {
      final result = child.getDistanceToActualBaseline(baseline);
      return result == null ? null : result + _resolvedPadding.top;
    }
    if (_background case final background?) {
      return background.getDistanceToActualBaseline(baseline);
    }
    return null;
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final driver = _effectiveSizeDriver;
    if (_child case final child?) {
      final padding = _resolvedPadding;
      final childConstraints = driver == .child
          ? _additionalConstraints.enforce(constraints).deflate(padding)
          : BoxConstraints.tight(computeDryLayout(constraints))
                .deflate(padding);
      final result = child.getDryBaseline(childConstraints, baseline);
      return result == null ? null : result + padding.top;
    }
    if (_background case final background?) {
      final backConstraints = driver == .background
          ? _additionalConstraints.enforce(constraints)
          : BoxConstraints.tight(computeDryLayout(constraints));
      return background.getDryBaseline(backConstraints, baseline);
    }
    return null;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_color case final color?) {
      final paint = (_bgPaint ??= Paint())..color = color;
      context.canvas.drawRect(offset & size, paint);
    }
    if (_background case final background?) {
      context.paintChild(background, offset);
    }
    if (_backdrop case final backdrop?) {
      context.paintChild(backdrop, offset);
    }
    if (_child case final child?) {
      context.paintChild(child, offset + _resolvedPadding.topLeft);
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (identical(child, _child)) {
      final offset = _resolvedPadding.topLeft;
      transform.translateByDouble(offset.dx, offset.dy, 0.0, 1.0);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_child case final child?) {
      final isHit = result.addWithPaintOffset(
        offset: _resolvedPadding.topLeft,
        position: position,
        hitTest: (BoxHitTestResult result, Offset transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (isHit) return true;
    }

    if (_backdrop case final backdrop?) {
      if (backdrop.hitTest(result, position: position)) return true;
    }

    if (_background case final background?) {
      if (background.hitTest(result, position: position)) return true;
    }

    return false;
  }
}
