import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ec_backdrop_flutter/ec_backdrop_flutter.dart';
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

    testWidgets(
      'autoReseed false stays dead while autoReseed true revives board with gliders',
      (tester) async {
        Future<int> countVisiblePixels(WidgetTester t) async {
          final renderPaint = t.renderObject<RenderCustomPaint>(
            find.byType(CustomPaint),
          );
          final size = renderPaint.size;
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          renderPaint.painter!.paint(canvas, size);
          final picture = recorder.endRecording();
          final image = picture.toImageSync(
            size.width.toInt(),
            size.height.toInt(),
          );
          picture.dispose();
          final data = await t.runAsync(
            () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
          );
          image.dispose();
          final bytes = data!.buffer.asUint8List();
          var visible = 0;
          for (var i = 3; i < bytes.length; i += 4) {
            if (bytes[i] > 0) visible++;
          }
          return visible;
        }

        // Pure B3/S23 at high density dies off quickly and stays empty.
        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.gameOfLife(
              key: ValueKey('pure'),
              cellSize: 16.0,
              density: 0.92,
              stepRate: 10.0,
              autoReseed: false,
            ),
          ),
        );
        for (var i = 0; i < 50; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(await countVisiblePixels(tester), 0);

        // Toggle autoReseed dynamically via didUpdateWidget.
        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.gameOfLife(
              key: ValueKey('pure'),
              cellSize: 16.0,
              density: 0.92,
              stepRate: 10.0,
              autoReseed: true,
            ),
          ),
        );
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(await countVisiblePixels(tester), greaterThan(0));

        // Fresh mount with autoReseed true revives after overpopulation die-off.
        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.gameOfLife(
              key: ValueKey('reseed'),
              cellSize: 16.0,
              density: 0.92,
              stepRate: 10.0,
              autoReseed: true,
            ),
          ),
        );
        for (var i = 0; i < 50; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(await countVisiblePixels(tester), greaterThan(0));
      },
    );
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

  group('EcTvNoiseBackdrop', () {
    testWidgets(
      'renders isolated noise, animates, updates parameters, and resizes',
      (tester) async {
        await tester.pumpWidget(_wrap(const EcBackdrop.tvNoise()));
        expect(find.byType(EcTvNoiseBackdrop), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(EcTvNoiseBackdrop),
            matching: find.byType(RepaintBoundary),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EcTvNoiseBackdrop),
            matching: find.byType(ClipRect),
          ),
          findsOneWidget,
        );

        await tester.pump(const Duration(milliseconds: 60));
        await tester.pump(const Duration(milliseconds: 60));
        await tester.pump(const Duration(milliseconds: 60));

        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.tvNoise(
              fps: 30.0,
              density: 0.5,
              pointSize: 2.0,
              showScanlines: false,
            ),
            width: 480,
            height: 300,
          ),
        );
        await tester.pump(const Duration(milliseconds: 40));
      },
    );

    testWidgets('stops ticker when fps is zero and restarts cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.tvNoise(fps: 0.0)));
      await tester.pumpAndSettle();

      await tester.pumpWidget(_wrap(const EcBackdrop.tvNoise(fps: 20.0)));
      await tester.pump(const Duration(milliseconds: 60));

      await tester.pumpWidget(_wrap(const EcBackdrop.tvNoise(fps: 0.0)));
      await tester.pumpAndSettle();

      await tester.pumpWidget(_wrap(const EcBackdrop.tvNoise(fps: 30.0)));
      await tester.pump(const Duration(milliseconds: 40));
    });
  });

  group('EcAuroraBackdrop', () {
    testWidgets(
      'renders isolated gradient orbs, animates, resizes, and handles edge cases',
      (tester) async {
        await tester.pumpWidget(_wrap(const EcBackdrop.aurora()));
        expect(find.byType(EcAuroraBackdrop), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(EcAuroraBackdrop),
            matching: find.byType(RepaintBoundary),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EcAuroraBackdrop),
            matching: find.byType(ClipRect),
          ),
          findsOneWidget,
        );

        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 40));

        // Crisp disc mode (blurSigma: 0.0) + resize
        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.aurora(
              colors: [Color(0xFFF97316), Color(0xFFEC4899)],
              opacity: 0.5,
              blurSigma: 0.0,
            ),
            width: 480,
            height: 320,
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));

        // Zero opacity and empty colors should not throw
        await tester.pumpWidget(_wrap(const EcBackdrop.aurora(opacity: 0.0)));
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pumpWidget(_wrap(const EcBackdrop.aurora(colors: [])));
        await tester.pump(const Duration(milliseconds: 16));
      },
    );

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.aurora(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcSnowBackdrop', () {
    testWidgets(
      'renders isolated snowflakes, animates, updates parameters, and resizes',
      (tester) async {
        await tester.pumpWidget(_wrap(const EcBackdrop.snow()));
        expect(find.byType(EcSnowBackdrop), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(EcSnowBackdrop),
            matching: find.byType(RepaintBoundary),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EcSnowBackdrop),
            matching: find.byType(ClipRect),
          ),
          findsOneWidget,
        );

        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 40));

        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.snow(
              flakeCount: 120,
              wind: -0.6,
              maxRadius: 4.0,
              seed: 99,
            ),
            width: 500,
            height: 320,
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
      },
    );

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.snow(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcStarfieldBackdrop', () {
    testWidgets(
      'renders isolated stars, supports glint toggle and independent speeds',
      (tester) async {
        await tester.pumpWidget(
          _wrap(const EcBackdrop.starfield(showGlint: true)),
        );
        expect(find.byType(EcStarfieldBackdrop), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(EcStarfieldBackdrop),
            matching: find.byType(RepaintBoundary),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EcStarfieldBackdrop),
            matching: find.byType(ClipRect),
          ),
          findsOneWidget,
        );

        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 40));

        // Twinkle-only mode
        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.starfield(
              speed: 0.0,
              twinkleSpeed: 1.4,
              showGlint: false,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 32));

        // Drift-only mode + parameter update + resize
        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.starfield(
              starCount: 120,
              speed: 0.5,
              twinkleSpeed: 0.0,
              seed: 77,
            ),
            width: 480,
            height: 300,
          ),
        );
        await tester.pump(const Duration(milliseconds: 32));
      },
    );

    testWidgets('runs no active ticker when speed and twinkleSpeed are zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const EcBackdrop.starfield(speed: 0.0, twinkleSpeed: 0.0)),
      );
      await tester.pumpAndSettle();
    });
  });

  group('EcWaveBackdrop', () {
    testWidgets(
      'renders isolated waves, animates, updates parameters, and handles empty colors',
      (tester) async {
        await tester.pumpWidget(_wrap(const EcBackdrop.wave()));
        expect(find.byType(EcWaveBackdrop), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(EcWaveBackdrop),
            matching: find.byType(RepaintBoundary),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EcWaveBackdrop),
            matching: find.byType(ClipRect),
          ),
          findsOneWidget,
        );

        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 40));

        // Single-color update + resize
        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.wave(
              colors: [Color(0x520EA5E9)],
              amplitude: 36.0,
              heightFactor: 0.6,
              frequency: 2.0,
            ),
            width: 500,
            height: 320,
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));

        // Empty colors should not throw
        await tester.pumpWidget(_wrap(const EcBackdrop.wave(colors: [])));
        await tester.pump(const Duration(milliseconds: 16));
      },
    );

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.wave(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcMatrixRainBackdrop', () {
    testWidgets(
      'renders isolated matrix rain, animates, updates parameters, and resizes',
      (tester) async {
        await tester.pumpWidget(_wrap(const EcBackdrop.matrixRain()));
        expect(find.byType(EcMatrixRainBackdrop), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(EcMatrixRainBackdrop),
            matching: find.byType(RepaintBoundary),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EcMatrixRainBackdrop),
            matching: find.byType(ClipRect),
          ),
          findsOneWidget,
        );

        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 40));

        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.matrixRain(
              columnCount: 40,
              opacity: 0.5,
              strokeWidth: 2.5,
              seed: 21,
            ),
            width: 480,
            height: 300,
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));

        // Zero opacity should paint cleanly
        await tester.pumpWidget(
          _wrap(const EcBackdrop.matrixRain(opacity: 0.0)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      },
    );

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.matrixRain(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcRippleBackdrop', () {
    testWidgets(
      'renders isolated ripples, supports fill mode and directional center',
      (tester) async {
        await tester.pumpWidget(_wrap(const EcBackdrop.ripple(fill: false)));
        expect(find.byType(EcRippleBackdrop), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(EcRippleBackdrop),
            matching: find.byType(RepaintBoundary),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EcRippleBackdrop),
            matching: find.byType(ClipRect),
          ),
          findsOneWidget,
        );

        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 40));

        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.ripple(
              center: AlignmentDirectional.topStart,
              ringCount: 6,
              strokeWidth: 2.5,
              fill: true,
            ),
            width: 480,
            height: 320,
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
      },
    );

    testWidgets('runs no active ticker when speed is zero', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.ripple(speed: 0.0)));
      await tester.pumpAndSettle();
    });
  });

  group('EcGridBackdrop', () {
    testWidgets('supports all grid patterns, resizes, and settles cleanly', (
      tester,
    ) async {
      for (final pattern in EcGridPattern.values) {
        await tester.pumpWidget(
          _wrap(
            EcBackdrop.grid(
              pattern: pattern,
              spacing: 20.0,
              dotRadius: 2.0,
              crossSize: 6.0,
            ),
          ),
        );
        expect(find.byType(EcGridBackdrop), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(EcGridBackdrop),
            matching: find.byType(RepaintBoundary),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(EcGridBackdrop),
            matching: find.byType(ClipRect),
          ),
          findsOneWidget,
        );
        await tester.pumpAndSettle();
      }

      // Resize and update spacing
      await tester.pumpWidget(
        _wrap(
          const EcBackdrop.grid(pattern: .dots, spacing: 32.0, dotRadius: 1.8),
          width: 500,
          height: 320,
        ),
      );
      await tester.pumpAndSettle();
    });
  });

  group('EcBlurBackdrop', () {
    testWidgets('renders default and tinted frosted blur', (tester) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.blur()));
      expect(find.byType(EcBlurBackdrop), findsOneWidget);
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _wrap(
          const EcBackdrop.blur(
            sigmaX: 12.0,
            sigmaY: 8.0,
            color: Color(0x330F172A),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });
  });

  group('EcVignetteBackdrop', () {
    testWidgets('renders default and directional vignette stops', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const EcBackdrop.vignette()));
      expect(find.byType(EcVignetteBackdrop), findsOneWidget);
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _wrap(
          const EcBackdrop.vignette(
            color: Color(0x881E1B4B),
            center: AlignmentDirectional.topStart,
            radius: 1.25,
            innerStop: 0.2,
            outerStop: 0.95,
          ),
        ),
      );
      await tester.pumpAndSettle();
    });
  });

  group('Backdrop hit-test passthrough', () {
    testWidgets(
      'static and animated backdrops allow taps through to underlying Stack siblings',
      (tester) async {
        final backdrops = <String, Widget>{
          'blur (untinted)': const EcBackdrop.blur(),
          'blur (tinted)': const EcBackdrop.blur(color: Color(0x330F172A)),
          'grid': const EcBackdrop.grid(),
          'vignette': const EcBackdrop.vignette(),
          'aurora': const EcBackdrop.aurora(speed: 0.0),
          'snow': const EcBackdrop.snow(speed: 0.0),
        };

        for (final entry in backdrops.entries) {
          var taps = 0;
          await tester.pumpWidget(
            _wrap(
              Stack(
                fit: .expand,
                children: [
                  GestureDetector(
                    behavior: .opaque,
                    onTap: () => taps++,
                    child: const SizedBox.expand(),
                  ),
                  entry.value,
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();

          await tester.tapAt(tester.getCenter(find.byType(Stack)));
          await tester.pump();
          expect(
            taps,
            1,
            reason: '${entry.key} must not block underlying hit-tests',
          );
        }
      },
    );
  });
}
