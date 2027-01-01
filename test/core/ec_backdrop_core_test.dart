// ec_backdrop_core_test.dart

import 'dart:typed_data';

import 'package:flutter_ec_backdrop/src/core/ec_backdrop_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EcArgb', () {
    test('extracts channels and packs fromARGB with 8-bit masking', () {
      const color = EcArgb(0xCC38BDF8);
      expect(color.alpha, 0xCC);
      expect(color.red, 0x38);
      expect(color.green, 0xBD);
      expect(color.blue, 0xF8);
      expect(color.alphaNormalized, closeTo(0xCC / 255.0, 1e-9));

      const packed = EcArgb.fromARGB(0x1CC, 0x138, 0x1BD, 0x1F8);
      expect(packed.value, 0xCC38BDF8);
    });

    test('withAlpha and withAlphaFactor clamp bounds and preserve RGB', () {
      const base = EcArgb(0xFF123456);
      expect(base.withAlpha(-10).value, 0x00123456);
      expect(base.withAlpha(300).value, 0xFF123456);
      expect(base.withAlpha(128).value, 0x80123456);

      expect(base.withAlphaFactor(-0.5).alpha, 0);
      expect(base.withAlphaFactor(1.5).alpha, 255);
      expect(base.withAlphaFactor(0.5).alpha, 128);
      expect(base.withAlphaFactor(0.5).value & 0x00FFFFFF, 0x123456);
    });

    test('scaleOpacity handles 0.0, 1.0, out-of-range, and fractional', () {
      const base = EcArgb(0x8038BDF8);
      expect(base.scaleOpacity(1.0).value, base.value);
      expect(base.scaleOpacity(2.0).value, base.value);
      expect(base.scaleOpacity(0.0).value, 0x0038BDF8);
      expect(base.scaleOpacity(-1.0).value, 0x0038BDF8);

      final half = ecScaleArgbOpacity(base, 0.5);
      expect(half.alpha, 64);
      expect(half.value & 0x00FFFFFF, 0x38BDF8);
    });

    test('ecScaleArgbsOpacity returns original list at >= 1.0 or empty', () {
      const empty = <EcArgb>[];
      expect(identical(ecScaleArgbsOpacity(empty, 0.5), empty), isTrue);

      const colors = <EcArgb>[EcArgb(0xFF112233), EcArgb(0x80AABBCC)];
      expect(identical(ecScaleArgbsOpacity(colors, 1.0), colors), isTrue);
      expect(identical(ecScaleArgbsOpacity(colors, 1.5), colors), isTrue);

      final scaled = ecScaleArgbsOpacity(colors, 0.5);
      expect(scaled, hasLength(2));
      expect(scaled[0].alpha, 128);
      expect(scaled[1].alpha, 64);
    });

    test('toCssRgba formats 0, 1, and intermediate alpha', () {
      expect(const EcArgb(0x00102030).toCssRgba(), 'rgba(16, 32, 48, 0)');
      expect(const EcArgb(0xFF102030).toCssRgba(), 'rgba(16, 32, 48, 1)');
      expect(const EcArgb(0x80102030).toCssRgba(), 'rgba(16, 32, 48, 0.5020)');
    });

    test(
      'ecAssignColorIndices is deterministic and handles zero colorCount',
      () {
        final a = Uint16List(8);
        final b = Uint16List(8);
        ecAssignColorIndices(a, count: 8, colorCount: 5, seed: 42);
        ecAssignColorIndices(b, count: 8, colorCount: 5, seed: 42);
        expect(a, equals(b));
        for (final idx in a) {
          expect(idx, inInclusiveRange(0, 4));
        }

        ecAssignColorIndices(a, count: 5, colorCount: 0, seed: 42);
        expect(a.sublist(0, 5), everyElement(0));
      },
    );
  });

  group('EcBackdropAlignment', () {
    test('provides all 9 standard anchor constants', () {
      expect(EcBackdropAlignment.topLeft, const EcBackdropAlignment(-1, -1));
      expect(EcBackdropAlignment.topCenter, const EcBackdropAlignment(0, -1));
      expect(EcBackdropAlignment.topRight, const EcBackdropAlignment(1, -1));
      expect(EcBackdropAlignment.centerLeft, const EcBackdropAlignment(-1, 0));
      expect(EcBackdropAlignment.center, const EcBackdropAlignment(0, 0));
      expect(EcBackdropAlignment.centerRight, const EcBackdropAlignment(1, 0));
      expect(EcBackdropAlignment.bottomLeft, const EcBackdropAlignment(-1, 1));
      expect(EcBackdropAlignment.bottomCenter, const EcBackdropAlignment(0, 1));
      expect(EcBackdropAlignment.bottomRight, const EcBackdropAlignment(1, 1));
    });

    test('alongSize resolves normalized coordinates to logical pixels', () {
      expect(EcBackdropAlignment.topLeft.alongSize(200, 100), (0.0, 0.0));
      expect(EcBackdropAlignment.center.alongSize(200, 100), (100.0, 50.0));
      expect(EcBackdropAlignment.bottomRight.alongSize(200, 100), (
        200.0,
        100.0,
      ));
      expect(const EcBackdropAlignment(-0.5, 0.5).alongSize(200, 100), (
        50.0,
        75.0,
      ));
    });

    test('toCssPosition trims trailing zeros cleanly', () {
      expect(EcBackdropAlignment.topLeft.toCssPosition(), '0% 0%');
      expect(EcBackdropAlignment.center.toCssPosition(), '50% 50%');
      expect(EcBackdropAlignment.bottomRight.toCssPosition(), '100% 100%');
      expect(
        const EcBackdropAlignment(-0.49, 0.5).toCssPosition(),
        '25.5% 75%',
      );
    });

    test('implements value equality, hashCode, and toString', () {
      const a = EcBackdropAlignment(0.25, -0.75);
      const b = EcBackdropAlignment(0.25, -0.75);
      const c = EcBackdropAlignment(-0.25, -0.75);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.toString(), 'EcBackdropAlignment(0.25, -0.75)');
    });
  });

  group('EcBackdropPlaybackState', () {
    test('defaults to stopped without explicit status', () {
      final state = EcBackdropPlaybackState();
      expect(state.status, EcBackdropStatus.stopped);
      expect(state.isStopped, isTrue);
      expect(state.isRunning, isFalse);
      expect(state.isPaused, isFalse);
      expect(state.hasExplicitStatus, isFalse);
      expect(state.resetRevision, 0);
      expect(state.isDisposed, isFalse);
    });

    test('respects initialStatus and ignores later autoStart', () {
      final state = EcBackdropPlaybackState(initialStatus: .paused);
      expect(state.status, EcBackdropStatus.paused);
      expect(state.isPaused, isTrue);
      expect(state.hasExplicitStatus, isTrue);

      final statuses = <EcBackdropStatus>[];
      state.addStatusListener(statuses.add);
      expect(state.applyInitialAutoStart(true), isFalse);
      expect(state.status, EcBackdropStatus.paused);
      expect(statuses, isEmpty);
    });

    test('applyInitialAutoStart applies once and respects notify flag', () {
      final silent = EcBackdropPlaybackState();
      final silentStatuses = <EcBackdropStatus>[];
      silent.addStatusListener(silentStatuses.add);
      expect(
        silent.applyInitialAutoStart(true, notifyStatusListeners: false),
        isTrue,
      );
      expect(silent.status, EcBackdropStatus.running);
      expect(silent.hasExplicitStatus, isTrue);
      expect(silentStatuses, isEmpty);
      expect(silent.applyInitialAutoStart(false), isFalse);

      final notified = EcBackdropPlaybackState();
      final statuses = <EcBackdropStatus>[];
      notified.addStatusListener(statuses.add);
      expect(notified.applyInitialAutoStart(true), isTrue);
      expect(statuses, [EcBackdropStatus.running]);
    });

    test('transitions, idempotency, toggle, restart, and resetRevision', () {
      final state = EcBackdropPlaybackState();
      final statuses = <EcBackdropStatus>[];
      var commands = 0;
      state
        ..addStatusListener(statuses.add)
        ..addCommandListener(() => commands++);

      expect(state.stop(), isFalse);
      expect(state.resetRevision, 0);
      expect(commands, 0);

      expect(state.start(), isTrue);
      expect(state.start(), isFalse);
      expect(state.isRunning, isTrue);
      expect(statuses, [EcBackdropStatus.running]);
      expect(commands, 1);

      state.restart();
      expect(state.status, EcBackdropStatus.running);
      expect(state.resetRevision, 1);
      // Already running: status listener does not fire, command listener does.
      expect(statuses, [EcBackdropStatus.running]);
      expect(commands, 2);

      state.toggle();
      expect(state.isPaused, isTrue);
      expect(state.pause(), isFalse);
      expect(statuses, [EcBackdropStatus.running, EcBackdropStatus.paused]);
      expect(commands, 3);

      state.toggle();
      expect(state.isRunning, isTrue);
      expect(statuses, [
        EcBackdropStatus.running,
        EcBackdropStatus.paused,
        EcBackdropStatus.running,
      ]);
      expect(commands, 4);

      expect(state.stop(), isTrue);
      expect(state.isStopped, isTrue);
      expect(state.resetRevision, 2);
      expect(statuses, [
        EcBackdropStatus.running,
        EcBackdropStatus.paused,
        EcBackdropStatus.running,
        EcBackdropStatus.stopped,
      ]);
      expect(commands, 5);

      state.restart();
      expect(state.isRunning, isTrue);
      expect(state.resetRevision, 3);
      expect(statuses.last, EcBackdropStatus.running);
      expect(commands, 6);
    });

    test('allows listener removal during notification and ignores adds after dispose', () {
      final state = EcBackdropPlaybackState();
      var calls = 0;
      late final EcBackdropPlaybackListener commandListener;
      commandListener = () {
        calls++;
        state.removeCommandListener(commandListener);
      };
      state.addCommandListener(commandListener);

      state.start();
      state.pause();
      expect(calls, 1);

      state.dispose();
      expect(state.isDisposed, isTrue);
      var afterDisposeCalls = 0;
      state
        ..addCommandListener(() => afterDisposeCalls++)
        ..addStatusListener((_) => afterDisposeCalls++);
      state.start();
      expect(afterDisposeCalls, 0);
    });
  });

  group('Shared enums', () {
    test('expose expected enum values', () {
      expect(EcBackdropStatus.values, [
        EcBackdropStatus.stopped,
        EcBackdropStatus.running,
        EcBackdropStatus.paused,
      ]);
      expect(EcBackdropSizeBehavior.values, [
        EcBackdropSizeBehavior.fallback,
        EcBackdropSizeBehavior.child,
        EcBackdropSizeBehavior.background,
      ]);
      expect(EcBackdropAxis.values, [
        EcBackdropAxis.horizontal,
        EcBackdropAxis.vertical,
      ]);
      expect(EcBirdShape.values, [
        EcBirdShape.silhouette,
        EcBirdShape.swift,
        EcBirdShape.origami,
        EcBirdShape.dart,
      ]);
      expect(EcBirdsBoundary.values, [
        EcBirdsBoundary.softTurn,
        EcBirdsBoundary.wrap,
      ]);
      expect(EcBokehShape.values, [EcBokehShape.circle, EcBokehShape.hexagon]);
      expect(EcGridPattern.values, [
        EcGridPattern.dots,
        EcGridPattern.lines,
        EcGridPattern.crosses,
      ]);
      expect(EcPetalShape.values, [
        EcPetalShape.sakura,
        EcPetalShape.leaf,
        EcPetalShape.diamond,
      ]);
    });
  });
}
