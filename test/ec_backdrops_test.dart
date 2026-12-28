import 'package:flutter/widgets.dart';
import 'package:flutter_ec_backdrop/flutter_ec_backdrop.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {double width = 360, double height = 240}) =>
    Directionality(
      textDirection: .ltr,
      child: SizedBox(width: width, height: height, child: child),
    );

void main() {
  group('EcFlowFieldBackdrop', () {
    testWidgets('renders, animates, resizes, and handles empty colors', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.flowField()));
      expect(find.byType(EcFlowFieldBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 32));

      // Resize and update parameters
      await tester.pumpWidget(
        _wrap(
          const EcBackdrop.flowField(
            particleCount: 40,
            trailLength: 8,
            colors: [Color(0xFF38BDF8)],
          ),
          width: 500,
          height: 320,
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));

      // Empty colors should not throw
      await tester.pumpWidget(_wrap(const EcBackdrop.flowField(colors: [])));
      await tester.pump(const Duration(milliseconds: 16));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.flowField(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcFirefliesBackdrop', () {
    testWidgets('renders, animates, and handles dynamic updates', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.fireflies()));
      expect(find.byType(EcFirefliesBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(
        _wrap(
          const EcBackdrop.fireflies(
            count: 20,
            colors: [Color(0xFFFDE047)],
            glowScale: 3.0,
          ),
          width: 480,
          height: 300,
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
    });

    testWidgets('runs no active ticker when speed and pulseSpeed are zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const EcBackdrop.fireflies(speed: 0.0, pulseSpeed: 0.0)),
      );
      await tester.pumpAndSettle();
    });
  });

  group('EcPetalsBackdrop', () {
    testWidgets('supports all built-in petal shapes and animates', (
      tester,
    ) async {
      for (final shape in EcPetalShape.values) {
        await tester.pumpWidget(
          _wrap(EcBackdrop.petals(petalCount: 24, shape: shape, wind: -0.6)),
        );
        expect(find.byType(EcPetalsBackdrop), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 32));
      }
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.petals(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcPlexusBackdrop', () {
    testWidgets('renders spatial grid edges, animates, and resizes', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const EcBackdrop.plexus(nodeCount: 64, maxDistance: 100.0)),
      );
      expect(find.byType(EcPlexusBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 32));

      await tester.pumpWidget(
        _wrap(const EcBackdrop.plexus(nodeCount: 30), width: 480, height: 320),
      );
      await tester.pump(const Duration(milliseconds: 16));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.plexus(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcLowPolyBackdrop', () {
    testWidgets('renders drawVertices triangular mesh and animates', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.lowPoly()));
      expect(find.byType(EcLowPolyBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 32));

      await tester.pumpWidget(
        _wrap(
          const EcBackdrop.lowPoly(
            colors: [Color(0xFF1E3A8A)],
            cellSize: 48.0,
            jitter: 0.3,
          ),
          width: 440,
          height: 280,
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.lowPoly(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcLissajousBackdrop', () {
    testWidgets('renders analytical ribbons and animates', (tester) async {
      await tester.pumpWidget(
        _wrap(const EcBackdrop.lissajous(ribbonCount: 5, freqX: 4, freqY: 3)),
      );
      expect(find.byType(EcLissajousBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.lissajous(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcGameOfLifeBackdrop', () {
    testWidgets('steps cellular automaton generations and fades trails', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const EcBackdrop.gameOfLife(cellSize: 16.0, stepRate: 12.0)),
      );
      expect(find.byType(EcGameOfLifeBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      // Zero borderRadius path + resize
      await tester.pumpWidget(
        _wrap(
          const EcBackdrop.gameOfLife(cellSize: 20.0, borderRadius: 0.0),
          width: 420,
          height: 260,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('runs no active ticker when stepRate is zero', (tester) async {
      await tester.pumpWidget(
        _wrap(const EcBackdrop.gameOfLife(stepRate: 0.0)),
      );
      await tester.pumpAndSettle();
    });
  });

  group('EcMetaballsBackdrop', () {
    testWidgets('renders both filled and outline Marching Squares modes', (
      tester,
    ) async {
      for (final filled in [true, false]) {
        await tester.pumpWidget(
          _wrap(
            EcBackdrop.metaballs(
              ballCount: 6,
              filled: filled,
              resolution: 20.0,
            ),
          ),
        );
        expect(find.byType(EcMetaballsBackdrop), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 32));
      }

      // Single color mode
      await tester.pumpWidget(
        _wrap(const EcBackdrop.metaballs(colors: [Color(0x9938BDF8)])),
      );
      await tester.pump(const Duration(milliseconds: 16));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.metaballs(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcCausticsBackdrop', () {
    testWidgets('renders Voronoi caustics mesh and animates', (tester) async {
      await tester.pumpWidget(
        _wrap(const EcBackdrop.caustics(cellCount: 16, resolution: 24.0)),
      );
      expect(find.byType(EcCausticsBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 32));

      await tester.pumpWidget(
        _wrap(
          const EcBackdrop.caustics(cellCount: 12, intensity: 1.3),
          width: 460,
          height: 280,
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.caustics(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcTopographicBackdrop', () {
    testWidgets('renders multi-level contours and animates', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.topographic()));
      expect(find.byType(EcTopographicBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.topographic(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcBokehBackdrop', () {
    testWidgets('supports circle and hexagon bokeh shapes', (tester) async {
      for (final shape in EcBokehShape.values) {
        await tester.pumpWidget(
          _wrap(EcBackdrop.bokeh(count: 16, shape: shape)),
        );
        expect(find.byType(EcBokehBackdrop), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 32));
      }
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.bokeh(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcHalftoneBackdrop', () {
    testWidgets('renders pulsing halftone dot wave', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.halftone()));
      expect(find.byType(EcHalftoneBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 40));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.halftone(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcRainBackdrop', () {
    testWidgets('renders rain streaks and splashes', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.rain(dropCount: 60)));
      expect(find.byType(EcRainBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.rain(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcLightningBackdrop', () {
    testWidgets('renders branching lightning strikes and decays', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const EcBackdrop.lightning(boltCount: 2, frequency: 2.0)),
      );
      expect(find.byType(EcLightningBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.lightning(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcRadarBackdrop', () {
    testWidgets('renders rotating sweep and phosphor blips', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.radar()));
      expect(find.byType(EcRadarBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 80));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.radar(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcWarpBackdrop', () {
    testWidgets('renders 3D hyperspace star streaks', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.warp(starCount: 80)));
      expect(find.byType(EcWarpBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.warp(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcDnaHelixBackdrop', () {
    testWidgets('supports both vertical and horizontal axes', (tester) async {
      for (final axis in Axis.values) {
        await tester.pumpWidget(_wrap(EcBackdrop.dnaHelix(axis: axis)));
        expect(find.byType(EcDnaHelixBackdrop), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 40));
      }
    });

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.dnaHelix(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });
}
