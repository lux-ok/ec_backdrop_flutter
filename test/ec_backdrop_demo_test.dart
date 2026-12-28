import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_ec_backdrop/demo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child, {double width = 600, double height = 420}) =>
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, height: height, child: child),
        ),
      ),
    );

void main() {
  group('EcBackdropDemoFrame and controls', () {
    testWidgets(
      'starts collapsed, toggles icon, updates hover opacity, and switches surface',
      (tester) async {
        await tester.pumpWidget(_host(const EcSnowDemo()));
        expect(find.byIcon(Icons.settings_rounded), findsOneWidget);
        expect(find.byIcon(Icons.close_rounded), findsNothing);
        expect(find.byType(SelectionArea), findsNothing);

        // Resting opacity on toggle button is 0.50.
        final toggleFinder = find.byIcon(Icons.settings_rounded);
        final restingOpacity = tester.widget<AnimatedOpacity>(
          find
              .ancestor(
                of: toggleFinder,
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        );
        expect(restingOpacity.opacity, 0.50);

        // Hover raises opacity to 0.75, exit restores 0.50.
        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await tester.pump();
        await gesture.moveTo(tester.getCenter(toggleFinder));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        final hoveredOpacity = tester.widget<AnimatedOpacity>(
          find
              .ancestor(
                of: toggleFinder,
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        );
        expect(hoveredOpacity.opacity, 0.75);

        await gesture.moveTo(const Offset(10, 10));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        final exitOpacity = tester.widget<AnimatedOpacity>(
          find
              .ancestor(
                of: toggleFinder,
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        );
        expect(exitOpacity.opacity, 0.50);

        // Open floating settings panel.
        await tester.tap(toggleFinder);
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byTooltip('Open settings'), findsNothing);
        expect(find.byTooltip('Close settings'), findsOneWidget);
        expect(find.byType(SelectionArea), findsOneWidget);
        expect(find.text('const EcBackdrop.snow()'), findsOneWidget);
        expect(find.byType(EcBackdropControllerBar), findsOneWidget);

        // Switch preview surfaces.
        await tester.tap(find.byTooltip('Surface: light'));
        await tester.pump(const Duration(milliseconds: 16));
        await tester.tap(find.byTooltip('Surface: pattern'));
        await tester.pump(const Duration(milliseconds: 16));
        await tester.tap(find.byTooltip('Surface: dark'));
        await tester.pump(const Duration(milliseconds: 16));

        // Exercise controller bar buttons.
        await tester.tap(find.byTooltip('Pause'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('paused'), findsOneWidget);

        await tester.tap(find.byTooltip('Stop'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('stopped'), findsOneWidget);

        await tester.tap(find.byTooltip('Start'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('running'), findsOneWidget);

        await tester.tap(find.byTooltip('Restart'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('running'), findsOneWidget);

        // Pause so we can safely inspect slider + reset cleanly.
        await tester.tap(find.byTooltip('Pause'));
        await tester.pumpAndSettle();

        // Drag the first slider (flakeCount) to verify live code update.
        final firstSlider = find.byType(Slider).first;
        await tester.drag(firstSlider, const Offset(40, 0));
        await tester.pump(const Duration(milliseconds: 32));
        expect(find.text('const EcBackdrop.snow()'), findsNothing);

        // Reset restores default code snippet.
        await tester.tap(find.byTooltip('Reset defaults'));
        await tester.pump(const Duration(milliseconds: 32));
        expect(find.text('const EcBackdrop.snow()'), findsOneWidget);

        // Close panel.
        await tester.tap(find.byTooltip('Close settings'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Open settings'), findsOneWidget);
        expect(find.byType(SelectionArea), findsNothing);
      },
    );

    testWidgets(
      'debounced mesh slider settles cleanly without pending timers',
      (tester) async {
        await tester.pumpWidget(
          _host(const EcCausticsDemo(initialExpanded: true)),
        );
        await tester.pump(const Duration(milliseconds: 16));

        // Second slider in EcCausticsSettings is `resolution` (debounced 80ms).
        final resolutionSlider = find.byType(Slider).at(1);
        await tester.ensureVisible(resolutionSlider);
        await tester.drag(resolutionSlider, const Offset(30, 0));
        await tester.pump(const Duration(milliseconds: 40));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.textContaining('resolution:'), findsOneWidget);
      },
    );
  });

  group('All 28 demo widgets smoke and overflow matrix', () {
    final demos = <(String, Widget)>[
      ('aurora', const EcAuroraDemo()),
      ('birds', const EcBirdsDemo()),
      ('blur', const EcBlurDemo()),
      ('bokeh', const EcBokehDemo()),
      ('caustics', const EcCausticsDemo()),
      ('dnaHelix', const EcDnaHelixDemo()),
      ('fireflies', const EcFirefliesDemo()),
      ('flowField', const EcFlowFieldDemo()),
      ('gameOfLife', const EcGameOfLifeDemo()),
      ('grid', const EcGridDemo()),
      ('halftone', const EcHalftoneDemo()),
      ('lightning', const EcLightningDemo()),
      ('lissajous', const EcLissajousDemo()),
      ('lowPoly', const EcLowPolyDemo()),
      ('matrixRain', const EcMatrixRainDemo()),
      ('metaballs', const EcMetaballsDemo()),
      ('petals', const EcPetalsDemo()),
      ('plexus', const EcPlexusDemo()),
      ('radar', const EcRadarDemo()),
      ('rain', const EcRainDemo()),
      ('ripple', const EcRippleDemo()),
      ('snow', const EcSnowDemo()),
      ('starfield', const EcStarfieldDemo()),
      ('topographic', const EcTopographicDemo()),
      ('tvNoise', const EcTvNoiseDemo()),
      ('vignette', const EcVignetteDemo()),
      ('warp', const EcWarpDemo()),
      ('wave', const EcWaveDemo()),
    ];

    testWidgets('all 28 demos open, display default code, and close cleanly', (
      tester,
    ) async {
      expect(demos.length, 28);
      for (final (name, demo) in demos) {
        await tester.pumpWidget(
          _host(KeyedSubtree(key: ValueKey(name), child: demo)),
        );
        await tester.pump(const Duration(milliseconds: 16));

        await tester.tap(find.byTooltip('Open settings'));
        await tester.pump(const Duration(milliseconds: 16));

        expect(
          find.text('const EcBackdrop.$name()'),
          findsOneWidget,
          reason: '$name demo should display default code snippet',
        );

        await tester.tap(find.byTooltip('Close settings'));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('heavy demos fit narrow 360x340 viewport without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const EcBirdsDemo(initialExpanded: true),
          width: 360,
          height: 340,
        ),
      );
      await tester.pump(const Duration(milliseconds: 32));

      await tester.pumpWidget(
        _host(
          const EcMetaballsDemo(initialExpanded: true),
          width: 360,
          height: 340,
        ),
      );
      await tester.pump(const Duration(milliseconds: 32));
    });
  });
}
