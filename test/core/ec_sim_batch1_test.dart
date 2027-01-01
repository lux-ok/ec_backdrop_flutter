// ec_sim_batch1_test.dart

import 'package:ec_backdrop_flutter/src/core/ec_sim.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Batch 1 static specs and geometry', () {
    test('EcSimBlur scales sigmas, tint color, and formats CSS filter', () {
      const hidden = EcSimBlur(
        sigmaX: 12,
        color: EcSimArgb(0x80102030),
        opacity: 0.0,
      );
      expect(hidden.isVisible, isFalse);
      expect(hidden.effectiveSigmaX, 0.0);
      expect(hidden.effectiveSigmaY, 0.0);
      expect(hidden.effectiveColor!.alpha, 0);
      expect(hidden.toCssBackdropFilter(), 'none');

      const visible = EcSimBlur(
        sigmaX: 10,
        sigmaY: 20,
        color: EcSimArgb(0x80102030),
        opacity: 0.5,
      );
      expect(visible.isVisible, isTrue);
      expect(visible.effectiveSigmaX, 5.0);
      expect(visible.effectiveSigmaY, 10.0);
      expect(visible.effectiveColor!.alpha, 64);
      expect(visible.toCssBackdropFilter(), 'blur(5.00px)');
    });

    test('EcSimVignette computes effective color and CSS gradient', () {
      const spec = EcSimVignette(
        center: .topLeft,
        innerStop: 0.2,
        outerStop: 0.9,
        opacity: 0.5,
      );
      expect(spec.isVisible, isTrue);
      expect(spec.effectiveColor.alpha, (0xA6 * 0.5).round());
      final css = spec.toCssRadialGradient();
      expect(css, startsWith('radial-gradient(circle at 0% 0%,'));
      expect(css, contains('20.0%'));
      expect(css, contains('90.0%'));
    });

    test(
      'EcSimGrid caches results and handles all patterns and empty size',
      () {
        final geom = EcSimGrid();
        expect(
          geom.ensureGeometry(
            width: 0,
            height: 0,
            pattern: .dots,
            spacing: 24,
            crossSize: 5,
          ),
          isFalse,
        );
        expect(
          geom.ensureGeometry(
            width: 100,
            height: 60,
            pattern: .dots,
            spacing: 25,
            crossSize: 5,
          ),
          isTrue,
        );
        expect(geom.pointFloatCount, 4 * 3 * 2);
        // Cache hit returns false.
        expect(
          geom.ensureGeometry(
            width: 100,
            height: 60,
            pattern: .dots,
            spacing: 25,
            crossSize: 5,
          ),
          isFalse,
        );

        expect(
          geom.ensureGeometry(
            width: 100,
            height: 60,
            pattern: .lines,
            spacing: 25,
            crossSize: 5,
          ),
          isTrue,
        );
        expect(geom.segmentFloatCount, greaterThan(0));
        expect(geom.segmentFloatCount % 4, 0);

        expect(
          geom.ensureGeometry(
            width: 100,
            height: 60,
            pattern: .crosses,
            spacing: 25,
            crossSize: 6,
          ),
          isTrue,
        );
        expect(geom.segmentFloatCount, greaterThan(0));
        expect(geom.segmentFloatCount % 8, 0);
      },
    );
  });

  group('Batch 1 pure-time sims', () {
    test('EcSimAurora steps, resets, computes finite orbits and stops', () {
      final sim = EcSimAurora();
      final stops = EcSimAurora.gradientStops(100, 56);
      expect(stops, hasLength(5));
      expect(stops.first, 0.0);
      expect(stops.last, 1.0);

      sim.computeFrame(width: 0, height: 0, count: 3);
      expect(sim.orbCount, 0);

      sim.computeFrame(width: 400, height: 300, count: 3);
      expect(sim.orbCount, 3);
      final x0 = sim.orbX[0];
      final buf = sim.orbX;

      sim.step(0.5, speed: 1.0);
      sim.computeFrame(width: 400, height: 300, count: 3);
      expect(identical(sim.orbX, buf), isTrue);
      expect(sim.orbX[0], isNot(equals(x0)));
      expect(sim.orbX[0].isFinite, isTrue);

      sim.reset();
      expect(sim.time, 0.0);
    });

    test('EcSimDnaHelix computes both vertical and horizontal projections', () {
      final sim = EcSimDnaHelix();
      sim.computeFrame(
        width: 300,
        height: 400,
        pairCount: 10,
        turns: 2.0,
        amplitude: 0.2,
        nodeRadius: 4.0,
        axis: .vertical,
      );
      expect(sim.pairCount, 10);
      expect(sim.ay[0], lessThan(sim.ay[9]));

      sim.step(0.3, speed: 1.0);
      sim.computeFrame(
        width: 300,
        height: 400,
        pairCount: 10,
        turns: 2.0,
        amplitude: 0.2,
        nodeRadius: 4.0,
        axis: .horizontal,
      );
      expect(sim.ax[0], lessThan(sim.ax[9]));
      expect(sim.rungStrokeWidth, inInclusiveRange(1.0, 2.4));

      sim.reset();
      expect(sim.phase, 0.0);
    });

    test('EcSimHalftone buckets visible dots and handles empty size', () {
      final sim = EcSimHalftone();
      sim.computeFrame(
        width: 0,
        height: 0,
        spacing: 18,
        minRadius: 1,
        maxRadius: 6,
        frequency: 0.02,
      );
      expect(sim.bucketCounts, everyElement(0));

      sim.computeFrame(
        width: 200,
        height: 120,
        spacing: 20,
        minRadius: 1,
        maxRadius: 6,
        frequency: 0.022,
      );
      final totalVisible = sim.bucketCounts.fold<int>(0, (a, b) => a + b);
      expect(totalVisible, greaterThan(0));
      expect(
        EcSimHalftone.bucketDiameter(0, minRadius: 1, maxRadius: 6),
        greaterThanOrEqualTo(0.3),
      );
    });

    test('EcSimLissajous samples all ribbons cleanly', () {
      final sim = EcSimLissajous();
      sim.computeFrame(
        width: 300,
        height: 200,
        ribbonCount: 3,
        freqX: 3,
        freqY: 2,
        samples: 32,
      );
      expect(sim.ribbonCount, 3);
      expect(sim.pointsPerRibbon, 33);
      expect(sim.ribbonX[0].isFinite, isTrue);
      sim.step(0.4, speed: 1.0);
      expect(sim.time, closeTo(0.4, 1e-9));
      sim.reset();
      expect(sim.time, 0.0);
    });

    test(
      'EcSimMatrixRain is deterministic and reallocates on seed/count change',
      () {
        final a = EcSimMatrixRain(count: 16, seed: 19);
        final b = EcSimMatrixRain(count: 16, seed: 19);
        expect(a.xRatio, equals(b.xRatio));
        expect(a.velocity, equals(b.velocity));

        a.step(0.25, speed: 1.2);
        a.computeFrame(width: 320, height: 240, strokeWidth: 2.0);
        expect(a.colHeadY[0].isFinite, isTrue);
        expect(a.trailPositions.length, 16 * 24);

        a.reallocate(count: 24, seed: 99);
        expect(a.count, 24);
        expect(a.colX.length, 24);
      },
    );

    test('EcSimRadar wraps sweep angle and computes blip persistence', () {
      final sim = EcSimRadar(blipCount: 8, seed: 31);
      sim.computeFrame(width: 300, height: 300);
      expect(sim.maxRadius, closeTo(300 * 0.46, 1e-9));

      sim.step(10.0, speed: 1.0);
      expect(sim.angle, inInclusiveRange(0.0, 6.29));
      sim.computeFrame(width: 300, height: 300);
      for (var i = 0; i < sim.blipCount; i++) {
        expect(sim.blipGlow[i], inInclusiveRange(0.0, 1.0));
      }
      sim.reset();
      expect(sim.angle, 0.0);
    });

    test('EcSimRipple wraps phase and computes eased radii', () {
      final sim = EcSimRipple();
      sim.computeFrame(
        width: 200,
        height: 100,
        center: .bottomRight,
        ringCount: 4,
      );
      expect(sim.originX, 200.0);
      expect(sim.originY, 100.0);
      expect(sim.ringCount, 4);
      expect(sim.ringRadii[0], 0.0);
      expect(sim.ringRadii[1], greaterThan(0.0));

      sim.step(1.25, speed: 1.0);
      expect(sim.phase, closeTo(0.25, 1e-9));
      sim.reset();
      expect(sim.phase, 0.0);
    });

    test('EcSimSnow is deterministic and buckets all flakes', () {
      final a = EcSimSnow(count: 40, seed: 13);
      final b = EcSimSnow(count: 40, seed: 13);
      expect(a.x, equals(b.x));

      a.step(0.5, speed: 1.0);
      a.computeFrame(width: 400, height: 300, wind: 0.25);
      final totalFlakes = a.bucketPoints.fold<int>(
        0,
        (sum, buf) => sum + buf.length ~/ 2,
      );
      expect(totalFlakes, 40);
      expect(EcSimSnow.isForegroundBucket(EcSimSnow.bucketCount - 1), isTrue);
    });

    test('EcSimStarfield keeps time unscaled and assigns valid glints', () {
      final sim = EcSimStarfield(count: 50, seed: 42);
      sim.step(0.5);
      sim.computeFrame(
        width: 400,
        height: 300,
        speed: 0.35,
        twinkleSpeed: 1.6,
        maxRadius: 1.8,
        showGlint: true,
      );
      for (var i = 0; i < sim.count; i++) {
        expect(sim.starAlphaFactor[i], inInclusiveRange(0.0, 1.0));
        expect(
          sim.starGlintBucket[i] == 255 ||
              sim.starGlintBucket[i] < EcSimStarfield.glintBucketCount,
          isTrue,
        );
      }
      sim.reset();
      expect(sim.time, 0.0);
    });

    test(
      'EcSimWave samples multi-layer vertices and exposes layer helpers',
      () {
        final sim = EcSimWave();
        sim.computeFrame(
          width: 320,
          height: 180,
          layerCount: 3,
          amplitude: 26,
          heightFactor: 0.45,
          frequency: 1.5,
        );
        expect(sim.layerCount, 3);
        expect(sim.sampleCount, greaterThan(10));
        expect(sim.waveY[0].isFinite, isTrue);

        sim.step(0.2, speed: 0.8);
        expect(sim.time, closeTo(0.16, 1e-9));
        sim.reset();
        expect(sim.time, 0.0);
      },
    );
  });
}
