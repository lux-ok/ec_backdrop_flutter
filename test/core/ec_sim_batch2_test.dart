// ec_sim_batch2_test.dart

import 'package:flutter_ec_backdrop/src/core/ec_sim.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EcSimBirds', () {
    test(
      'supports small direct loop, spatial hash (>48), wrap, and softTurn',
      () {
        for (final (count, boundary) in const [
          (24, EcBirdsBoundary.softTurn),
          (64, EcBirdsBoundary.softTurn),
          (64, EcBirdsBoundary.wrap),
        ]) {
          final flock = EcSimBirds(count: count, colorCount: 3, seed: 7);
          flock.ensureSize(400, 300);
          final prevX = flock.x[0];
          flock.step(
            1.0 / 60.0,
            boundary: boundary,
            birdSize: 10.0,
            speed: 1.0,
            flapSpeed: 8.0,
            perceptionRadius: 72.0,
            separationWeight: 1.4,
            alignmentWeight: 1.0,
            cohesionWeight: 0.85,
          );
          expect(flock.x[0].isFinite, isTrue);
          expect(flock.y[0].isFinite, isTrue);
          expect(flock.x[0], isNot(equals(prevX)));
        }
      },
    );

    test('hovers at speed 0 and reassigns colors deterministically', () {
      expect(EcSimBirdsDefaults.cohesionWeight, 0.85);
      final flock = EcSimBirds(count: 16, colorCount: 3, seed: 7);
      flock.ensureSize(300, 200);
      final x0 = flock.x[0];
      final phase0 = flock.flapPhase[0];

      flock.step(
        0.05,
        boundary: .softTurn,
        birdSize: 10.0,
        speed: 0.0,
        flapSpeed: 8.0,
        perceptionRadius: 72.0,
        separationWeight: 1.4,
        alignmentWeight: 1.0,
        cohesionWeight: 0.85,
      );
      expect(flock.x[0], equals(x0));
      expect(flock.flapPhase[0], greaterThan(phase0));

      flock.reassignColors(5, 7);
      for (final idx in flock.colorIndex) {
        expect(idx, inInclusiveRange(0, 4));
      }
    });
  });

  group('EcSimPlexus', () {
    test('discovers bucketed edges and bounces nodes inside bounds', () {
      final sim = EcSimPlexus(count: 40, seed: 41);
      sim.computeFrame(width: 300, height: 200, maxDistance: 120);
      final totalEdgeFloats = sim.bucketEdges.fold<int>(
        0,
        (a, b) => a + b.floatCount,
      );
      expect(totalEdgeFloats, greaterThan(0));
      expect(totalEdgeFloats % 4, 0);

      for (var i = 0; i < 20; i++) {
        sim.step(0.1, speed: 2.0);
      }
      for (var i = 0; i < sim.count; i++) {
        expect(sim.x[i], inInclusiveRange(0.0, 300.0));
        expect(sim.y[i], inInclusiveRange(0.0, 200.0));
      }
    });
  });

  group('EcSimMetaballs', () {
    test('evaluates scalar field, bounces blobs, and handles resize', () {
      final sim = EcSimMetaballs(
        count: 5,
        minRadius: 30,
        maxRadius: 50,
        seed: 71,
      );
      sim.computeFrame(width: 0, height: 0, resolution: 10);
      expect(sim.cols, 0);

      sim.computeFrame(width: 200, height: 150, resolution: 20);
      expect(sim.cols, 10);
      expect(sim.rows, 8);
      expect(sim.stride, 11);
      expect(sim.field.length, greaterThanOrEqualTo(11 * 9));

      var maxVal = 0.0;
      for (var i = 0; i < sim.stride * (sim.rows + 1); i++) {
        if (sim.field[i] > maxVal) maxVal = sim.field[i];
      }
      expect(maxVal, greaterThan(0.5));

      sim.step(0.05, speed: 1.0);
      sim.ensureSize(400, 300);
      expect(sim.x[0].isFinite, isTrue);
    });
  });

  group('EcSimTopographic', () {
    test('generates deterministic minor and index contour segments', () {
      final a = EcSimTopographic();
      final b = EcSimTopographic();
      a.computeFrame(
        width: 240,
        height: 180,
        levelCount: 7,
        resolution: 18,
        noiseScale: 0.006,
        seed: 97,
      );
      b.computeFrame(
        width: 240,
        height: 180,
        levelCount: 7,
        resolution: 18,
        noiseScale: 0.006,
        seed: 97,
      );
      expect(a.minorFloatCount, equals(b.minorFloatCount));
      expect(a.indexFloatCount, equals(b.indexFloatCount));
      expect(a.minorFloatCount + a.indexFloatCount, greaterThan(0));
      expect(a.minorFloatCount % 4, 0);
      expect(a.indexFloatCount % 4, 0);

      a.step(0.5, speed: 1.0);
      expect(a.time, closeTo(0.5, 1e-9));
      a.reset();
      expect(a.time, 0.0);
    });
  });

  group('EcSimFlowField', () {
    test(
      'warms up trails on ensureSize, steps, resizes, and reassigns colors',
      () {
        final sim = EcSimFlowField(
          particleCount: 24,
          trailLength: 8,
          colorCount: 3,
          seed: 19,
        );
        sim.ensureSize(300, 200);
        expect(sim.trailCount[0], greaterThan(1));

        sim.step(1.0 / 60.0, speed: 1.0, noiseScale: 0.004);
        final headX = sim.trailX[sim.trailHead[0]];
        expect(headX.isFinite, isTrue);

        sim.ensureSize(600, 400);
        expect(sim.trailX[sim.trailHead[0]], closeTo(headX * 2.0, 1e-6));

        sim.reassignColors(4, 19);
        for (final idx in sim.colorIndex) {
          expect(idx, inInclusiveRange(0, 3));
        }
      },
    );
  });

  group('EcSimTvNoise', () {
    test('throttles by fps, handles empty size, and generates deterministic specks', () {
      final sim = EcSimTvNoise();
      expect(sim.step(0.01, fps: 0.0), isFalse);
      expect(sim.step(0.02, fps: 20.0), isFalse); // interval 0.05
      expect(sim.step(0.04, fps: 20.0), isTrue);
      expect(sim.seed, 1);

      sim.computeFrame(width: 0, height: 0, density: 1.0);
      expect(sim.pointFloatCount, 0);

      sim.computeFrame(width: 320, height: 240, density: 1.0);
      expect(sim.pointFloatCount, greaterThanOrEqualTo(400));
      final snap = sim.brightPoints.toList();

      sim.computeFrame(width: 320, height: 240, density: 1.0);
      expect(sim.brightPoints, equals(snap));

      sim.reset();
      expect(sim.seed, 0);
    });
  });
}
