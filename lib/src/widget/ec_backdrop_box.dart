// ec_backdrop_box.dart

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A lightweight single-[RenderBox] host that layers a solid [color], an
/// optional [background], an optional [backdrop], and a padded [child].
///
/// Sizing strictly follows [SizedBox]:
/// - When [width] or [height] is provided, the corresponding axis is tightly
///   constrained (clamped to incoming parent constraints).
/// - When [child] is `null`, the box collapses to the smallest size permitted
///   by those constraints without being inflated by [padding], while still
///   laying out [background] and [backdrop] tightly to that size.
/// - When [child] is non-null, it is laid out inside the constraints deflated
///   by [padding], and the box sizes itself to wrap the padded child.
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
  /// Supports directional padding such as [EdgeInsetsDirectional] using the
  /// ambient [Directionality]. Ignored for sizing when [child] is `null`.
  final EdgeInsetsGeometry? padding,

  /// Solid background color painted beneath [background] and [backdrop].
  final Color? color,

  /// Optional widget laid out to fill the entire box beneath [backdrop] and
  /// [child].
  final Widget? background,

  /// Optional backdrop widget laid out to fill the entire box between
  /// [background] and [child].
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
    Widget? background,
    Widget? backdrop,
    Widget? child,
  }) : this(
         key: key,
         width: double.infinity,
         height: double.infinity,
         padding: padding,
         color: color,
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
    Widget? background,
    Widget? backdrop,
    Widget? child,
  }) : this(
         key: key,
         width: 0.0,
         height: 0.0,
         padding: padding,
         color: color,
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
    Widget? background,
    Widget? backdrop,
    Widget? child,
  }) : this(
         key: key,
         width: dimension,
         height: dimension,
         padding: padding,
         color: color,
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
    Widget? background,
    Widget? backdrop,
    Widget? child,
  }) : this(
         key: key,
         width: size?.width,
         height: size?.height,
         padding: padding,
         color: color,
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
      background: background,
      backdrop: backdrop,
      child: child,
    );
  }
}

enum _EcBackdropBoxSlot { background, backdrop, child }

class const _EcBackdropBoxRenderWidget({
  required final double? width,
  required final double? height,
  required final EdgeInsetsGeometry? padding,
  required final TextDirection? textDirection,
  required final Color? color,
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
      ..color = color;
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

  @override
  Iterable<RenderBox> get children => [?_background, ?_backdrop, ?_child];

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final childConstraints = _additionalConstraints.enforce(constraints);
    final child = _child;
    if (child == null) {
      return childConstraints.smallest;
    }
    final padding = _resolvedPadding;
    final childSize = child.getDryLayout(childConstraints.deflate(padding));
    return childConstraints.constrain(
      Size(
        childSize.width + padding.horizontal,
        childSize.height + padding.vertical,
      ),
    );
  }

  @override
  void performLayout() {
    final childConstraints = _additionalConstraints.enforce(constraints);
    final child = _child;
    if (child == null) {
      size = childConstraints.smallest;
    } else {
      final padding = _resolvedPadding;
      child.layout(childConstraints.deflate(padding), parentUsesSize: true);
      size = childConstraints.constrain(
        Size(
          child.size.width + padding.horizontal,
          child.size.height + padding.vertical,
        ),
      );
    }

    final tightSize = BoxConstraints.tight(size);
    _background?.layout(tightSize, parentUsesSize: false);
    _backdrop?.layout(tightSize, parentUsesSize: false);
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    if (_additionalConstraints.hasBoundedWidth &&
        _additionalConstraints.hasTightWidth) {
      return _additionalConstraints.minWidth;
    }
    final child = _child;
    final double width;
    if (child == null) {
      width = 0.0;
    } else {
      final padding = _resolvedPadding;
      final effectiveHeight = _additionalConstraints.constrainHeight(height);
      final childHeight = effectiveHeight.isFinite
          ? math.max(0.0, effectiveHeight - padding.vertical)
          : effectiveHeight;
      width = child.getMinIntrinsicWidth(childHeight) + padding.horizontal;
    }
    return _additionalConstraints.constrainWidth(width);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    if (_additionalConstraints.hasBoundedWidth &&
        _additionalConstraints.hasTightWidth) {
      return _additionalConstraints.minWidth;
    }
    final child = _child;
    final double width;
    if (child == null) {
      width = 0.0;
    } else {
      final padding = _resolvedPadding;
      final effectiveHeight = _additionalConstraints.constrainHeight(height);
      final childHeight = effectiveHeight.isFinite
          ? math.max(0.0, effectiveHeight - padding.vertical)
          : effectiveHeight;
      width = child.getMaxIntrinsicWidth(childHeight) + padding.horizontal;
    }
    return _additionalConstraints.constrainWidth(width);
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    if (_additionalConstraints.hasBoundedHeight &&
        _additionalConstraints.hasTightHeight) {
      return _additionalConstraints.minHeight;
    }
    final child = _child;
    final double height;
    if (child == null) {
      height = 0.0;
    } else {
      final padding = _resolvedPadding;
      final effectiveWidth = _additionalConstraints.constrainWidth(width);
      final childWidth = effectiveWidth.isFinite
          ? math.max(0.0, effectiveWidth - padding.horizontal)
          : effectiveWidth;
      height = child.getMinIntrinsicHeight(childWidth) + padding.vertical;
    }
    return _additionalConstraints.constrainHeight(height);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    if (_additionalConstraints.hasBoundedHeight &&
        _additionalConstraints.hasTightHeight) {
      return _additionalConstraints.minHeight;
    }
    final child = _child;
    final double height;
    if (child == null) {
      height = 0.0;
    } else {
      final padding = _resolvedPadding;
      final effectiveWidth = _additionalConstraints.constrainWidth(width);
      final childWidth = effectiveWidth.isFinite
          ? math.max(0.0, effectiveWidth - padding.horizontal)
          : effectiveWidth;
      height = child.getMaxIntrinsicHeight(childWidth) + padding.vertical;
    }
    return _additionalConstraints.constrainHeight(height);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final child = _child;
    if (child == null) return null;
    final result = child.getDistanceToActualBaseline(baseline);
    return result == null ? null : result + _resolvedPadding.top;
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = _child;
    if (child == null) return null;
    final padding = _resolvedPadding;
    final childConstraints = _additionalConstraints
        .enforce(constraints)
        .deflate(padding);
    final result = child.getDryBaseline(childConstraints, baseline);
    return result == null ? null : result + padding.top;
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
