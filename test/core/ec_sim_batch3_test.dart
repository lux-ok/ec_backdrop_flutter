// ec_sim_batch3_test.dart

import 'dart:typed_data';

import 'package:flutter_ec_backdrop/src/core/ec_sim.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EcSimBokeh', () {
    test('scales on ensureSize, wraps on step, computes frame, and is deterministic', () {
      final a = EcSimBokeh(
        count: 16,
        colorCount: 4,
        minRadius: 18.0,
        maxRadius: 56.0,
        seed: 101,
      );
      final b = EcSimBokeh(
        count: 16,
        colorCount: 4,
        minRadius: 18.0,
        maxRadius: 56.0,
        seed: 101,
      );

      a.ensureSize(0.0, 200.0);
      a.step(0.1, speed: 1.0);

      a.ensureSize(300.0, 200.0);
      b.ensureSize(300.0, 200.0);
      expect(a.x, equals(b.x));
      expect(a.y, equals(b.y));

      final x0 = a.x[0];
      final p0 = a.phase[0];
      for (var i = 0; i < 60; i++) {
        a.step(0.25, speed: 1.5);
      }
      a.computeFrame(width: 300.0, height: 200.0);
      expect(a.renderRadius[0], greaterThan(0.0));
      expect(a.renderAlphaFactor[0], inInclusiveRange(0.4, 1.0));
      expect(a.renderRimStrokeWidth[0], inInclusiveRange(1.0, 2.5));
      final hx = Float64List(6);
      final hy = Float64List(6);
      EcSimBokeh.writeHexagonVertices(10.0, 20.0, 15.0, 0.0, hx, hy);
      expect(hx[0], closeTo(25.0, 1e-9));
      expect(hy[0], closeTo(20.0, 1e-9));

      expect(a.x[0], isNot(equals(x0)));
      expect(a.phase[0], greaterThan(p0));
      for (var i = 0; i < a.count; i++) {
        final r = a.radius[i];
        expect(a.x[i].isFinite, isTrue);
        expect(a.y[i].isFinite, isTrue);
        expect(a.x[i], inInclusiveRange(-r, 300.0 + r));
        expect(a.y[i], inInclusiveRange(-r, 200.0 + r));
      }

      final scaledX0 = a.x[0];
      a.ensureSize(600.0, 400.0);
      expect(a.x[0], closeTo(scaledX0 * 2.0, 1e-6));

      a.reassignColors(3, 101);
      for (final idx in a.colorIndex) {
        expect(idx, inInclusiveRange(0, 2));
      }

      a.reset(
        count: 16,
        colorCount: 4,
        minRadius: 18.0,
        maxRadius: 56.0,
        seed: 101,
      );
      a.ensureSize(600.0, 400.0);
      expect(a.phase, equals(b.phase));
      expect(
        EcBokehShape.values,
        containsAll([EcBokehShape.circle, EcBokehShape.hexagon]),
      );
    });
  });

  group('EcSimCaustics', () {
    test(
      'guards empty size, evaluates Voronoi ridge colors, steps, and resets',
      () {
        final sim = EcSimCaustics(cellCount: 12, seed: 83);
        const base = EcSimCausticsDefaults.color;
        const hi = EcSimCausticsDefaults.highlightColor;

        sim.computeFrame(
          width: 0.0,
          height: 150.0,
          resolution: 22.0,
          color: base,
          highlightColor: hi,
          intensity: 1.0,
        );
        expect(sim.cols, 0);
        expect(sim.rows, 0);

        sim.computeFrame(
          width: 220.0,
          height: 160.0,
          resolution: 22.0,
          color: base,
          highlightColor: hi,
          intensity: 1.0,
        );
        expect(sim.cols, greaterThanOrEqualTo(4));
        expect(sim.rows, greaterThanOrEqualTo(4));
        expect(sim.indices.length, equals(sim.cols * sim.rows * 6));
        expect(sim.positions.every((v) => v.isFinite), isTrue);
        final hasAlpha = sim.colors.any((argb) => ((argb >> 24) & 0xFF) > 0);
        expect(hasAlpha, isTrue);
        final snap0 = sim.colors.toList();

        sim.step(0.8, speed: 1.0);
        sim.computeFrame(
          width: 220.0,
          height: 160.0,
          resolution: 22.0,
          color: base,
          highlightColor: hi,
          intensity: 1.0,
        );
        expect(sim.time, closeTo(0.8, 1e-9));
        expect(sim.colors, isNot(equals(snap0)));

        sim.reset(cellCount: 12, seed: 83);
        expect(sim.time, 0.0);
        sim.computeFrame(
          width: 220.0,
          height: 160.0,
          resolution: 22.0,
          color: base,
          highlightColor: hi,
          intensity: 1.0,
        );
        expect(sim.colors, equals(snap0));
      },
    );
  });

  group('EcSimFireflies', () {
    test(
      'supports pulse-only mode, Brownian drift, computeFrame, and determinism',
      () {
        final a = EcSimFireflies(count: 20, colorCount: 3, seed: 29);
        final b = EcSimFireflies(count: 20, colorCount: 3, seed: 29);
        a.ensureSize(320.0, 240.0);
        b.ensureSize(320.0, 240.0);
        expect(a.x, equals(b.x));

        final x0 = a.x[0];
        final p0 = a.pulsePhase[0];
        a.step(0.05, speed: 0.0, pulseSpeed: 1.6);
        expect(a.x[0], equals(x0));
        expect(a.pulsePhase[0], greaterThan(p0));

        for (var i = 0; i < 40; i++) {
          a.step(0.05, speed: 1.0, pulseSpeed: 1.6);
        }
        a.computeFrame(
          width: 320.0,
          height: 240.0,
          maxRadius: 3.2,
          glowScale: 4.2,
        );
        expect(a.renderHaloRadius[0], greaterThan(a.renderMidRadius[0]));
        expect(a.renderMidRadius[0], greaterThan(a.renderRadius[0]));
        expect(a.renderAlphaFactor[0], inInclusiveRange(0.0, 1.0));

        expect(a.x[0], isNot(equals(x0)));
        for (var i = 0; i < a.count; i++) {
          expect(a.x[i].isFinite, isTrue);
          expect(a.y[i].isFinite, isTrue);
          expect(a.x[i], inInclusiveRange(-20.0, 340.0));
          expect(a.y[i], inInclusiveRange(-20.0, 260.0));
        }

        a.reassignColors(5, 29);
        for (final idx in a.colorIndex) {
          expect(idx, inInclusiveRange(0, 4));
        }

        a.reset(count: 20, colorCount: 3, seed: 29);
        expect(a.x, equals(b.x));
      },
    );
  });

  group('EcSimGameOfLife', () {
    test(
      'guards zero size, advances generations, updates fade, and resets',
      () {
        final sim = EcSimGameOfLife(density: 0.28, seed: 61, autoReseed: true);
        sim.ensureGrid(0.0, 200.0, 14.0);
        expect(sim.cols, 0);
        expect(sim.rows, 0);

        sim.ensureGrid(280.0, 210.0, 14.0);
        expect(sim.cols, 20);
        expect(sim.rows, 15);
        final initialSnap = sim.curr.toList();

        for (var i = 0; i < 20; i++) {
          sim.step(0.1, stepRate: 6.0);
        }
        expect(sim.generationCount, greaterThan(0));
        expect(sim.fade.every((v) => v >= 0.0 && v <= 1.0), isTrue);

        sim.reset(density: 0.28, seed: 61);
        expect(sim.cols, 0);
        expect(sim.generationCount, 0);
        sim.ensureGrid(280.0, 210.0, 14.0);
        expect(sim.curr, equals(initialSnap));
      },
    );

    test('autoReseed rescues dead board while autoReseed=false stays dead', () {
      final autoSim = EcSimGameOfLife(density: 0.2, seed: 61, autoReseed: true);
      autoSim.ensureGrid(280.0, 210.0, 14.0);
      autoSim.curr.fillRange(0, autoSim.curr.length, 0);
      autoSim.next.fillRange(0, autoSim.next.length, 0);

      for (var i = 0; i < 12; i++) {
        autoSim.step(1.0, stepRate: 1.0);
      }
      final rescuedAlive = autoSim.curr.fold<int>(0, (sum, v) => sum + v);
      expect(rescuedAlive, greaterThan(0));

      final pureSim = EcSimGameOfLife(
        density: 0.2,
        seed: 61,
        autoReseed: false,
      );
      pureSim.ensureGrid(280.0, 210.0, 14.0);
      pureSim.curr.fillRange(0, pureSim.curr.length, 0);
      pureSim.next.fillRange(0, pureSim.next.length, 0);

      for (var i = 0; i < 12; i++) {
        pureSim.step(1.0, stepRate: 1.0);
      }
      final pureAlive = pureSim.curr.fold<int>(0, (sum, v) => sum + v);
      expect(pureAlive, 0);
    });
  });

  group('EcSimLightning', () {
    test('seeds initial bolt, decays to cooldown, strikes again, flickers, and scales', () {
      final a = EcSimLightning(boltCount: 2, seed: 113);
      final b = EcSimLightning(boltCount: 2, seed: 113);
      a.ensureSize(400.0, 300.0);
      b.ensureSize(400.0, 300.0);

      expect(a.bolts[0].life, greaterThan(0.0));
      expect(a.bolts[0].mx, equals(b.bolts[0].mx));
      final tipX = a.bolts[0].mx[0];

      a.ensureSize(800.0, 600.0);
      expect(a.bolts[0].mx[0], closeTo(tipX * 2.0, 1e-6));

      var sawCooldown = false;
      var sawRestrike = false;
      for (var i = 0; i < 120; i++) {
        a.step(0.05, speed: 1.0, frequency: 2.0);
        if (a.bolts[0].life == 0.0) sawCooldown = true;
        if (sawCooldown && a.bolts[0].life > 0.0) {
          sawRestrike = true;
          break;
        }
      }
      expect(sawCooldown, isTrue);
      expect(sawRestrike, isTrue);
      expect(EcSimLightning.flickerFactor(0.0), 0.0);
      expect(EcSimLightning.flickerFactor(0.5), closeTo(0.25, 1e-9));
      expect(EcSimLightning.flickerFactor(0.85), inInclusiveRange(0.65, 1.0));

      a.reset(boltCount: 2, seed: 113);
      final c = EcSimLightning(boltCount: 2, seed: 113);
      c.ensureSize(800.0, 600.0);
      expect(a.bolts[0].mx, equals(c.bolts[0].mx));
    });
  });

  group('EcSimLowPoly', () {
    test('guards empty size/colors, evaluates triangles, steps, and resets deterministically', () {
      final sim = EcSimLowPoly(seed: 53);
      const palette = EcSimLowPolyDefaults.colors;

      sim.computeFrame(
        width: 0.0,
        height: 200.0,
        cellSize: 72.0,
        jitter: 0.4,
        colors: palette,
        lightIntensity: 0.18,
      );
      expect(sim.cols, 0);

      sim.computeFrame(
        width: 240.0,
        height: 180.0,
        cellSize: 72.0,
        jitter: 0.4,
        colors: const [],
        lightIntensity: 0.18,
      );
      expect(sim.cols, 0);

      sim.computeFrame(
        width: 240.0,
        height: 180.0,
        cellSize: 72.0,
        jitter: 0.4,
        colors: palette,
        lightIntensity: 0.18,
      );
      expect(sim.cols, greaterThanOrEqualTo(2));
      expect(sim.rows, greaterThanOrEqualTo(2));
      expect(sim.triPositions.length, equals(sim.cols * sim.rows * 12));
      expect(sim.triColors.length, equals(sim.cols * sim.rows * 6));
      expect(sim.triPositions.every((v) => v.isFinite), isTrue);
      expect(sim.triColors.every((argb) => ((argb >> 24) & 0xFF) > 0), isTrue);
      final posSnap = sim.triPositions.toList();

      sim.step(0.75, speed: 1.0);
      sim.computeFrame(
        width: 240.0,
        height: 180.0,
        cellSize: 72.0,
        jitter: 0.4,
        colors: palette,
        lightIntensity: 0.18,
      );
      expect(sim.triPositions, isNot(equals(posSnap)));

      sim.reset(seed: 53);
      expect(sim.time, 0.0);
      sim.computeFrame(
        width: 240.0,
        height: 180.0,
        cellSize: 72.0,
        jitter: 0.4,
        colors: palette,
        lightIntensity: 0.18,
      );
      expect(sim.triPositions, equals(posSnap));

      sim.reallocate(seed: 99);
      sim.computeFrame(
        width: 240.0,
        height: 180.0,
        cellSize: 72.0,
        jitter: 0.4,
        colors: palette,
        lightIntensity: 0.18,
      );
      expect(sim.triPositions, isNot(equals(posSnap)));
    });
  });

  group('EcSimPetals', () {
    test(
      'wraps under wind, computes basis vectors, reassigns colors, and resets',
      () {
        final a = EcSimPetals(count: 20, colorCount: 3, seed: 37);
        final b = EcSimPetals(count: 20, colorCount: 3, seed: 37);
        a.ensureSize(320.0, 240.0);
        b.ensureSize(320.0, 240.0);
        expect(a.x, equals(b.x));

        for (var i = 0; i < 40; i++) {
          a.step(0.1, speed: 1.0, wind: 0.8);
        }
        for (var i = 0; i < 40; i++) {
          a.step(0.1, speed: 1.0, wind: -0.8);
        }
        a.computeFrame(width: 320.0, height: 240.0, petalSize: 9.0);
        expect(a.renderSize[0], greaterThan(0.0));
        expect(
          a.basisFx[0] * a.basisFx[0] + a.basisFy[0] * a.basisFy[0],
          closeTo(1.0, 1e-9),
        );
        for (var i = 0; i < a.count; i++) {
          expect(a.x[i].isFinite, isTrue);
          expect(a.y[i].isFinite, isTrue);
          expect(a.x[i], inInclusiveRange(-18.0, 338.0));
          expect(a.y[i], inInclusiveRange(-18.0, 258.0));
        }

        a.reassignColors(2, 37);
        for (final idx in a.colorIndex) {
          expect(idx, inInclusiveRange(0, 1));
        }

        a.reset(count: 20, colorCount: 3, seed: 37);
        expect(a.x, equals(b.x));
        expect(
          EcPetalShape.values,
          containsAll([
            EcPetalShape.sakura,
            EcPetalShape.leaf,
            EcPetalShape.diamond,
          ]),
        );
      },
    );
  });

  group('EcSimRain', () {
    test(
      'spawns splashes, computes slant vector and splash radii, and resets',
      () {
        final withSplashes = EcSimRain(count: 40, seed: 109);
        withSplashes.ensureSize(300.0, 200.0);
        var spawnedSplash = false;
        for (var i = 0; i < 40; i++) {
          withSplashes.step(0.05, speed: 1.2, angle: 0.18, showSplashes: true);
          if (withSplashes.splashAge.any((age) => age < 1.0)) {
            spawnedSplash = true;
            break;
          }
        }
        expect(spawnedSplash, isTrue);
        withSplashes.computeFrame(width: 300.0, height: 200.0, angle: 0.18);
        expect(
          withSplashes.streakDx * withSplashes.streakDx +
              withSplashes.streakDy * withSplashes.streakDy,
          closeTo(1.0, 1e-9),
        );
        expect(EcSimRain.splashRadiusX(0.5), closeTo(7.5, 1e-9));
        expect(EcSimRain.splashRadiusY(0.5), closeTo(2.4, 1e-9));
        expect(EcSimRain.splashAlphaFactor(0.5), closeTo(0.5, 1e-9));

        final noSplashes = EcSimRain(count: 40, seed: 109);
        noSplashes.ensureSize(300.0, 200.0);
        for (var i = 0; i < 40; i++) {
          noSplashes.step(0.05, speed: 1.2, angle: 0.18, showSplashes: false);
        }
        expect(noSplashes.splashAge.every((age) => age >= 1.0), isTrue);

        final dup = EcSimRain(count: 40, seed: 109);
        dup.ensureSize(300.0, 200.0);
        withSplashes.reset(count: 40, seed: 109);
        expect(withSplashes.x, equals(dup.x));
        expect(withSplashes.splashAge.every((age) => age == 1.0), isTrue);
      },
    );
  });

  group('EcSimWarp', () {
    test(
      'decrements z, respawns stars, projects streaks, and is deterministic',
      () {
        final a = EcSimWarp(count: 32, colorCount: 3, seed: 131);
        final b = EcSimWarp(count: 32, colorCount: 3, seed: 131);
        expect(a.z, equals(b.z));

        for (var i = 0; i < a.count; i++) {
          expect(a.x[i].abs() >= 0.05 || a.y[i].abs() >= 0.05, isTrue);
        }

        // Force star 0 close to the near plane to guarantee a respawn.
        a.z[0] = 0.05;
        final prevZ1 = a.z[1];
        a.step(0.1, speed: 1.0);
        expect(a.z[0], equals(1.0));
        expect(a.x[0].abs() >= 0.05 || a.y[0].abs() >= 0.05, isTrue);
        if (prevZ1 - 0.055 > 0.04) {
          expect(a.z[1], closeTo(prevZ1 - 0.055, 1e-9));
        }

        a.computeFrame(width: 400.0, height: 300.0, streakLength: 1.0);
        expect(a.visible.any((v) => v == 1), isTrue);
        a.computeFrame(width: 0.0, height: 300.0, streakLength: 1.0);
        expect(a.visible.every((v) => v == 0), isTrue);

        a.reassignColors(4, 131);
        for (final idx in a.colorIndex) {
          expect(idx, inInclusiveRange(0, 3));
        }

        a.reset(count: 32, colorCount: 3, seed: 131);
        expect(a.z, equals(b.z));
      },
    );
  });
}
