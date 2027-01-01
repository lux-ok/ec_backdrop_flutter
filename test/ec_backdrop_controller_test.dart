import 'package:flutter/widgets.dart';
import 'package:ec_backdrop_flutter/ec_backdrop_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {double width = 360, double height = 240}) =>
    Directionality(
      textDirection: .ltr,
      child: SizedBox(width: width, height: height, child: child),
    );

void main() {
  group('EcBackdropController unit tests', () {
    test('defaults to stopped and transitions cleanly', () {
      final ctrl = EcBackdropController();
      addTearDown(ctrl.dispose);

      var notifications = 0;
      ctrl.statusListenable.addListener(() => notifications++);

      expect(ctrl.status, EcBackdropStatus.stopped);
      expect(ctrl.isStopped, isTrue);
      expect(ctrl.isRunning, isFalse);
      expect(ctrl.isPaused, isFalse);

      // Idempotent stop
      ctrl.stop();
      expect(notifications, 0);

      ctrl.start();
      expect(ctrl.status, EcBackdropStatus.running);
      expect(ctrl.isRunning, isTrue);
      expect(notifications, 1);

      // Idempotent start
      ctrl.start();
      expect(notifications, 1);

      // Restart while already running resets backdrops without notifying UI.
      ctrl.restart();
      expect(ctrl.isRunning, isTrue);
      expect(notifications, 1);

      ctrl.pause();
      expect(ctrl.status, EcBackdropStatus.paused);
      expect(ctrl.isPaused, isTrue);
      expect(notifications, 2);

      // Idempotent pause
      ctrl.pause();
      expect(notifications, 2);

      ctrl.toggle();
      expect(ctrl.isRunning, isTrue);
      expect(notifications, 3);

      ctrl.stop();
      expect(ctrl.isStopped, isTrue);
      expect(notifications, 4);

      // Restart from stopped transitions to running and notifies UI once.
      ctrl.restart();
      expect(ctrl.isRunning, isTrue);
      expect(notifications, 5);

      ctrl.stop();
      expect(ctrl.isStopped, isTrue);
      expect(notifications, 6);
    });

    test('honors explicit initialStatus', () {
      final ctrl = EcBackdropController(initialStatus: .paused);
      addTearDown(ctrl.dispose);

      expect(ctrl.status, EcBackdropStatus.paused);
      expect(ctrl.isPaused, isTrue);
      ctrl.toggle();
      expect(ctrl.isRunning, isTrue);
    });
  });

  group('autoStart and EcBackdropController widget integration', () {
    testWidgets(
      'autoStart false settles immediately without controller and toggles',
      (tester) async {
        await tester.pumpWidget(_wrap(const EcBackdrop.snow(autoStart: false)));
        await tester.pumpAndSettle();

        await tester.pumpWidget(_wrap(const EcBackdrop.snow(autoStart: true)));
        await tester.pump(const Duration(milliseconds: 32));

        await tester.pumpWidget(_wrap(const EcBackdrop.snow(autoStart: false)));
        await tester.pumpAndSettle();
      },
    );

    testWidgets('supports full start / pause / stop / restart lifecycle', (
      tester,
    ) async {
      final ctrl = EcBackdropController();
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _wrap(EcBackdrop.snow(controller: ctrl, autoStart: false)),
      );
      expect(ctrl.isStopped, isTrue);
      await tester.pumpAndSettle();

      ctrl.start();
      expect(ctrl.isRunning, isTrue);
      await tester.pump(const Duration(milliseconds: 32));
      await tester.pump(const Duration(milliseconds: 32));

      ctrl.pause();
      expect(ctrl.isPaused, isTrue);
      await tester.pumpAndSettle();

      ctrl.start();
      expect(ctrl.isRunning, isTrue);
      await tester.pump(const Duration(milliseconds: 32));

      ctrl.stop();
      expect(ctrl.isStopped, isTrue);
      await tester.pumpAndSettle();

      ctrl.restart();
      expect(ctrl.isRunning, isTrue);
      await tester.pump(const Duration(milliseconds: 32));

      ctrl.stop();
      expect(ctrl.isStopped, isTrue);
      await tester.pumpAndSettle();
    });

    testWidgets('pre-commanded controller overrides autoStart on mount', (
      tester,
    ) async {
      final pausedCtrl = EcBackdropController()..pause();
      addTearDown(pausedCtrl.dispose);

      await tester.pumpWidget(
        _wrap(EcBackdrop.aurora(controller: pausedCtrl, autoStart: true)),
      );
      expect(pausedCtrl.isPaused, isTrue);
      await tester.pumpAndSettle();

      final stoppedCtrl = EcBackdropController(initialStatus: .stopped);
      addTearDown(stoppedCtrl.dispose);

      await tester.pumpWidget(
        _wrap(EcBackdrop.aurora(controller: stoppedCtrl, autoStart: true)),
      );
      expect(stoppedCtrl.isStopped, isTrue);
      await tester.pumpAndSettle();

      final startedCtrl = EcBackdropController()..start();
      addTearDown(startedCtrl.dispose);

      await tester.pumpWidget(
        _wrap(EcBackdrop.aurora(controller: startedCtrl, autoStart: false)),
      );
      expect(startedCtrl.isRunning, isTrue);
      await tester.pump(const Duration(milliseconds: 32));
      startedCtrl.stop();
      await tester.pumpAndSettle();
    });

    testWidgets(
      'ancestor ValueListenableBuilder receives deferred initial autoStart sync',
      (tester) async {
        final ctrl = EcBackdropController();
        addTearDown(ctrl.dispose);

        final seen = <EcBackdropStatus>[];
        await tester.pumpWidget(
          Directionality(
            textDirection: .ltr,
            child: ValueListenableBuilder<EcBackdropStatus>(
              valueListenable: ctrl.statusListenable,
              builder: (context, status, _) {
                seen.add(status);
                return SizedBox(
                  width: 360,
                  height: 240,
                  child: EcBackdrop.wave(controller: ctrl, autoStart: true),
                );
              },
            ),
          ),
        );
        // Pump one frame so post-frame notification propagates safely.
        await tester.pump(const Duration(milliseconds: 16));
        expect(ctrl.isRunning, isTrue);
        expect(seen.last, EcBackdropStatus.running);

        ctrl.pause();
        await tester.pumpAndSettle();
        expect(seen.last, EcBackdropStatus.paused);
      },
    );

    testWidgets(
      'mutating or disposing controller before deferred autoStart callback does not throw',
      (tester) async {
        final ctrlA = EcBackdropController();
        await tester.pumpWidget(
          Directionality(
            textDirection: .ltr,
            child: ValueListenableBuilder<EcBackdropStatus>(
              valueListenable: ctrlA.statusListenable,
              builder: (context, status, _) => SizedBox(
                width: 120,
                height: 80,
                child: EcBackdrop.wave(controller: ctrlA, autoStart: true),
              ),
            ),
          ),
        );
        // Override before post-frame callback fires.
        ctrlA.pause();
        await tester.pumpAndSettle();
        expect(ctrlA.isPaused, isTrue);
        ctrlA.dispose();

        final ctrlB = EcBackdropController();
        await tester.pumpWidget(
          Directionality(
            textDirection: .ltr,
            child: ValueListenableBuilder<EcBackdropStatus>(
              valueListenable: ctrlB.statusListenable,
              builder: (context, status, _) => SizedBox(
                width: 120,
                height: 80,
                child: EcBackdrop.wave(controller: ctrlB, autoStart: true),
              ),
            ),
          ),
        );
        // Unmount and dispose before post-frame callback fires.
        await tester.pumpWidget(const SizedBox.shrink());
        ctrlB.dispose();
        await tester.pump();
      },
    );

    testWidgets('supports dynamic controller swap and shared controller', (
      tester,
    ) async {
      final ctrlA = EcBackdropController();
      final ctrlB = EcBackdropController(initialStatus: .paused);
      addTearDown(ctrlA.dispose);
      addTearDown(ctrlB.dispose);

      await tester.pumpWidget(
        _wrap(
          Stack(
            children: [
              EcBackdrop.rain(controller: ctrlA),
              EcBackdrop.starfield(controller: ctrlA),
            ],
          ),
        ),
      );
      expect(ctrlA.isRunning, isTrue);
      await tester.pump(const Duration(milliseconds: 32));

      // Pause shared controller settles both backdrops immediately.
      ctrlA.pause();
      await tester.pumpAndSettle();

      // Swap ctrlA -> ctrlB (paused) and verify ctrlA no longer drives widget.
      await tester.pumpWidget(_wrap(EcBackdrop.rain(controller: ctrlB)));
      ctrlA.start();
      await tester.pumpAndSettle();

      ctrlB.start();
      await tester.pump(const Duration(milliseconds: 32));
      ctrlB.stop();
      await tester.pumpAndSettle();
    });

    testWidgets('zero rate prevents ticker even when controller starts', (
      tester,
    ) async {
      final ctrl = EcBackdropController();
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _wrap(EcBackdrop.snow(controller: ctrl, speed: 0.0)),
      );
      expect(ctrl.isRunning, isTrue);
      await tester.pumpAndSettle();

      // Resuming rate starts animating automatically while controller is running.
      await tester.pumpWidget(
        _wrap(EcBackdrop.snow(controller: ctrl, speed: 1.0)),
      );
      await tester.pump(const Duration(milliseconds: 32));

      ctrl.pause();
      await tester.pumpAndSettle();
      expect(find.byType(CustomPaint), findsOneWidget);
    });
  });

  group('Transparent stop and lazy opacity fade transitions', () {
    testWidgets(
      'autoStart false mounts hidden and autoStart true mounts without FadeTransition',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.snow(key: ValueKey('hidden'), autoStart: false),
          ),
        );
        expect(find.byType(CustomPaint), findsNothing);
        expect(find.byType(FadeTransition), findsNothing);
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          _wrap(
            const EcBackdrop.snow(
              key: ValueKey('visible'),
              autoStart: true,
              speed: 0.0,
            ),
          ),
        );
        expect(find.byType(CustomPaint), findsOneWidget);
        expect(find.byType(FadeTransition), findsNothing);
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'fades in on start, freezes on pause, fades out and unmounts on stop',
      (tester) async {
        final ctrl = EcBackdropController();
        addTearDown(ctrl.dispose);

        await tester.pumpWidget(
          _wrap(
            EcBackdrop.aurora(
              controller: ctrl,
              autoStart: false,
              fadeInDuration: const Duration(milliseconds: 200),
              fadeOutDuration: const Duration(milliseconds: 400),
            ),
          ),
        );
        expect(find.byType(CustomPaint), findsNothing);
        expect(find.byType(FadeTransition), findsNothing);

        ctrl.start();
        await tester.pump();
        expect(find.byType(CustomPaint), findsOneWidget);
        expect(find.byType(FadeTransition), findsOneWidget);
        final fadeInWidget = tester.widget<FadeTransition>(
          find.byType(FadeTransition),
        );
        expect(fadeInWidget.opacity.value, 0.0);

        await tester.pump(const Duration(milliseconds: 100));
        expect(fadeInWidget.opacity.value, greaterThan(0.0));
        expect(fadeInWidget.opacity.value, lessThan(1.0));

        await tester.pump(const Duration(milliseconds: 120));
        expect(fadeInWidget.opacity.value, 1.0);

        ctrl.pause();
        await tester.pumpAndSettle();
        expect(find.byType(CustomPaint), findsOneWidget);

        ctrl.stop();
        await tester.pump();
        expect(find.byType(CustomPaint), findsOneWidget);
        expect(find.byType(FadeTransition), findsOneWidget);
        final fadeOutWidget = tester.widget<FadeTransition>(
          find.byType(FadeTransition),
        );

        await tester.pump(const Duration(milliseconds: 200));
        expect(fadeOutWidget.opacity.value, greaterThan(0.0));
        expect(fadeOutWidget.opacity.value, lessThan(1.0));
        expect(find.byType(CustomPaint), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.byType(CustomPaint), findsNothing);
        expect(find.byType(FadeTransition), findsNothing);
      },
    );

    testWidgets(
      'interrupting fade-out with start reverses smoothly without unmounting',
      (tester) async {
        final ctrl = EcBackdropController(initialStatus: .running);
        addTearDown(ctrl.dispose);

        await tester.pumpWidget(
          _wrap(
            EcBackdrop.wave(
              controller: ctrl,
              fadeInDuration: const Duration(milliseconds: 200),
              fadeOutDuration: const Duration(milliseconds: 400),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 32));
        expect(find.byType(CustomPaint), findsOneWidget);
        expect(find.byType(FadeTransition), findsNothing);

        ctrl.stop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        final fadeWidget = tester.widget<FadeTransition>(
          find.byType(FadeTransition),
        );
        final midOpacity = fadeWidget.opacity.value;
        expect(midOpacity, greaterThan(0.0));
        expect(midOpacity, lessThan(1.0));
        expect(find.byType(CustomPaint), findsOneWidget);

        ctrl.start();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(CustomPaint), findsOneWidget);
        expect(fadeWidget.opacity.value, greaterThan(midOpacity));

        await tester.pump(const Duration(milliseconds: 250));
        expect(fadeWidget.opacity.value, 1.0);
        expect(find.byType(CustomPaint), findsOneWidget);
      },
    );

    testWidgets(
      'Duration.zero disables FadeTransition and negative durations clamp safely',
      (tester) async {
        final ctrl = EcBackdropController();
        addTearDown(ctrl.dispose);

        await tester.pumpWidget(
          _wrap(
            EcBackdrop.snow(
              controller: ctrl,
              autoStart: false,
              fadeInDuration: Duration.zero,
              fadeOutDuration: Duration.zero,
            ),
          ),
        );
        expect(find.byType(CustomPaint), findsNothing);

        ctrl.start();
        await tester.pump();
        expect(find.byType(CustomPaint), findsOneWidget);
        expect(find.byType(FadeTransition), findsNothing);

        ctrl.stop();
        await tester.pump();
        expect(find.byType(CustomPaint), findsNothing);
        expect(find.byType(FadeTransition), findsNothing);

        // Negative durations clamp to Duration.zero without throwing.
        await tester.pumpWidget(
          _wrap(
            EcBackdrop.snow(
              controller: ctrl,
              autoStart: false,
              fadeInDuration: const Duration(milliseconds: -100),
              fadeOutDuration: const Duration(milliseconds: -50),
            ),
          ),
        );
        ctrl.start();
        await tester.pump();
        expect(find.byType(CustomPaint), findsOneWidget);
        expect(find.byType(FadeTransition), findsNothing);

        ctrl.stop();
        await tester.pump();
        expect(find.byType(CustomPaint), findsNothing);
        expect(find.byType(FadeTransition), findsNothing);
      },
    );
  });

  group('All 25 animated backdrops controller lifecycle matrix', () {
    final factories =
        <
          (
            String,
            Widget Function(EcBackdropController controller, bool autoStart),
          )
        >[
          ('aurora', (c, a) => EcBackdrop.aurora(controller: c, autoStart: a)),
          ('birds', (c, a) => EcBackdrop.birds(controller: c, autoStart: a)),
          ('bokeh', (c, a) => EcBackdrop.bokeh(controller: c, autoStart: a)),
          (
            'caustics',
            (c, a) => EcBackdrop.caustics(controller: c, autoStart: a),
          ),
          (
            'dnaHelix',
            (c, a) => EcBackdrop.dnaHelix(controller: c, autoStart: a),
          ),
          (
            'fireflies',
            (c, a) => EcBackdrop.fireflies(controller: c, autoStart: a),
          ),
          (
            'flowField',
            (c, a) => EcBackdrop.flowField(controller: c, autoStart: a),
          ),
          (
            'gameOfLife',
            (c, a) => EcBackdrop.gameOfLife(controller: c, autoStart: a),
          ),
          (
            'halftone',
            (c, a) => EcBackdrop.halftone(controller: c, autoStart: a),
          ),
          (
            'lightning',
            (c, a) => EcBackdrop.lightning(controller: c, autoStart: a),
          ),
          (
            'lissajous',
            (c, a) => EcBackdrop.lissajous(controller: c, autoStart: a),
          ),
          (
            'lowPoly',
            (c, a) => EcBackdrop.lowPoly(controller: c, autoStart: a),
          ),
          (
            'matrixRain',
            (c, a) => EcBackdrop.matrixRain(controller: c, autoStart: a),
          ),
          (
            'metaballs',
            (c, a) => EcBackdrop.metaballs(controller: c, autoStart: a),
          ),
          ('petals', (c, a) => EcBackdrop.petals(controller: c, autoStart: a)),
          ('plexus', (c, a) => EcBackdrop.plexus(controller: c, autoStart: a)),
          ('radar', (c, a) => EcBackdrop.radar(controller: c, autoStart: a)),
          ('rain', (c, a) => EcBackdrop.rain(controller: c, autoStart: a)),
          ('ripple', (c, a) => EcBackdrop.ripple(controller: c, autoStart: a)),
          ('snow', (c, a) => EcBackdrop.snow(controller: c, autoStart: a)),
          (
            'starfield',
            (c, a) => EcBackdrop.starfield(controller: c, autoStart: a),
          ),
          (
            'topographic',
            (c, a) => EcBackdrop.topographic(controller: c, autoStart: a),
          ),
          (
            'tvNoise',
            (c, a) => EcBackdrop.tvNoise(controller: c, autoStart: a),
          ),
          ('warp', (c, a) => EcBackdrop.warp(controller: c, autoStart: a)),
          ('wave', (c, a) => EcBackdrop.wave(controller: c, autoStart: a)),
        ];

    testWidgets(
      'supports autoStart false and start/pause/stop/restart on all 25',
      (tester) async {
        expect(factories.length, 25);
        for (final (name, builder) in factories) {
          final ctrl = EcBackdropController();
          await tester.pumpWidget(
            _wrap(
              KeyedSubtree(key: ValueKey(name), child: builder(ctrl, false)),
            ),
          );
          expect(ctrl.isStopped, isTrue, reason: '$name should start stopped');
          expect(
            find.byType(CustomPaint),
            findsNothing,
            reason: '$name should mount hidden when stopped',
          );
          await tester.pumpAndSettle();

          ctrl.start();
          expect(ctrl.isRunning, isTrue, reason: '$name should be running');
          await tester.pump(const Duration(milliseconds: 60));
          expect(
            find.byType(CustomPaint),
            findsOneWidget,
            reason: '$name should render when running',
          );

          ctrl.pause();
          expect(ctrl.isPaused, isTrue, reason: '$name should be paused');
          await tester.pumpAndSettle();
          expect(
            find.byType(CustomPaint),
            findsOneWidget,
            reason: '$name should remain visible when paused',
          );

          ctrl.start();
          await tester.pump(const Duration(milliseconds: 32));

          ctrl.stop();
          expect(ctrl.isStopped, isTrue, reason: '$name should be stopped');
          await tester.pumpAndSettle();
          expect(
            find.byType(CustomPaint),
            findsNothing,
            reason: '$name should unmount after stop fade-out',
          );

          ctrl.restart();
          expect(ctrl.isRunning, isTrue, reason: '$name should be running');
          await tester.pump(const Duration(milliseconds: 32));
          expect(
            find.byType(CustomPaint),
            findsOneWidget,
            reason: '$name should render after restart',
          );

          ctrl.stop();
          await tester.pumpAndSettle();
          expect(
            find.byType(CustomPaint),
            findsNothing,
            reason: '$name should unmount after final stop fade-out',
          );

          await tester.pumpWidget(const SizedBox.shrink());
          ctrl.dispose();
        }
      },
    );
  });
}
