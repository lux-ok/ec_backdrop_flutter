import 'package:flutter/widgets.dart';
import 'package:flutter_ec_backdrop/flutter_ec_backdrop.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(
  Widget child, {
  TextDirection textDirection = .ltr,
  double? width = 360,
  double? height = 240,
}) => Directionality(
  textDirection: textDirection,
  child: width != null || height != null
      ? Center(
          child: SizedBox(width: width, height: height, child: child),
        )
      : child,
);

void main() {
  group('EcBackdropBox sizing (SizedBox parity)', () {
    testWidgets('fills tight parent constraints', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const EcBackdropBox(
            color: Color(0xFF0B1120),
            background: SizedBox(key: Key('bg')),
            backdrop: SizedBox(key: Key('bd')),
            child: SizedBox(key: Key('child'), width: 20, height: 10),
          ),
          width: 300,
          height: 180,
        ),
      );

      expect(tester.getSize(find.byType(EcBackdropBox)), const Size(300, 180));
      expect(tester.getSize(find.byKey(const Key('bg'))), const Size(300, 180));
      expect(tester.getSize(find.byKey(const Key('bd'))), const Size(300, 180));
      expect(
        tester.getSize(find.byKey(const Key('child'))),
        const Size(300, 180),
      );
    });

    testWidgets('wraps child plus padding under loose constraints', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropBox(
              padding: EdgeInsets.fromLTRB(12, 8, 20, 16),
              color: Color(0xFF0B1120),
              background: SizedBox(key: Key('bg')),
              backdrop: SizedBox(key: Key('bd')),
              child: SizedBox(key: Key('child'), width: 100, height: 40),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(EcBackdropBox)), const Size(132, 64));
      expect(tester.getSize(find.byKey(const Key('bg'))), const Size(132, 64));
      expect(tester.getSize(find.byKey(const Key('bd'))), const Size(132, 64));
      expect(
        tester.getTopLeft(find.byKey(const Key('child'))) -
            tester.getTopLeft(find.byType(EcBackdropBox)),
        const Offset(12, 8),
      );
    });

    testWidgets(
      'collapses to smallest size without inflating by padding when both child and background are null',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropBox(
                padding: EdgeInsets.all(24),
                color: Color(0xFF0B1120),
                backdrop: EcBackdrop.aurora(speed: 0.0),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.getSize(find.byType(EcBackdropBox)), Size.zero);
        expect(tester.getSize(find.byType(EcAuroraBackdrop)), Size.zero);
      },
    );

    testWidgets('respects explicit width and height without child', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropBox(
              width: 160,
              height: 80,
              padding: EdgeInsets.all(16),
              background: SizedBox(key: Key('bg')),
              backdrop: SizedBox(key: Key('bd')),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(EcBackdropBox)), const Size(160, 80));
      expect(tester.getSize(find.byKey(const Key('bg'))), const Size(160, 80));
      expect(tester.getSize(find.byKey(const Key('bd'))), const Size(160, 80));
    });

    testWidgets('supports expand, shrink, square, and fromSize constructors', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropBox.expand(child: SizedBox(width: 10, height: 10)),
          ),
          width: 240,
          height: 120,
        ),
      );
      expect(tester.getSize(find.byType(EcBackdropBox)), const Size(240, 120));

      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropBox.shrink(child: SizedBox(width: 50, height: 50)),
          ),
        ),
      );
      expect(tester.getSize(find.byType(EcBackdropBox)), Size.zero);

      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropBox.square(
              dimension: 96,
              backdrop: SizedBox(key: Key('bd')),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(EcBackdropBox)), const Size(96, 96));
      expect(tester.getSize(find.byKey(const Key('bd'))), const Size(96, 96));

      await tester.pumpWidget(
        _wrap(
          Center(
            child: EcBackdropBox.fromSize(
              size: const Size(140, 70),
              backdrop: const SizedBox(key: Key('bd')),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(EcBackdropBox)), const Size(140, 70));
      expect(tester.getSize(find.byKey(const Key('bd'))), const Size(140, 70));
    });
  });

  group('EcBackdropBox sizeBehavior', () {
    testWidgets(
      'fallback sizes to background (without padding) when child is null',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropBox(
                padding: EdgeInsets.all(24),
                background: SizedBox(key: Key('bg'), width: 200, height: 110),
                backdrop: SizedBox(key: Key('bd')),
              ),
            ),
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropBox)),
          const Size(200, 110),
        );
        expect(
          tester.getSize(find.byKey(const Key('bg'))),
          const Size(200, 110),
        );
        expect(
          tester.getSize(find.byKey(const Key('bd'))),
          const Size(200, 110),
        );
      },
    );

    testWidgets(
      'fallback prefers child plus padding when both child and background exist',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropBox(
                padding: EdgeInsets.all(10),
                background: SizedBox(key: Key('bg'), width: 220, height: 140),
                backdrop: SizedBox(key: Key('bd')),
                child: SizedBox(key: Key('child'), width: 80, height: 30),
              ),
            ),
          ),
        );

        expect(tester.getSize(find.byType(EcBackdropBox)), const Size(100, 50));
        expect(
          tester.getSize(find.byKey(const Key('bg'))),
          const Size(100, 50),
        );
        expect(
          tester.getSize(find.byKey(const Key('bd'))),
          const Size(100, 50),
        );
      },
    );

    testWidgets(
      'child mode strictly ignores background and collapses when child is null',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropBox(
                sizeBehavior: .child,
                padding: EdgeInsets.all(16),
                background: SizedBox(key: Key('bg'), width: 200, height: 120),
                backdrop: SizedBox(key: Key('bd')),
              ),
            ),
          ),
        );

        expect(tester.getSize(find.byType(EcBackdropBox)), Size.zero);
        expect(tester.getSize(find.byKey(const Key('bg'))), Size.zero);
        expect(tester.getSize(find.byKey(const Key('bd'))), Size.zero);
      },
    );

    testWidgets(
      'background mode sizes to background without padding and pads overlaid child',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropBox(
                sizeBehavior: .background,
                padding: EdgeInsets.fromLTRB(12, 8, 20, 16),
                background: SizedBox(key: Key('bg'), width: 220, height: 140),
                backdrop: SizedBox(key: Key('bd')),
                child: SizedBox(key: Key('child'), width: 50, height: 20),
              ),
            ),
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropBox)),
          const Size(220, 140),
        );
        expect(
          tester.getSize(find.byKey(const Key('bg'))),
          const Size(220, 140),
        );
        expect(
          tester.getSize(find.byKey(const Key('bd'))),
          const Size(220, 140),
        );
        expect(
          tester.getSize(find.byKey(const Key('child'))),
          const Size(188, 116),
        );
        expect(
          tester.getTopLeft(find.byKey(const Key('child'))) -
              tester.getTopLeft(find.byType(EcBackdropBox)),
          const Offset(12, 8),
        );
      },
    );

    testWidgets(
      'background mode strictly ignores child and collapses when background is null',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropBox(
                sizeBehavior: .background,
                padding: EdgeInsets.all(10),
                backdrop: SizedBox(key: Key('bd')),
                child: SizedBox(key: Key('child'), width: 80, height: 40),
              ),
            ),
          ),
        );

        expect(tester.getSize(find.byType(EcBackdropBox)), Size.zero);
        expect(tester.getSize(find.byKey(const Key('bd'))), Size.zero);
        expect(tester.getSize(find.byKey(const Key('child'))), Size.zero);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'supports intrinsics, dry layout, and baseline when driven by background',
      (tester) async {
        final boxKey = GlobalKey();
        await tester.pumpWidget(
          _wrap(
            Center(
              child: IntrinsicWidth(
                child: IntrinsicHeight(
                  child: EcBackdropBox(
                    key: boxKey,
                    sizeBehavior: .background,
                    padding: const EdgeInsets.all(10),
                    background: const SizedBox(width: 150, height: 90),
                    child: const SizedBox(width: 40, height: 20),
                  ),
                ),
              ),
            ),
          ),
        );

        final renderBox =
            boxKey.currentContext!.findRenderObject()! as RenderBox;
        expect(renderBox.size, const Size(150, 90));
        expect(
          renderBox.getDryLayout(const BoxConstraints(maxWidth: 300)),
          const Size(150, 90),
        );
        expect(renderBox.getMinIntrinsicWidth(double.infinity), 150);
        expect(renderBox.getMaxIntrinsicWidth(double.infinity), 150);
        expect(renderBox.getMinIntrinsicHeight(double.infinity), 90);
        expect(renderBox.getMaxIntrinsicHeight(double.infinity), 90);

        // Baseline falls back to background when child is null.
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: Row(
                crossAxisAlignment: .baseline,
                textBaseline: .alphabetic,
                children: [
                  EcBackdropBox(
                    sizeBehavior: .background,
                    background: Text('Back', style: TextStyle(fontSize: 16)),
                  ),
                  Text('Ref', style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('updates sizeBehavior dynamically', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropBox(
              sizeBehavior: .child,
              padding: EdgeInsets.all(10),
              background: SizedBox(width: 200, height: 100),
              child: SizedBox(width: 60, height: 30),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(EcBackdropBox)), const Size(80, 50));

      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropBox(
              sizeBehavior: .background,
              padding: EdgeInsets.all(10),
              background: SizedBox(width: 200, height: 100),
              child: SizedBox(width: 60, height: 30),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(EcBackdropBox)), const Size(200, 100));
    });
  });

  group('EcBackdropBox directionality, layout protocols, and lifecycle', () {
    testWidgets('resolves EdgeInsetsDirectional for LTR and RTL changes', (
      tester,
    ) async {
      const box = Center(
        child: EcBackdropBox(
          padding: EdgeInsetsDirectional.only(start: 30, end: 10, top: 5),
          child: SizedBox(key: Key('child'), width: 50, height: 20),
        ),
      );

      await tester.pumpWidget(_wrap(box, textDirection: .ltr));
      expect(
        tester.getTopLeft(find.byKey(const Key('child'))) -
            tester.getTopLeft(find.byType(EcBackdropBox)),
        const Offset(30, 5),
      );

      await tester.pumpWidget(_wrap(box, textDirection: .rtl));
      expect(
        tester.getTopLeft(find.byKey(const Key('child'))) -
            tester.getTopLeft(find.byType(EcBackdropBox)),
        const Offset(10, 5),
      );
    });

    testWidgets('hit-tests child first, then backdrop, then background', (
      tester,
    ) async {
      final hits = <String>[];

      await tester.pumpWidget(
        _wrap(
          Center(
            child: EcBackdropBox(
              padding: const EdgeInsets.all(20),
              background: GestureDetector(
                behavior: .opaque,
                onTap: () => hits.add('background'),
                child: const SizedBox.expand(),
              ),
              backdrop: GestureDetector(
                behavior: .translucent,
                onTap: () => hits.add('backdrop'),
                child: const SizedBox.expand(),
              ),
              child: GestureDetector(
                behavior: .opaque,
                onTap: () => hits.add('child'),
                child: const SizedBox(width: 40, height: 40),
              ),
            ),
          ),
        ),
      );

      final boxTopLeft = tester.getTopLeft(find.byType(EcBackdropBox));

      await tester.tapAt(boxTopLeft + const Offset(40, 40));
      await tester.pump();
      expect(hits, ['child']);

      hits.clear();
      await tester.tapAt(boxTopLeft + const Offset(5, 5));
      await tester.pump();
      expect(hits, ['backdrop']);

      await tester.pumpWidget(
        _wrap(
          Center(
            child: EcBackdropBox(
              padding: const EdgeInsets.all(20),
              background: GestureDetector(
                behavior: .opaque,
                onTap: () => hits.add('background'),
                child: const SizedBox.expand(),
              ),
              backdrop: const IgnorePointer(child: SizedBox.expand()),
              child: GestureDetector(
                behavior: .opaque,
                onTap: () => hits.add('child'),
                child: const SizedBox(width: 40, height: 40),
              ),
            ),
          ),
        ),
      );

      hits.clear();
      await tester.tapAt(boxTopLeft + const Offset(5, 5));
      await tester.pump();
      expect(hits, ['background']);
    });

    testWidgets('supports intrinsics, dry layout, and baseline alignment', (
      tester,
    ) async {
      final boxKey = GlobalKey();
      await tester.pumpWidget(
        _wrap(
          Center(
            child: IntrinsicWidth(
              child: IntrinsicHeight(
                child: EcBackdropBox(
                  key: boxKey,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: const SizedBox(width: 80, height: 30),
                ),
              ),
            ),
          ),
        ),
      );

      final renderBox = boxKey.currentContext!.findRenderObject()! as RenderBox;
      expect(renderBox.size, const Size(104, 46));
      expect(
        renderBox.getDryLayout(const BoxConstraints(maxWidth: 200)),
        const Size(104, 46),
      );
      expect(renderBox.getMinIntrinsicWidth(double.infinity), 104);
      expect(renderBox.getMaxIntrinsicWidth(double.infinity), 104);
      expect(renderBox.getMinIntrinsicHeight(double.infinity), 46);
      expect(renderBox.getMaxIntrinsicHeight(double.infinity), 46);

      await tester.pumpWidget(
        _wrap(
          const Center(
            child: Row(
              crossAxisAlignment: .baseline,
              textBaseline: .alphabetic,
              children: [
                EcBackdropBox(
                  padding: EdgeInsets.only(top: 10),
                  child: Text('Hi', style: TextStyle(fontSize: 16)),
                ),
                Text('There', style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'stopping backdrop controller keeps child, background, and color intact',
      (tester) async {
        final controller = EcBackdropController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          _wrap(
            EcBackdropBox(
              color: const Color(0xFF111827),
              background: const SizedBox(key: Key('bg')),
              backdrop: EcBackdrop.snow(
                controller: controller,
                fadeInDuration: Duration.zero,
                fadeOutDuration: Duration.zero,
              ),
              child: const Text('Foreground'),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byType(RepaintBoundary), findsWidgets);
        expect(find.text('Foreground'), findsOneWidget);
        expect(find.byKey(const Key('bg')), findsOneWidget);

        controller.stop();
        await tester.pumpAndSettle();

        expect(find.text('Foreground'), findsOneWidget);
        expect(find.byKey(const Key('bg')), findsOneWidget);
        expect(find.byType(CustomPaint), findsNothing);
      },
    );

    testWidgets('updates parameters dynamically without errors', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropBox(
              width: 120,
              height: 80,
              color: Color(0xFF0F172A),
              backdrop: EcBackdrop.aurora(speed: 0.0),
              child: Text('One'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(EcBackdropBox)), const Size(120, 80));

      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropBox(
              padding: EdgeInsets.all(10),
              color: Color(0xFF1E293B),
              child: Text('Two'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Two'), findsOneWidget);
      expect(find.byType(EcAuroraBackdrop), findsNothing);
    });

    testWidgets('real backdrops pass taps through to interactive background', (
      tester,
    ) async {
      final backdrops = <String, Widget>{
        'aurora': const EcBackdrop.aurora(speed: 0.0),
        'grid': const EcBackdrop.grid(),
        'vignette': const EcBackdrop.vignette(),
        'blur (tinted)': const EcBackdrop.blur(color: Color(0x330F172A)),
      };

      for (final entry in backdrops.entries) {
        var hits = 0;
        await tester.pumpWidget(
          _wrap(
            Center(
              child: EcBackdropBox(
                width: 200,
                height: 120,
                background: GestureDetector(
                  behavior: .opaque,
                  onTap: () => hits++,
                  child: const SizedBox.expand(),
                ),
                backdrop: entry.value,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tapAt(tester.getCenter(find.byType(EcBackdropBox)));
        await tester.pump();
        expect(
          hits,
          1,
          reason: '${entry.key} must allow hits through to background',
        );
      }
    });

    test('asserts non-negative width and height', () {
      expect(() => EcBackdropBox(width: -1), throwsAssertionError);
      expect(() => EcBackdropBox(height: -1), throwsAssertionError);
    });
  });
}
