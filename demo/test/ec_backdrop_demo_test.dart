import 'dart:ui' show PointerDeviceKind;

import 'package:ec_backdrop_flutter/ec_backdrop_flutter.dart';
import 'package:ec_backdrop_flutter_demo/widgets.dart';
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
      'uses EcBackdropBox/Container, supports Day/Night, independent pattern, ColorScheme palette, tap counter, and settings',
      (tester) async {
        await tester.pumpWidget(_host(const EcSnowDemo()));
        expect(find.byType(EcBackdropBox), findsOneWidget);
        expect(find.byType(EcBackdropContainer), findsWidgets);
        expect(find.byTooltip('Open settings'), findsOneWidget);
        expect(find.byTooltip('Close settings'), findsNothing);
        expect(find.byType(SelectionArea), findsNothing);

        // Toggle button is 48x48 for mobile touch targets.
        final toggleFinder = find.byTooltip('Open settings');
        expect(tester.getSize(toggleFinder), const Size(48, 48));

        // Top-left tap counter starts at 0.
        final counterFinder = find.byTooltip('Background taps (tap to reset)');
        expect(counterFinder, findsOneWidget);
        expect(
          find.descendant(of: counterFinder, matching: find.text('0')),
          findsOneWidget,
        );

        // Top-right controls are 40x40 and reachable while collapsed.
        final brightnessFinder = find.byTooltip('Brightness: dark');
        final patternOffFinder = find.byTooltip('Background pattern: off');
        final paletteFinder = find.byTooltip('Background color');
        expect(tester.getSize(brightnessFinder), const Size(40, 40));
        expect(tester.getSize(patternOffFinder), const Size(40, 40));
        expect(tester.getSize(paletteFinder), const Size(40, 40));

        // Controller bar sits beneath the top bar while collapsed.
        expect(find.byType(EcBackdropControllerBar), findsOneWidget);
        expect(tester.getSize(find.byTooltip('Pause')), const Size(40, 40));
        expect(tester.getSize(find.byTooltip('Stop')), const Size(40, 40));
        expect(tester.getSize(find.byTooltip('Restart')), const Size(40, 40));
        expect(find.byType(EcBackdropStatusIndicator), findsOneWidget);
        expect(
          tester.getTopLeft(find.byType(EcBackdropControllerBar)).dy,
          greaterThan(tester.getBottomLeft(brightnessFinder).dy),
        );

        // Resting opacity on toggle button is 0.50.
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

        // Tapping canvas through animated EcSnowBackdrop increments counter.
        await tester.tapAt(tester.getCenter(find.byType(EcBackdropBox)));
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          find.descendant(of: counterFinder, matching: find.text('1')),
          findsOneWidget,
        );

        // Tapping the counter resets it back to 0.
        await tester.tap(counterFinder);
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          find.descendant(of: counterFinder, matching: find.text('0')),
          findsOneWidget,
        );

        // Exercise controller bar buttons while bottom settings box is collapsed.
        await tester.tap(find.byTooltip('Pause'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('paused'), findsOneWidget);
        expect(find.byTooltip('Resume'), findsOneWidget);
        expect(
          tester
              .widget<IconButton>(
                find.ancestor(
                  of: find.byIcon(Icons.stop_rounded),
                  matching: find.byType(IconButton),
                ),
              )
              .onPressed,
          isNotNull,
        );

        await tester.tap(find.byTooltip('Stop'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('stopped'), findsOneWidget);
        expect(find.byTooltip('Play'), findsOneWidget);
        expect(
          tester
              .widget<IconButton>(
                find.ancestor(
                  of: find.byIcon(Icons.stop_rounded),
                  matching: find.byType(IconButton),
                ),
              )
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<IconButton>(
                find.ancestor(
                  of: find.byIcon(Icons.replay_rounded),
                  matching: find.byType(IconButton),
                ),
              )
              .onPressed,
          isNull,
        );

        await tester.tap(find.byTooltip('Play'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('running'), findsOneWidget);
        expect(find.byTooltip('Pause'), findsOneWidget);

        await tester.tap(find.byTooltip('Restart'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('running'), findsOneWidget);

        // Toggle pattern ON independently of brightness & color.
        await tester.tap(patternOffFinder);
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byTooltip('Background pattern: on'), findsOneWidget);

        // Background tap still works when pattern is ON.
        await tester.tapAt(tester.getCenter(find.byType(EcBackdropBox)));
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          find.descendant(of: counterFinder, matching: find.text('1')),
          findsOneWidget,
        );

        // Toggle brightness to light while keeping pattern ON.
        await tester.tap(brightnessFinder);
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byTooltip('Brightness: light'), findsOneWidget);
        expect(find.byTooltip('Background pattern: on'), findsOneWidget);
        final lightSurfaceColor = tester
            .widget<EcBackdropBox>(find.byType(EcBackdropBox))
            .color!;
        expect(lightSurfaceColor.computeLuminance(), greaterThan(0.5));

        // Open ColorScheme palette strip and verify all 10 role swatches exist.
        await tester.tap(paletteFinder);
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byTooltip('Close color picker'), findsOneWidget);
        for (final role in [
          'surfaceDim',
          'surfaceContainerHighest',
          'primary',
          'secondary',
          'tertiary',
          'error',
          'primaryContainer',
          'secondaryContainer',
          'tertiaryContainer',
          'errorContainer',
        ]) {
          expect(find.byTooltip('Color: $role'), findsOneWidget);
        }

        // Select ColorScheme swatches; pattern remains ON.
        await tester.tap(find.byTooltip('Color: primaryContainer'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byTooltip('Background pattern: on'), findsOneWidget);

        await tester.tap(find.byTooltip('Color: error'));
        await tester.pump(const Duration(milliseconds: 16));
        final errorColor = tester
            .widget<EcBackdropBox>(find.byType(EcBackdropBox))
            .color!;
        expect(errorColor, isNot(lightSurfaceColor));
        expect(find.byTooltip('Background pattern: on'), findsOneWidget);

        // Enter a valid Hex color in the palette strip.
        await tester.enterText(find.byType(TextField).first, '#112233');
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          tester.widget<EcBackdropBox>(find.byType(EcBackdropBox)).color,
          const Color(0xFF112233),
        );

        // Reset back to default surface color for active brightness.
        await tester.tap(find.byTooltip('Default surface color'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          tester.widget<EcBackdropBox>(find.byType(EcBackdropBox)).color,
          lightSurfaceColor,
        );

        // Close palette strip and toggle brightness back to dark.
        await tester.tap(find.byTooltip('Close color picker'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byTooltip('Close color picker'), findsNothing);

        await tester.tap(find.byTooltip('Brightness: light'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byTooltip('Brightness: dark'), findsOneWidget);
        final darkSurfaceColor = tester
            .widget<EcBackdropBox>(find.byType(EcBackdropBox))
            .color!;
        expect(darkSurfaceColor.computeLuminance(), lessThan(0.2));

        // Open floating settings panel below the controller bar without overlapping.
        await tester.tap(toggleFinder);
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byTooltip('Open settings'), findsNothing);
        expect(find.byTooltip('Close settings'), findsOneWidget);
        expect(find.byType(SelectionArea), findsOneWidget);
        expect(find.text('const EcBackdrop.snow()'), findsOneWidget);
        expect(find.byType(EcBackdropControllerBar), findsOneWidget);
        expect(
          tester.getTopLeft(find.byType(SelectionArea)).dy,
          greaterThan(
            tester.getBottomLeft(find.byType(EcBackdropControllerBar)).dy,
          ),
        );
        expect(
          tester.getSize(find.byTooltip('Reset defaults')),
          const Size(40, 40),
        );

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

        // Close panel; controller bar remains visible.
        await tester.tap(find.byTooltip('Close settings'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Open settings'), findsOneWidget);
        expect(find.byType(SelectionArea), findsNothing);
        expect(find.byType(EcBackdropControllerBar), findsOneWidget);
      },
    );

    testWidgets(
      'static backdrops pass background taps through inside EcBackdropDemoFrame',
      (tester) async {
        final demos = <(String, Widget, bool, String)>[
          ('blur', const EcBlurDemo(), true, 'Brightness: dark'),
          ('grid', const EcGridDemo(), false, 'Brightness: dark'),
          ('vignette', const EcVignetteDemo(), false, 'Brightness: light'),
        ];

        for (final (name, demo, defaultPattern, defaultBrightness) in demos) {
          await tester.pumpWidget(
            _host(KeyedSubtree(key: ValueKey(name), child: demo)),
          );
          await tester.pumpAndSettle();

          expect(
            find.byTooltip(
              defaultPattern
                  ? 'Background pattern: on'
                  : 'Background pattern: off',
            ),
            findsOneWidget,
            reason: '$name default pattern mismatch',
          );
          expect(
            find.byTooltip(defaultBrightness),
            findsOneWidget,
            reason: '$name default brightness mismatch',
          );

          final counterFinder = find.byTooltip(
            'Background taps (tap to reset)',
          );
          await tester.tapAt(tester.getCenter(find.byType(EcBackdropBox)));
          await tester.pump();
          expect(
            find.descendant(of: counterFinder, matching: find.text('1')),
            findsOneWidget,
            reason: '$name must allow background taps through',
          );
        }
      },
    );

    testWidgets(
      'preserves brightness, pattern, color, and expanded state when swapping ValueListenable demo model',
      (tester) async {
        final auroraModel = EcAuroraDemoModel();
        final snowModel = EcSnowDemoModel();
        final gridModel = EcGridDemoModel();
        final demo = ValueNotifier<EcBackdropDemoModel>(auroraModel);
        final brightness = ValueNotifier<Brightness>(.dark);
        final showPattern = ValueNotifier<bool>(false);
        final backgroundColor = ValueNotifier<Color?>(null);
        final expanded = ValueNotifier<bool>(false);

        addTearDown(() {
          demo.dispose();
          brightness.dispose();
          showPattern.dispose();
          backgroundColor.dispose();
          expanded.dispose();
          auroraModel.dispose();
          snowModel.dispose();
          gridModel.dispose();
        });

        await tester.pumpWidget(
          _host(
            EcBackdropDemoFrame(
              demo: demo,
              brightness: brightness,
              showPattern: showPattern,
              backgroundColor: backgroundColor,
              expanded: expanded,
            ),
            width: 800,
            height: 600,
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));

        // Open settings box, toggle light, turn pattern on, and set Hex color.
        await tester.tap(find.byTooltip('Open settings'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(expanded.value, isTrue);
        expect(find.text('const EcBackdrop.aurora()'), findsOneWidget);
        expect(find.byType(EcBackdropControllerBar), findsOneWidget);

        await tester.tap(find.byTooltip('Brightness: dark'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(brightness.value, Brightness.light);

        await tester.tap(find.byTooltip('Background pattern: off'));
        await tester.pump(const Duration(milliseconds: 16));
        expect(showPattern.value, isTrue);

        await tester.tap(find.byTooltip('Background color'));
        await tester.pump(const Duration(milliseconds: 16));
        await tester.enterText(find.byType(TextField).last, '#224466');
        await tester.pump(const Duration(milliseconds: 16));
        expect(backgroundColor.value, const Color(0xFF224466));

        // Swap to another animated demo.
        demo.value = snowModel;
        await tester.pump(const Duration(milliseconds: 16));
        expect(expanded.value, isTrue);
        expect(brightness.value, Brightness.light);
        expect(showPattern.value, isTrue);
        expect(backgroundColor.value, const Color(0xFF224466));
        expect(find.text('const EcBackdrop.snow()'), findsOneWidget);
        expect(find.byType(EcBackdropControllerBar), findsOneWidget);

        // Swap to static demo: controller bar disappears, surface & expanded stay.
        demo.value = gridModel;
        await tester.pump(const Duration(milliseconds: 16));
        expect(expanded.value, isTrue);
        expect(brightness.value, Brightness.light);
        expect(showPattern.value, isTrue);
        expect(backgroundColor.value, const Color(0xFF224466));
        expect(find.text('const EcBackdrop.grid()'), findsOneWidget);
        expect(find.byType(EcBackdropControllerBar), findsNothing);

        // Swap back to animated demo: controller bar reappears.
        demo.value = auroraModel;
        await tester.pump(const Duration(milliseconds: 16));
        expect(expanded.value, isTrue);
        expect(brightness.value, Brightness.light);
        expect(showPattern.value, isTrue);
        expect(backgroundColor.value, const Color(0xFF224466));
        expect(find.text('const EcBackdrop.aurora()'), findsOneWidget);
        expect(find.byType(EcBackdropControllerBar), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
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

    testWidgets(
      'animated demos expose fadeInDuration/fadeOutDuration sliders and static demos omit them',
      (tester) async {
        await tester.pumpWidget(_host(const EcSnowDemo(initialExpanded: true)));
        await tester.pump(const Duration(milliseconds: 16));

        expect(find.text('opacity'), findsOneWidget);
        expect(find.text('fadeInDuration'), findsOneWidget);
        expect(find.text('fadeOutDuration'), findsOneWidget);
        expect(find.text('300 ms'), findsNWidgets(2));
        expect(find.text('const EcBackdrop.snow()'), findsOneWidget);

        final opacitySlider = find
            .descendant(
              of: find.ancestor(
                of: find.text('opacity'),
                matching: find.byType(EcDemoSlider),
              ),
              matching: find.byType(Slider),
            )
            .first;
        await tester.ensureVisible(opacitySlider);
        await tester.pump();
        await tester.drag(opacitySlider, const Offset(-300, 0));
        await tester.pump(const Duration(milliseconds: 32));
        expect(
          find.text('const EcBackdrop.snow(opacity: 0.00)'),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip('Reset defaults'));
        await tester.pump(const Duration(milliseconds: 32));
        expect(find.text('const EcBackdrop.snow()'), findsOneWidget);

        final fadeInSlider = find
            .descendant(
              of: find.ancestor(
                of: find.text('fadeInDuration'),
                matching: find.byType(EcDemoSlider),
              ),
              matching: find.byType(Slider),
            )
            .first;
        await tester.ensureVisible(fadeInSlider);
        await tester.pump();
        await tester.drag(fadeInSlider, const Offset(-300, 0));
        await tester.pump(const Duration(milliseconds: 32));

        expect(
          find.text('const EcBackdrop.snow(fadeInDuration: Duration.zero)'),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip('Reset defaults'));
        await tester.pump(const Duration(milliseconds: 32));
        expect(find.text('const EcBackdrop.snow()'), findsOneWidget);
        expect(find.text('300 ms'), findsNWidgets(2));

        // Static demos keep the shared opacity slider but omit fade sliders.
        await tester.pumpWidget(_host(const EcGridDemo(initialExpanded: true)));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('opacity'), findsOneWidget);
        expect(find.text('fadeInDuration'), findsNothing);
        expect(find.text('fadeOutDuration'), findsNothing);
      },
    );

    testWidgets(
      'standalone playback buttons and status indicator react to statusListenable',
      (tester) async {
        final ctrl = EcBackdropController(initialStatus: .stopped);
        addTearDown(ctrl.dispose);

        await tester.pumpWidget(
          _host(
            Row(
              mainAxisSize: .min,
              children: [
                EcBackdropPlayPauseButton(controller: ctrl),
                EcBackdropStopButton(controller: ctrl),
                EcBackdropRestartButton(controller: ctrl),
                EcBackdropStatusIndicator(controller: ctrl),
              ],
            ),
          ),
        );

        IconButton iconButtonOf(WidgetTester t, IconData icon) =>
            t.widget<IconButton>(
              find.ancestor(
                of: find.byIcon(icon),
                matching: find.byType(IconButton),
              ),
            );

        expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
        expect(find.byIcon(Icons.pause_rounded), findsNothing);
        expect(find.text('stopped'), findsOneWidget);
        expect(iconButtonOf(tester, Icons.stop_rounded).onPressed, isNull);
        expect(iconButtonOf(tester, Icons.replay_rounded).onPressed, isNull);

        await tester.tap(find.byType(EcBackdropPlayPauseButton));
        await tester.pump();
        expect(ctrl.isRunning, isTrue);
        expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
        expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
        expect(find.text('running'), findsOneWidget);
        expect(iconButtonOf(tester, Icons.stop_rounded).onPressed, isNotNull);
        expect(iconButtonOf(tester, Icons.replay_rounded).onPressed, isNotNull);

        await tester.tap(find.byType(EcBackdropPlayPauseButton));
        await tester.pump();
        expect(ctrl.isPaused, isTrue);
        expect(find.byTooltip('Resume'), findsOneWidget);
        expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
        expect(find.byIcon(Icons.pause_rounded), findsNothing);
        expect(
          find.descendant(
            of: find.byType(EcBackdropPlayPauseButton),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is CustomPaint &&
                  w.painter.runtimeType.toString() == '_EcPlayPauseIconPainter',
            ),
          ),
          findsOneWidget,
        );
        expect(find.text('paused'), findsOneWidget);
        expect(iconButtonOf(tester, Icons.stop_rounded).onPressed, isNotNull);
        expect(iconButtonOf(tester, Icons.replay_rounded).onPressed, isNotNull);

        await tester.tap(find.byType(EcBackdropPlayPauseButton));
        await tester.pump();
        expect(ctrl.isRunning, isTrue);
        expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
        expect(find.text('running'), findsOneWidget);

        await tester.tap(find.byType(EcBackdropPlayPauseButton));
        await tester.pump();
        expect(ctrl.isPaused, isTrue);
        expect(find.text('paused'), findsOneWidget);

        await tester.tap(find.byType(EcBackdropRestartButton));
        await tester.pump();
        expect(ctrl.isRunning, isTrue);
        expect(find.text('running'), findsOneWidget);

        await tester.tap(find.byType(EcBackdropStopButton));
        await tester.pump();
        expect(ctrl.isStopped, isTrue);
        expect(find.text('stopped'), findsOneWidget);
        expect(iconButtonOf(tester, Icons.stop_rounded).onPressed, isNull);
        expect(iconButtonOf(tester, Icons.replay_rounded).onPressed, isNull);

        // EcBackdropControllerBar can hide the status indicator.
        await tester.pumpWidget(
          _host(
            EcBackdropControllerBar(
              controller: ctrl,
              showStatusIndicator: false,
            ),
          ),
        );
        expect(find.byType(EcBackdropStatusIndicator), findsNothing);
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

    test(
      'kEcBackdropDemos catalog contains 25 animated and 3 static demos',
      () {
        expect(kEcBackdropDemos.length, 28);
        expect(kEcBackdropDemos.where((d) => !d.isStatic).length, 25);
        expect(kEcBackdropDemos.where((d) => d.isStatic).length, 3);
      },
    );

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

    testWidgets(
      'heavy demos fit mobile 360x640 and tight 360x340 viewports without overflow',
      (tester) async {
        for (final size in [const Size(360, 640), const Size(360, 340)]) {
          for (final demo in [
            const EcBirdsDemo(initialExpanded: true),
            const EcMetaballsDemo(initialExpanded: true),
          ]) {
            await tester.pumpWidget(
              _host(
                KeyedSubtree(
                  key: ValueKey('${demo.runtimeType}_${size.height}'),
                  child: demo,
                ),
                width: size.width,
                height: size.height,
              ),
            );
            await tester.pump(const Duration(milliseconds: 32));

            await tester.tap(find.byTooltip('Background color'));
            await tester.pump(const Duration(milliseconds: 32));
            expect(find.byTooltip('Close color picker'), findsOneWidget);
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });
}
