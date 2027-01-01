// ec_math_test.dart

import 'dart:typed_data';

import 'package:flutter/animation.dart';
import 'package:flutter_ec_backdrop/src/core/ec_backdrop_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ec_math_common', () {
    test('ecMathLerp and ecMathClamp handle endpoints and bounds', () {
      expect(ecMathLerp(10.0, 20.0, 0.0), 10.0);
      expect(ecMathLerp(10.0, 20.0, 0.25), 12.5);
      expect(ecMathLerp(10.0, 20.0, 1.0), 20.0);
      expect(ecMathLerp(10.0, 20.0, -0.5), 5.0);

      expect(ecMathClamp(-2.0, 0.0, 1.0), 0.0);
      expect(ecMathClamp(0.4, 0.0, 1.0), 0.4);
      expect(ecMathClamp(3.0, 0.0, 1.0), 1.0);
    });

    test(
      'ecMathSmoothstep and ecMathQuinticSmoothstep clamp and stay monotonic',
      () {
        expect(ecMathSmoothstep(-1.0), 0.0);
        expect(ecMathSmoothstep(0.0), 0.0);
        expect(ecMathSmoothstep(0.5), 0.5);
        expect(ecMathSmoothstep(1.0), 1.0);
        expect(ecMathSmoothstep(2.0), 1.0);

        expect(ecMathQuinticSmoothstep(-1.0), 0.0);
        expect(ecMathQuinticSmoothstep(0.0), 0.0);
        expect(ecMathQuinticSmoothstep(0.5), 0.5);
        expect(ecMathQuinticSmoothstep(1.0), 1.0);
        expect(ecMathQuinticSmoothstep(2.0), 1.0);

        expect(ecMathQuinticSmoothstep(0.25), lessThan(ecMathSmoothstep(0.25)));
        expect(
          ecMathQuinticSmoothstep(0.75),
          greaterThan(ecMathSmoothstep(0.75)),
        );
      },
    );

    test('ecMathEaseOut matches Flutter Curves.easeOut within Flutter cubic tolerance', () {
      expect(ecMathEaseOut(-0.2), 0.0);
      expect(ecMathEaseOut(0.0), 0.0);
      expect(ecMathEaseOut(1.0), 1.0);
      expect(ecMathEaseOut(1.5), 1.0);

      var prev = 0.0;
      for (var i = 1; i < 20; i++) {
        final t = i / 20.0;
        final curr = ecMathEaseOut(t);
        expect(curr, greaterThan(prev), reason: 'Not monotonic at t=$t');
        prev = curr;
        expect(
          curr,
          closeTo(Curves.easeOut.transform(t), 2e-3),
          reason: 'Mismatch at t=$t',
        );
      }
    });
  });

  group('ec_math_noise', () {
    test('ecMathHash2D is deterministic and in [0, 1] for positive and negative coords', () {
      for (final (x, y) in const [
        (0, 0),
        (1, 2),
        (-13, 47),
        (1024, -2048),
        (-99999, -88888),
      ]) {
        final v1 = ecMathHash2D(x, y);
        final v2 = ecMathHash2D(x, y);
        expect(v1, equals(v2));
        expect(v1, inInclusiveRange(0.0, 1.0));
      }
    });

    test('ecMathValueNoise2D is continuous and bounded in [0, 1]', () {
      for (var y = -2.0; y <= 2.0; y += 0.25) {
        for (var x = -2.0; x <= 2.0; x += 0.25) {
          final v = ecMathValueNoise2D(x, y);
          expect(v, inInclusiveRange(0.0, 1.0));
        }
      }
      final a = ecMathValueNoise2D(1.5, 2.5);
      final b = ecMathValueNoise2D(1.501, 2.501);
      expect((a - b).abs(), lessThan(0.01));
    });

    test('ecMathFbm2D handles zero octaves and stays in [0, 1]', () {
      expect(ecMathFbm2D(1.2, 3.4, octaves: 0), 0.0);
      final v = ecMathFbm2D(1.2, 3.4, octaves: 4, lacunarity: 2.1, gain: 0.45);
      expect(v, inInclusiveRange(0.0, 1.0));
      expect(
        ecMathFbm2D(1.2, 3.4, octaves: 4, lacunarity: 2.1, gain: 0.45),
        equals(v),
      );
    });
  });

  group('EcMathSpatialHashGrid', () {
    test(
      'reuses buffers until capacity grows and clamps out-of-bounds points',
      () {
        final grid = EcMathSpatialHashGrid();
        final xs = Float64List.fromList([-20.0, 10.0, 150.0, 999.0]);
        final ys = Float64List.fromList([-10.0, 12.0, 95.0, 500.0]);

        grid.rebuild(
          width: 100.0,
          height: 100.0,
          cellSize: 50.0,
          xs: xs,
          ys: ys,
          count: 4,
        );
        expect(grid.cols, 2);
        expect(grid.rows, 2);
        expect(grid.totalCells, 4);
        final headRef = grid.cellHead;
        final nextRef = grid.nextItem;

        // Same or smaller dimensions must reuse backing buffers.
        grid.rebuild(
          width: 80.0,
          height: 80.0,
          cellSize: 50.0,
          xs: xs,
          ys: ys,
          count: 4,
        );
        expect(identical(grid.cellHead, headRef), isTrue);
        expect(identical(grid.nextItem, nextRef), isTrue);

        // Larger grid grows cellHead.
        grid.rebuild(
          width: 200.0,
          height: 200.0,
          cellSize: 50.0,
          xs: xs,
          ys: ys,
          count: 4,
        );
        expect(grid.totalCells, 16);
        expect(grid.cellHead.length, greaterThanOrEqualTo(16));
        expect(grid.cellX(-5.0), 0);
        expect(grid.cellX(999.0), 3);
        expect(grid.cellY(-5.0), 0);
        expect(grid.cellY(999.0), 3);
      },
    );

    test('forEachNeighbor supports non-wrap and wrap without duplicates on small grids', () {
      final grid = EcMathSpatialHashGrid();
      final xs = Float64List.fromList([5.0, 195.0, 100.0, 195.0]);
      final ys = Float64List.fromList([5.0, 5.0, 100.0, 195.0]);

      // 4x4 grid (cellSize 50 over 200x200).
      grid.rebuild(
        width: 200.0,
        height: 200.0,
        cellSize: 50.0,
        xs: xs,
        ys: ys,
        count: 4,
      );

      final nonWrap = <int>[];
      grid.forEachNeighbor(5.0, 5.0, nonWrap.add, wrap: false);
      expect(nonWrap.toSet(), {0});

      final wrapped = <int>[];
      grid.forEachNeighbor(5.0, 5.0, wrapped.add, wrap: true);
      expect(wrapped.length, wrapped.toSet().length);
      expect(wrapped.toSet(), {0, 1, 3});

      // Small 2x1 wrapped grid must visit each item at most once.
      grid.rebuild(
        width: 100.0,
        height: 40.0,
        cellSize: 50.0,
        xs: Float64List.fromList([10.0, 80.0]),
        ys: Float64List.fromList([20.0, 20.0]),
        count: 2,
      );
      expect(grid.cols, 2);
      expect(grid.rows, 1);

      final smallWrapped = <int>[];
      grid.forEachNeighbor(10.0, 20.0, smallWrapped.add, wrap: true);
      expect(smallWrapped.length, 2);
      expect(smallWrapped.toSet(), {0, 1});
    });
  });

  group('ec_math_marching_squares', () {
    test(
      'ecMathIsoInterpolate handles normal crossing and degenerate denominator',
      () {
        expect(
          ecMathIsoInterpolate(0.0, 10.0, 0.0, 2.0, 0.5),
          closeTo(2.5, 1e-9),
        );
        expect(
          ecMathIsoInterpolate(0.0, 10.0, 1.0, 1.0, 0.5),
          closeTo(5.0, 1e-9),
        );
        expect(ecMathIsoInterpolate(0.0, 10.0, 0.0, 1.0, 5.0), 10.0);
      },
    );

    test('ecMathMarchingCellSegments handles empty, full, single corner, and saddle', () {
      final ox = Float64List(4);
      final oy = Float64List(4);

      expect(
        ecMathMarchingCellSegments(
          x0: 0,
          y0: 0,
          x1: 10,
          y1: 10,
          v00: 0,
          v10: 0,
          v11: 0,
          v01: 0,
          threshold: 0.5,
          outX: ox,
          outY: oy,
        ),
        0,
      );
      expect(
        ecMathMarchingCellSegments(
          x0: 0,
          y0: 0,
          x1: 10,
          y1: 10,
          v00: 1,
          v10: 1,
          v11: 1,
          v01: 1,
          threshold: 0.5,
          outX: ox,
          outY: oy,
        ),
        0,
      );

      final single = ecMathMarchingCellSegments(
        x0: 0,
        y0: 0,
        x1: 10,
        y1: 10,
        v00: 1,
        v10: 0,
        v11: 0,
        v01: 0,
        threshold: 0.5,
        outX: ox,
        outY: oy,
      );
      expect(single, 2);
      expect((ox[0], oy[0]), (5.0, 0.0));
      expect((ox[1], oy[1]), (0.0, 5.0));

      // Saddle case: diagonal corners above threshold yield 4 vertices.
      final saddle = ecMathMarchingCellSegments(
        x0: 0,
        y0: 0,
        x1: 10,
        y1: 10,
        v00: 1,
        v10: 0,
        v11: 1,
        v01: 0,
        threshold: 0.5,
        outX: ox,
        outY: oy,
      );
      expect(saddle, 4);
    });

    test('ecMathMarchingCellPolygon handles empty, full, triangle, quad, and pentagon', () {
      final ox = Float64List(8);
      final oy = Float64List(8);

      expect(
        ecMathMarchingCellPolygon(
          x0: 0,
          y0: 0,
          x1: 10,
          y1: 10,
          v00: 0,
          v10: 0,
          v11: 0,
          v01: 0,
          threshold: 0.5,
          outX: ox,
          outY: oy,
        ),
        0,
      );

      final full = ecMathMarchingCellPolygon(
        x0: 0,
        y0: 0,
        x1: 10,
        y1: 10,
        v00: 1,
        v10: 1,
        v11: 1,
        v01: 1,
        threshold: 0.5,
        outX: ox,
        outY: oy,
      );
      expect(full, 4);
      expect((ox[0], oy[0]), (0.0, 0.0));
      expect((ox[2], oy[2]), (10.0, 10.0));

      // 1 inside corner -> triangle (3 vertices).
      expect(
        ecMathMarchingCellPolygon(
          x0: 0,
          y0: 0,
          x1: 10,
          y1: 10,
          v00: 1,
          v10: 0,
          v11: 0,
          v01: 0,
          threshold: 0.5,
          outX: ox,
          outY: oy,
        ),
        3,
      );

      // 2 adjacent inside corners -> quad (4 vertices).
      expect(
        ecMathMarchingCellPolygon(
          x0: 0,
          y0: 0,
          x1: 10,
          y1: 10,
          v00: 1,
          v10: 1,
          v11: 0,
          v01: 0,
          threshold: 0.5,
          outX: ox,
          outY: oy,
        ),
        4,
      );

      // 3 inside corners -> pentagon (5 vertices).
      expect(
        ecMathMarchingCellPolygon(
          x0: 0,
          y0: 0,
          x1: 10,
          y1: 10,
          v00: 1,
          v10: 1,
          v11: 1,
          v01: 0,
          threshold: 0.5,
          outX: ox,
          outY: oy,
        ),
        5,
      );
    });
  });
}
