// ec_backdrop_container.dart

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop_size_behavior.dart';

/// A single-[RenderBox] container mirroring Flutter's [Container] with
/// dedicated [background] and [backdrop] slots.
///
/// Aside from [sizeBehavior] (and the additional [background] and [backdrop]
/// slots), all sizing and layout behavior matches Flutter's native [Container].
/// It supports all [Container] properties — [alignment], [padding], [color],
/// [decoration], [foregroundDecoration], [width], [height], [constraints],
/// [margin], [transform], [transformAlignment], and [clipBehavior] — while
/// collapsing the core decoration, clipping, [background], [backdrop], padding,
/// alignment, and child layers into a single [RenderBox]. [margin] and
/// [transform] only wrap the core box when explicitly provided.
///
/// - [padding] (including [Decoration.padding]) and [alignment] apply only to
///   [child], never to [background] or [backdrop].
/// - [backdrop] is always sized passively to fill the resulting container size
///   (`BoxConstraints.tight(size)`).
///
/// ### Effect of [sizeBehavior]
/// - [EcBackdropSizeBehavior.fallback] (default): uses [child] (including
///   [padding] and [alignment] expansion on bounded axes) when non-null; falls
///   back to [background] (full-bleed, without [padding]) when [child] is
///   `null`; falls back to native [Container] empty-box sizing (expands on
///   bounded axes, collapses unbounded axes safely) when both are `null`.
/// - [EcBackdropSizeBehavior.child]: strictly uses [child] for sizing. When
///   [child] is `null`, [background] is ignored for sizing and native empty
///   [Container] sizing is used.
/// - [EcBackdropSizeBehavior.background]: strictly uses [background] (full-bleed,
///   without [padding]) for sizing. When [child] is also provided, it is laid
///   out inside the resulting box (deflated by [padding] and positioned with
///   [alignment] if set). When [background] is `null`, [child] is ignored for
///   sizing and native empty [Container] sizing is used.
///
/// ### Guaranteeing a visible [backdrop] when empty
/// Just like [Container], when neither [child] nor [background] is provided (or
/// when the slot selected by [sizeBehavior] is `null`), unbounded axes (such as
/// height inside a `Column` or `ListView`) collapse to `0` so layout never
/// throws. To guarantee [backdrop] remains visible without collapsing, provide
/// explicit dimensions via [width], [height], or [constraints], or place the
/// container inside bounded/tight parent constraints.
///
/// Painting order from bottom to top: [color] or [decoration] -> (optional clip
/// using [clipBehavior] and [Decoration.getClipPath]) -> [background] ->
/// [backdrop] -> [child] -> [foregroundDecoration].
///
/// Because [backdrop] occupies its own child slot rather than being painted
/// inside a [CustomPaint], any `RepaintBoundary` owned by an `EcBackdrop`
/// stays intact and high-frequency backdrop animations never force the
/// decoration, [background], or [child] to repaint.
///
/// ### Rounded card usage
/// ```dart
/// EcBackdropContainer(
///   decoration: BoxDecoration(
///     color: const Color(0xFF0B1120),
///     borderRadius: BorderRadius.circular(16),
///   ),
///   foregroundDecoration: BoxDecoration(
///     borderRadius: BorderRadius.circular(16),
///     border: Border.all(color: const Color(0x33FFFFFF)),
///   ),
///   clipBehavior: Clip.antiAlias,
///   padding: const EdgeInsets.all(20),
///   backdrop: const EcBackdrop.aurora(),
///   child: const Text('Card Content'),
/// )
/// ```
///
/// Note: For Material ripple effects (`InkWell`) inside a card, wrap the
/// interactive [child] in `Material(type: MaterialType.transparency)` so the
/// ink splash paints above [backdrop].
///
/// For a minimal host strictly aligned with [SizedBox], see [EcBackdropBox].
class const EcBackdropContainer({
  super.key,

  /// Aligns [child] within the padded interior of the container.
  ///
  /// Serves **only [child]** — never applied to [background] or [backdrop].
  /// When [child] drives sizing ([EcBackdropSizeBehavior.child], or
  /// [EcBackdropSizeBehavior.fallback] with non-null [child]), a non-null
  /// [alignment] expands bounded axes to fill available space, matching
  /// [Container.alignment]. Under [EcBackdropSizeBehavior.background], the
  /// container sizes to [background] and aligns [child] within the padded
  /// interior.
  final AlignmentGeometry? alignment,

  /// Empty space to inscribe inside [decoration] around [child].
  ///
  /// Serves **only [child]** — never applied to [background] or [backdrop].
  /// Combined with [Decoration.padding] when [decoration] is non-null.
  final EdgeInsetsGeometry? padding,

  /// Solid color painted behind [background] and [backdrop].
  ///
  /// Cannot be provided alongside [decoration].
  final Color? color,

  /// Decoration painted behind [background], [backdrop], and [child].
  ///
  /// Cannot be provided alongside [color]. Note that [Decoration.padding]
  /// (such as border dimensions) insets **only [child]**, never [background]
  /// or [backdrop]. If a border must remain visible above an opaque
  /// [background] or [backdrop], use [foregroundDecoration] instead.
  final Decoration? decoration,

  /// Decoration painted in front of [background], [backdrop], and [child].
  ///
  /// Painted outside [clipBehavior] so borders are not clipped away.
  final Decoration? foregroundDecoration,

  /// Explicit width constraint applied to the container.
  ///
  /// Must be non-negative when provided. Tightens [constraints] on the width
  /// axis, matching [Container.width].
  final double? width,

  /// Explicit height constraint applied to the container.
  ///
  /// Must be non-negative when provided. Tightens [constraints] on the height
  /// axis, matching [Container.height].
  final double? height,

  /// Additional constraints to apply to the container.
  ///
  /// Combined with [width] and [height] just like [Container.constraints].
  final BoxConstraints? constraints,

  /// Empty space surrounding the container and its decorations.
  ///
  /// Wraps the core render box in a [Padding] only when non-null.
  final EdgeInsetsGeometry? margin,

  /// Transformation matrix applied before painting the container.
  ///
  /// Wraps the core render box in a [Transform] only when non-null.
  final Matrix4? transform,

  /// Alignment of the origin relative to the container size when applying
  /// [transform].
  final AlignmentGeometry? transformAlignment,

  /// Clip behavior applied to [background], [backdrop], and [child] (both
  /// painting and hit-testing) using [Decoration.getClipPath] when [decoration]
  /// is non-null.
  ///
  /// Leaves [decoration] (for example, drop shadows) and
  /// [foregroundDecoration] unclipped. Defaults to [Clip.none]. Must be
  /// [Clip.none] when [decoration] is `null`.
  final Clip clipBehavior = .none,

  /// Controls which slot determines the layout size along axes that are not
  /// tightly constrained.
  ///
  /// Defaults to [EcBackdropSizeBehavior.fallback].
  final EcBackdropSizeBehavior sizeBehavior = .fallback,

  /// Optional widget laid out beneath [backdrop] and [child].
  ///
  /// Fills the entire container passively when [child] drives sizing, or
  /// determines the container size full-bleed (without [padding]) when
  /// selected by [sizeBehavior].
  final Widget? background,

  /// Optional backdrop widget always sized passively to fill the entire
  /// container between [background] and [child].
  final Widget? backdrop,

  /// Optional foreground widget laid out inside [padding] (and any
  /// [Decoration.padding]) above [backdrop].
  final Widget? child,
}) extends StatelessWidget {
  this
    : assert(
        color == null || decoration == null,
        'Cannot provide both a color and a decoration.\n'
        'To provide both, use "decoration: BoxDecoration(color: color)".',
      ),
      assert(
        decoration != null || clipBehavior == .none,
        'clipBehavior can only be set when decoration is non-null.',
      ),
      assert(width == null || width >= 0.0, 'width must be non-negative.'),
      assert(height == null || height >= 0.0, 'height must be non-negative.');

  EdgeInsetsGeometry? get _paddingIncludingDecoration {
    final decorationPadding = decoration?.padding;
    return switch ((padding, decorationPadding)) {
      (final p?, final d?) when d != EdgeInsets.zero => p.add(d),
      (final p?, _) => p,
      (null, final d?) when d != EdgeInsets.zero => d,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    assert(
      margin == null || margin!.isNonNegative,
      'margin must be non-negative.',
    );
    assert(
      padding == null || padding!.isNonNegative,
      'padding must be non-negative.',
    );
    assert(
      decoration == null || decoration!.debugAssertIsValid(),
      'decoration must be valid.',
    );
    assert(
      foregroundDecoration == null ||
          foregroundDecoration!.debugAssertIsValid(),
      'foregroundDecoration must be valid.',
    );
    assert(
      constraints == null || constraints!.debugAssertIsValid(),
      'constraints must be valid.',
    );

    final effectiveConstraints = (width != null || height != null)
        ? constraints?.tighten(width: width, height: height) ??
              BoxConstraints.tightFor(width: width, height: height)
        : constraints;

    final effectivePadding = _paddingIncludingDecoration;
    final needsTextDirection =
        effectivePadding != null ||
        alignment != null ||
        decoration != null ||
        foregroundDecoration != null;
    final textDirection = needsTextDirection
        ? Directionality.maybeOf(context)
        : null;
    final configuration = (decoration != null || foregroundDecoration != null)
        ? createLocalImageConfiguration(context)
        : ImageConfiguration.empty;

    Widget current = _EcBackdropContainerRenderWidget(
      alignment: alignment,
      padding: effectivePadding,
      textDirection: textDirection,
      color: color,
      decoration: decoration,
      foregroundDecoration: foregroundDecoration,
      configuration: configuration,
      additionalConstraints: effectiveConstraints,
      clipBehavior: clipBehavior,
      sizeBehavior: sizeBehavior,
      background: background,
      backdrop: backdrop,
      child: child,
    );

    if (margin != null) {
      current = Padding(padding: margin!, child: current);
    }

    if (transform != null) {
      current = Transform(
        transform: transform!,
        alignment: transformAlignment,
        child: current,
      );
    }

    return current;
  }
}

enum _EcBackdropContainerSlot { background, backdrop, child }

enum _ContainerSizeDriver { child, background, none }

class const _EcBackdropContainerRenderWidget({
  required final AlignmentGeometry? alignment,
  required final EdgeInsetsGeometry? padding,
  required final TextDirection? textDirection,
  required final Color? color,
  required final Decoration? decoration,
  required final Decoration? foregroundDecoration,
  required final ImageConfiguration configuration,
  required final BoxConstraints? additionalConstraints,
  required final Clip clipBehavior,
  required final EcBackdropSizeBehavior sizeBehavior,
  required final Widget? background,
  required final Widget? backdrop,
  required final Widget? child,
}) extends
    SlottedMultiChildRenderObjectWidget<_EcBackdropContainerSlot, RenderBox> {
  @override
  Iterable<_EcBackdropContainerSlot> get slots =>
      _EcBackdropContainerSlot.values;

  @override
  Widget? childForSlot(_EcBackdropContainerSlot slot) => switch (slot) {
    .background => background,
    .backdrop => backdrop,
    .child => child,
  };

  @override
  _RenderEcBackdropContainer createRenderObject(BuildContext context) =>
      _RenderEcBackdropContainer(
        alignment: alignment,
        padding: padding,
        textDirection: textDirection,
        color: color,
        decoration: decoration,
        foregroundDecoration: foregroundDecoration,
        configuration: configuration,
        additionalConstraints: additionalConstraints,
        clipBehavior: clipBehavior,
        sizeBehavior: sizeBehavior,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderEcBackdropContainer renderObject,
  ) {
    renderObject
      ..alignment = alignment
      ..padding = padding
      ..textDirection = textDirection
      ..color = color
      ..decoration = decoration
      ..foregroundDecoration = foregroundDecoration
      ..configuration = configuration
      ..additionalConstraints = additionalConstraints
      ..clipBehavior = clipBehavior
      ..sizeBehavior = sizeBehavior;
  }
}

class _RenderEcBackdropContainer extends RenderBox
    with
        SlottedContainerRenderObjectMixin<_EcBackdropContainerSlot, RenderBox> {
  _RenderEcBackdropContainer({
    required this._alignment,
    required this._padding,
    required this._textDirection,
    required this._color,
    required this._decoration,
    required this._foregroundDecoration,
    required this._configuration,
    required this._additionalConstraints,
    required this._clipBehavior,
    required this._sizeBehavior,
  });

  AlignmentGeometry? _alignment;
  EdgeInsetsGeometry? _padding;
  TextDirection? _textDirection;
  Color? _color;
  Decoration? _decoration;
  Decoration? _foregroundDecoration;
  ImageConfiguration _configuration;
  BoxConstraints? _additionalConstraints;
  Clip _clipBehavior;
  EcBackdropSizeBehavior _sizeBehavior;

  Paint? _bgPaint;
  BoxPainter? _backgroundPainter;
  BoxPainter? _foregroundPainter;
  final LayerHandle<ClipPathLayer> _clipPathLayer =
      LayerHandle<ClipPathLayer>();
  EdgeInsets? _resolvedPaddingCache;
  Alignment? _resolvedAlignmentCache;
  Offset _childOffset = Offset.zero;

  set alignment(AlignmentGeometry? value) {
    if (_alignment == value) return;
    _alignment = value;
    _resolvedAlignmentCache = null;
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
    _resolvedAlignmentCache = null;
    markNeedsLayout();
  }

  set color(Color? value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  set decoration(Decoration? value) {
    if (_decoration == value) return;
    _backgroundPainter?.dispose();
    _backgroundPainter = null;
    _decoration = value;
    if (_decoration == null) {
      _clipPathLayer.layer = null;
    }
    markNeedsPaint();
  }

  set foregroundDecoration(Decoration? value) {
    if (_foregroundDecoration == value) return;
    _foregroundPainter?.dispose();
    _foregroundPainter = null;
    _foregroundDecoration = value;
    markNeedsPaint();
  }

  set configuration(ImageConfiguration value) {
    if (_configuration == value) return;
    _configuration = value;
    markNeedsPaint();
  }

  set additionalConstraints(BoxConstraints? value) {
    if (_additionalConstraints == value) return;
    _additionalConstraints = value;
    markNeedsLayout();
  }

  set clipBehavior(Clip value) {
    if (_clipBehavior == value) return;
    _clipBehavior = value;
    if (_clipBehavior == .none) {
      _clipPathLayer.layer = null;
    }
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

  Alignment? get _resolvedAlignment {
    final alignment = _alignment;
    if (alignment == null) return null;
    final cached = _resolvedAlignmentCache;
    if (cached != null) return cached;
    final resolved = alignment.resolve(_textDirection);
    _resolvedAlignmentCache = resolved;
    return resolved;
  }

  RenderBox? get _background => childForSlot(.background);
  RenderBox? get _backdrop => childForSlot(.backdrop);
  RenderBox? get _child => childForSlot(.child);

  _ContainerSizeDriver get _effectiveSizeDriver => switch (_sizeBehavior) {
    .fallback =>
      _child != null ? .child : (_background != null ? .background : .none),
    .child => _child != null ? .child : .none,
    .background => _background != null ? .background : .none,
  };

  @override
  Iterable<RenderBox> get children => [?_background, ?_backdrop, ?_child];

  @override
  void dispose() {
    _backgroundPainter?.dispose();
    _backgroundPainter = null;
    _foregroundPainter?.dispose();
    _foregroundPainter = null;
    _clipPathLayer.layer = null;
    super.dispose();
  }

  Size _computeEmptySize(BoxConstraints boxConstraints) {
    if (boxConstraints.isTight) {
      return boxConstraints.smallest;
    }
    final width = boxConstraints.hasBoundedWidth
        ? boxConstraints.maxWidth
        : boxConstraints.constrainWidth(0.0);
    final height = boxConstraints.hasBoundedHeight
        ? boxConstraints.maxHeight
        : boxConstraints.constrainHeight(0.0);
    return boxConstraints.constrain(Size(width, height));
  }

  void _layoutOverlayChild(RenderBox child, BoxConstraints tightSize) {
    final padding = _resolvedPadding;
    final alignment = _resolvedAlignment;
    if (alignment == null) {
      child.layout(tightSize.deflate(padding), parentUsesSize: false);
      _childOffset = padding.topLeft;
      return;
    }
    child.layout(tightSize.deflate(padding).loosen(), parentUsesSize: true);
    final innerRect = Rect.fromLTWH(
      padding.left,
      padding.top,
      math.max(0.0, size.width - padding.horizontal),
      math.max(0.0, size.height - padding.vertical),
    );
    _childOffset = alignment.inscribe(child.size, innerRect).topLeft;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final boxConstraints =
        _additionalConstraints?.enforce(constraints) ?? constraints;
    return switch (_effectiveSizeDriver) {
      .child => () {
        final padding = _resolvedPadding;
        final alignment = _resolvedAlignment;
        final child = _child!;
        if (alignment == null) {
          final childSize = child.getDryLayout(boxConstraints.deflate(padding));
          return boxConstraints.constrain(
            Size(
              childSize.width + padding.horizontal,
              childSize.height + padding.vertical,
            ),
          );
        }
        final childSize = child.getDryLayout(
          boxConstraints.deflate(padding).loosen(),
        );
        final targetWidth = boxConstraints.hasBoundedWidth
            ? boxConstraints.maxWidth
            : childSize.width + padding.horizontal;
        final targetHeight = boxConstraints.hasBoundedHeight
            ? boxConstraints.maxHeight
            : childSize.height + padding.vertical;
        return boxConstraints.constrain(Size(targetWidth, targetHeight));
      }(),
      .background => boxConstraints.constrain(
        _background!.getDryLayout(boxConstraints),
      ),
      .none => _computeEmptySize(boxConstraints),
    };
  }

  @override
  void performLayout() {
    final boxConstraints =
        _additionalConstraints?.enforce(constraints) ?? constraints;

    switch (_effectiveSizeDriver) {
      case .child:
        final padding = _resolvedPadding;
        final alignment = _resolvedAlignment;
        final child = _child!;
        if (alignment == null) {
          child.layout(boxConstraints.deflate(padding), parentUsesSize: true);
          size = boxConstraints.constrain(
            Size(
              child.size.width + padding.horizontal,
              child.size.height + padding.vertical,
            ),
          );
          _childOffset = padding.topLeft;
        } else {
          child.layout(
            boxConstraints.deflate(padding).loosen(),
            parentUsesSize: true,
          );
          final targetWidth = boxConstraints.hasBoundedWidth
              ? boxConstraints.maxWidth
              : child.size.width + padding.horizontal;
          final targetHeight = boxConstraints.hasBoundedHeight
              ? boxConstraints.maxHeight
              : child.size.height + padding.vertical;
          size = boxConstraints.constrain(Size(targetWidth, targetHeight));
          final innerRect = Rect.fromLTWH(
            padding.left,
            padding.top,
            math.max(0.0, size.width - padding.horizontal),
            math.max(0.0, size.height - padding.vertical),
          );
          _childOffset = alignment.inscribe(child.size, innerRect).topLeft;
        }
        final tightSize = BoxConstraints.tight(size);
        _background?.layout(tightSize, parentUsesSize: false);
        _backdrop?.layout(tightSize, parentUsesSize: false);

      case .background:
        final background = _background!;
        background.layout(boxConstraints, parentUsesSize: true);
        size = boxConstraints.constrain(background.size);
        final tightSize = BoxConstraints.tight(size);
        _backdrop?.layout(tightSize, parentUsesSize: false);
        if (_child case final child?) {
          _layoutOverlayChild(child, tightSize);
        } else {
          _childOffset = Offset.zero;
        }

      case .none:
        size = _computeEmptySize(boxConstraints);
        final tightSize = BoxConstraints.tight(size);
        _background?.layout(tightSize, parentUsesSize: false);
        _backdrop?.layout(tightSize, parentUsesSize: false);
        if (_child case final child?) {
          _layoutOverlayChild(child, tightSize);
        } else {
          _childOffset = Offset.zero;
        }
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final additional = _additionalConstraints;
    if (additional != null &&
        additional.hasBoundedWidth &&
        additional.hasTightWidth) {
      return additional.minWidth;
    }
    final width = switch (_effectiveSizeDriver) {
      .child => () {
        final padding = _resolvedPadding;
        final effectiveHeight = additional?.constrainHeight(height) ?? height;
        final childHeight = effectiveHeight.isFinite
            ? math.max(0.0, effectiveHeight - padding.vertical)
            : effectiveHeight;
        return _child!.getMinIntrinsicWidth(childHeight) + padding.horizontal;
      }(),
      .background => _background!.getMinIntrinsicWidth(
        additional?.constrainHeight(height) ?? height,
      ),
      .none => 0.0,
    };
    return additional?.constrainWidth(width) ?? width;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final additional = _additionalConstraints;
    if (additional != null &&
        additional.hasBoundedWidth &&
        additional.hasTightWidth) {
      return additional.minWidth;
    }
    final width = switch (_effectiveSizeDriver) {
      .child => () {
        final padding = _resolvedPadding;
        final effectiveHeight = additional?.constrainHeight(height) ?? height;
        final childHeight = effectiveHeight.isFinite
            ? math.max(0.0, effectiveHeight - padding.vertical)
            : effectiveHeight;
        return _child!.getMaxIntrinsicWidth(childHeight) + padding.horizontal;
      }(),
      .background => _background!.getMaxIntrinsicWidth(
        additional?.constrainHeight(height) ?? height,
      ),
      .none => 0.0,
    };
    return additional?.constrainWidth(width) ?? width;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final additional = _additionalConstraints;
    if (additional != null &&
        additional.hasBoundedHeight &&
        additional.hasTightHeight) {
      return additional.minHeight;
    }
    final height = switch (_effectiveSizeDriver) {
      .child => () {
        final padding = _resolvedPadding;
        final effectiveWidth = additional?.constrainWidth(width) ?? width;
        final childWidth = effectiveWidth.isFinite
            ? math.max(0.0, effectiveWidth - padding.horizontal)
            : effectiveWidth;
        return _child!.getMinIntrinsicHeight(childWidth) + padding.vertical;
      }(),
      .background => _background!.getMinIntrinsicHeight(
        additional?.constrainWidth(width) ?? width,
      ),
      .none => 0.0,
    };
    return additional?.constrainHeight(height) ?? height;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final additional = _additionalConstraints;
    if (additional != null &&
        additional.hasBoundedHeight &&
        additional.hasTightHeight) {
      return additional.minHeight;
    }
    final height = switch (_effectiveSizeDriver) {
      .child => () {
        final padding = _resolvedPadding;
        final effectiveWidth = additional?.constrainWidth(width) ?? width;
        final childWidth = effectiveWidth.isFinite
            ? math.max(0.0, effectiveWidth - padding.horizontal)
            : effectiveWidth;
        return _child!.getMaxIntrinsicHeight(childWidth) + padding.vertical;
      }(),
      .background => _background!.getMaxIntrinsicHeight(
        additional?.constrainWidth(width) ?? width,
      ),
      .none => 0.0,
    };
    return additional?.constrainHeight(height) ?? height;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    if (_child case final child?) {
      final result = child.getDistanceToActualBaseline(baseline);
      return result == null ? null : result + _childOffset.dy;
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
    final boxConstraints =
        _additionalConstraints?.enforce(constraints) ?? constraints;
    final driver = _effectiveSizeDriver;
    if (_child case final child?) {
      final padding = _resolvedPadding;
      final alignment = _resolvedAlignment;
      final availableConstraints = driver == .child
          ? boxConstraints
          : BoxConstraints.tight(computeDryLayout(constraints));

      if (alignment == null) {
        final result = child.getDryBaseline(
          availableConstraints.deflate(padding),
          baseline,
        );
        return result == null ? null : result + padding.top;
      }

      final childConstraints = availableConstraints.deflate(padding).loosen();
      final result = child.getDryBaseline(childConstraints, baseline);
      if (result == null) return null;
      final childSize = child.getDryLayout(childConstraints);
      final drySize = driver == .child
          ? boxConstraints.constrain(
              Size(
                boxConstraints.hasBoundedWidth
                    ? boxConstraints.maxWidth
                    : childSize.width + padding.horizontal,
                boxConstraints.hasBoundedHeight
                    ? boxConstraints.maxHeight
                    : childSize.height + padding.vertical,
              ),
            )
          : availableConstraints.smallest;
      final innerRect = Rect.fromLTWH(
        padding.left,
        padding.top,
        math.max(0.0, drySize.width - padding.horizontal),
        math.max(0.0, drySize.height - padding.vertical),
      );
      final childOffsetY = alignment.inscribe(childSize, innerRect).topLeft.dy;
      return result + childOffsetY;
    }
    if (_background case final background?) {
      final backConstraints = driver == .background
          ? boxConstraints
          : BoxConstraints.tight(_computeEmptySize(boxConstraints));
      return background.getDryBaseline(backConstraints, baseline);
    }
    return null;
  }

  void _paintContents(PaintingContext context, Offset offset) {
    if (_background case final background?) {
      context.paintChild(background, offset);
    }
    if (_backdrop case final backdrop?) {
      context.paintChild(backdrop, offset);
    }
    if (_child case final child?) {
      context.paintChild(child, offset + _childOffset);
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_color case final color?) {
      final paint = (_bgPaint ??= Paint())..color = color;
      context.canvas.drawRect(offset & size, paint);
    } else if (_decoration case final decoration?) {
      final painter = _backgroundPainter ??= decoration.createBoxPainter(
        markNeedsPaint,
      );
      final filledConfiguration = _configuration.copyWith(size: size);
      if (decoration.isComplex) {
        context.setIsComplexHint();
      }
      painter.paint(context.canvas, offset, filledConfiguration);
    }

    if (_clipBehavior != .none && _decoration != null) {
      final clipRect = Offset.zero & size;
      final clipPath = _decoration!.getClipPath(
        clipRect,
        _configuration.textDirection ?? .ltr,
      );
      _clipPathLayer.layer = context.pushClipPath(
        needsCompositing,
        offset,
        clipRect,
        clipPath,
        _paintContents,
        clipBehavior: _clipBehavior,
        oldLayer: _clipPathLayer.layer,
      );
    } else {
      _clipPathLayer.layer = null;
      _paintContents(context, offset);
    }

    if (_foregroundDecoration case final foreground?) {
      final painter = _foregroundPainter ??= foreground.createBoxPainter(
        markNeedsPaint,
      );
      final filledConfiguration = _configuration.copyWith(size: size);
      if (foreground.isComplex) {
        context.setIsComplexHint();
      }
      painter.paint(context.canvas, offset, filledConfiguration);
    }
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) {
    if (_clipBehavior != .none && _decoration != null) {
      return Offset.zero & size;
    }
    return null;
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (identical(child, _child)) {
      transform.translateByDouble(_childOffset.dx, _childOffset.dy, 0.0, 1.0);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_clipBehavior != .none &&
        _decoration != null &&
        !_decoration!.hitTest(
          size,
          position,
          textDirection: _configuration.textDirection,
        )) {
      return false;
    }

    if (_child case final child?) {
      final isHit = result.addWithPaintOffset(
        offset: _childOffset,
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
