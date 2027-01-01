import 'package:flutter/widgets.dart';
import 'package:flutter_ec_backdrop/flutter_ec_backdrop.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {double width = 320, double height = 200}) =>
    Directionality(
      textDirection: .ltr,
      child: SizedBox(width: width, height: height, child: child),
    );

void main() {
  group('EcBackdrop and EcAnimatedBackdrop interface contract', () {
    final allBackdrops =
        <
          (
            String name,
            EcBackdrop Function(double opacity) build,
            EcBackdrop defaultInstance,
            double expectedDefaultOpacity,
            bool expectedAnimated,
          )
        >[
          (
            'aurora',
            (o) => EcBackdrop.aurora(opacity: o),
            const EcBackdrop.aurora(),
            0.35,
            true,
          ),
          (
            'birds',
            (o) => EcBackdrop.birds(opacity: o),
            const EcBackdrop.birds(),
            1.0,
            true,
          ),
          (
            'blur',
            (o) => EcBackdrop.blur(opacity: o, color: const Color(0x440F172A)),
            const EcBackdrop.blur(),
            1.0,
            false,
          ),
          (
            'bokeh',
            (o) => EcBackdrop.bokeh(opacity: o),
            const EcBackdrop.bokeh(),
            1.0,
            true,
          ),
          (
            'caustics',
            (o) => EcBackdrop.caustics(opacity: o),
            const EcBackdrop.caustics(),
            1.0,
            true,
          ),
          (
            'dnaHelix',
            (o) => EcBackdrop.dnaHelix(opacity: o),
            const EcBackdrop.dnaHelix(),
            1.0,
            true,
          ),
          (
            'fireflies',
            (o) => EcBackdrop.fireflies(opacity: o),
            const EcBackdrop.fireflies(),
            1.0,
            true,
          ),
          (
            'flowField',
            (o) => EcBackdrop.flowField(opacity: o),
            const EcBackdrop.flowField(),
            1.0,
            true,
          ),
          (
            'gameOfLife',
            (o) => EcBackdrop.gameOfLife(opacity: o),
            const EcBackdrop.gameOfLife(),
            1.0,
            true,
          ),
          (
            'grid',
            (o) => EcBackdrop.grid(opacity: o),
            const EcBackdrop.grid(),
            1.0,
            false,
          ),
          (
            'halftone',
            (o) => EcBackdrop.halftone(opacity: o),
            const EcBackdrop.halftone(),
            1.0,
            true,
          ),
          (
            'lightning',
            (o) => EcBackdrop.lightning(opacity: o),
            const EcBackdrop.lightning(),
            1.0,
            true,
          ),
          (
            'lissajous',
            (o) => EcBackdrop.lissajous(opacity: o),
            const EcBackdrop.lissajous(),
            1.0,
            true,
          ),
          (
            'lowPoly',
            (o) => EcBackdrop.lowPoly(opacity: o),
            const EcBackdrop.lowPoly(),
            1.0,
            true,
          ),
          (
            'matrixRain',
            (o) => EcBackdrop.matrixRain(opacity: o),
            const EcBackdrop.matrixRain(),
            0.65,
            true,
          ),
          (
            'metaballs',
            (o) => EcBackdrop.metaballs(opacity: o),
            const EcBackdrop.metaballs(),
            1.0,
            true,
          ),
          (
            'petals',
            (o) => EcBackdrop.petals(opacity: o),
            const EcBackdrop.petals(),
            1.0,
            true,
          ),
          (
            'plexus',
            (o) => EcBackdrop.plexus(opacity: o),
            const EcBackdrop.plexus(),
            1.0,
            true,
          ),
          (
            'radar',
            (o) => EcBackdrop.radar(opacity: o),
            const EcBackdrop.radar(),
            1.0,
            true,
          ),
          (
            'rain',
            (o) => EcBackdrop.rain(opacity: o),
            const EcBackdrop.rain(),
            1.0,
            true,
          ),
          (
            'ripple',
            (o) => EcBackdrop.ripple(opacity: o),
            const EcBackdrop.ripple(),
            1.0,
            true,
          ),
          (
            'snow',
            (o) => EcBackdrop.snow(opacity: o),
            const EcBackdrop.snow(),
            1.0,
            true,
          ),
          (
            'starfield',
            (o) => EcBackdrop.starfield(opacity: o),
            const EcBackdrop.starfield(),
            1.0,
            true,
          ),
          (
            'topographic',
            (o) => EcBackdrop.topographic(opacity: o),
            const EcBackdrop.topographic(),
            1.0,
            true,
          ),
          (
            'tvNoise',
            (o) => EcBackdrop.tvNoise(opacity: o),
            const EcBackdrop.tvNoise(),
            1.0,
            true,
          ),
          (
            'vignette',
            (o) => EcBackdrop.vignette(opacity: o),
            const EcBackdrop.vignette(),
            1.0,
            false,
          ),
          (
            'warp',
            (o) => EcBackdrop.warp(opacity: o),
            const EcBackdrop.warp(),
            1.0,
            true,
          ),
          (
            'wave',
            (o) => EcBackdrop.wave(opacity: o),
            const EcBackdrop.wave(),
            1.0,
            true,
          ),
        ];

    test('all 28 backdrops expose expected interface and default opacity', () {
      expect(allBackdrops.length, 28);
      for (final (name, _, instance, expectedOpacity, expectedAnimated)
          in allBackdrops) {
        expect(
          instance.opacity,
          expectedOpacity,
          reason: '$name default opacity mismatch',
        );
        expect(
          instance is EcAnimatedBackdrop,
          expectedAnimated,
          reason: '$name EcAnimatedBackdrop conformance mismatch',
        );
        if (instance is EcAnimatedBackdrop) {
          expect(instance.autoStart, isTrue, reason: name);
          expect(
            instance.fadeInDuration,
            const Duration(milliseconds: 300),
            reason: name,
          );
          expect(
            instance.fadeOutDuration,
            const Duration(milliseconds: 300),
            reason: name,
          );
        }
      }
    });

    testWidgets(
      'all 28 backdrops render at 0.5 and skip painting / dispose tickers at 0.0',
      (tester) async {
        for (final (name, build, _, _, expectedAnimated) in allBackdrops) {
          await tester.pumpWidget(
            _wrap(KeyedSubtree(key: ValueKey('${name}_05'), child: build(0.5))),
          );
          await tester.pump(const Duration(milliseconds: 16));
          expect(tester.takeException(), isNull, reason: '$name at 0.5');

          await tester.pumpWidget(
            _wrap(KeyedSubtree(key: ValueKey('${name}_00'), child: build(0.0))),
          );
          await tester.pumpAndSettle();
          expect(
            find.byType(CustomPaint),
            findsNothing,
            reason: '$name should skip CustomPaint at opacity 0.0',
          );
          expect(
            find.byType(BackdropFilter),
            findsNothing,
            reason: '$name should skip BackdropFilter at opacity 0.0',
          );

          if (expectedAnimated) {
            // Re-enabling opacity from 0.0 -> 0.5 remounts painting & ticker.
            await tester.pumpWidget(
              _wrap(
                KeyedSubtree(key: ValueKey('${name}_00'), child: build(0.5)),
              ),
            );
            await tester.pump(const Duration(milliseconds: 16));
            expect(
              find.byType(CustomPaint),
              findsOneWidget,
              reason: '$name should remount painting when opacity > 0.0',
            );
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    test('asserts opacity stays within [0.0, 1.0]', () {
      for (final (name, build, _, _, _) in allBackdrops) {
        expect(() => build(-0.01), throwsAssertionError, reason: name);
        expect(() => build(1.01), throwsAssertionError, reason: name);
      }
    });
  });
}
