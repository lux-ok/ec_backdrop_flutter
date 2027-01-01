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
  group('EcBackdropContainer sizing (Container parity)', () {
    testWidgets(
      'expands to fill bounded loose parent when child and background are null',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropContainer(
                color: Color(0xFF0B1120),
                backdrop: SizedBox(key: Key('bd')),
              ),
            ),
            width: 300,
            height: 180,
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropContainer)),
          const Size(300, 180),
        );
        expect(
          tester.getSize(find.byKey(const Key('bd'))),
          const Size(300, 180),
        );
      },
    );

    testWidgets(
      'collapses unbounded axes safely and fills bounded width in Column',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Column(
              children: [
                EcBackdropContainer(
                  height: 100,
                  color: Color(0xFF0B1120),
                  backdrop: SizedBox(key: Key('bd')),
                ),
                EcBackdropContainer(color: Color(0xFF1E293B)),
              ],
            ),
            width: 320,
            height: 240,
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropContainer).first),
          const Size(320, 100),
        );
        expect(
          tester.getSize(find.byKey(const Key('bd'))),
          const Size(320, 100),
        );
        expect(
          tester.getSize(find.byType(EcBackdropContainer).last),
          const Size(320, 0),
        );
      },
    );

    testWidgets(
      'aligns child inside padded interior and expands bounded axes',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropContainer(
                alignment: AlignmentDirectional.bottomEnd,
                padding: EdgeInsets.fromLTRB(10, 8, 12, 14),
                color: Color(0xFF0B1120),
                child: SizedBox(key: Key('child'), width: 40, height: 20),
              ),
            ),
            width: 200,
            height: 120,
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropContainer)),
          const Size(200, 120),
        );
        expect(
          tester.getBottomRight(find.byKey(const Key('child'))) -
              tester.getTopLeft(find.byType(EcBackdropContainer)),
          const Offset(200 - 12, 120 - 14),
        );

        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropContainer(
                alignment: AlignmentDirectional.bottomEnd,
                padding: EdgeInsets.fromLTRB(10, 8, 12, 14),
                color: Color(0xFF0B1120),
                child: SizedBox(key: Key('child'), width: 40, height: 20),
              ),
            ),
            textDirection: .rtl,
            width: 200,
            height: 120,
          ),
        );

        expect(
          tester.getBottomLeft(find.byKey(const Key('child'))) -
              tester.getTopLeft(find.byType(EcBackdropContainer)),
          const Offset(10, 120 - 14),
        );
      },
    );

    testWidgets('combines constraints with explicit width and height', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropContainer(
              constraints: BoxConstraints(
                minWidth: 100,
                maxWidth: 200,
                minHeight: 60,
                maxHeight: 120,
              ),
              width: 150,
              child: SizedBox(width: 20, height: 20),
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(EcBackdropContainer)),
        const Size(150, 60),
      );
    });
  });

  group('EcBackdropContainer sizeBehavior', () {
    testWidgets(
      'fallback sizes to background in Center and Column when child is null',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropContainer(
                padding: EdgeInsets.all(20),
                background: SizedBox(key: Key('bg'), width: 220, height: 120),
                backdrop: SizedBox(key: Key('bd')),
              ),
            ),
            width: 360,
            height: 240,
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropContainer)),
          const Size(220, 120),
        );
        expect(
          tester.getSize(find.byKey(const Key('bg'))),
          const Size(220, 120),
        );
        expect(
          tester.getSize(find.byKey(const Key('bd'))),
          const Size(220, 120),
        );

        await tester.pumpWidget(
          _wrap(
            const Column(
              children: [
                EcBackdropContainer(
                  background: SizedBox(key: Key('bg'), width: 180, height: 90),
                  backdrop: SizedBox(key: Key('bd')),
                ),
              ],
            ),
            width: 320,
            height: 240,
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropContainer)),
          const Size(180, 90),
        );
        expect(
          tester.getSize(find.byKey(const Key('bd'))),
          const Size(180, 90),
        );
      },
    );

    testWidgets(
      'child mode ignores background and follows empty Container sizing when child is null',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropContainer(
                sizeBehavior: .child,
                background: SizedBox(key: Key('bg'), width: 180, height: 90),
                backdrop: SizedBox(key: Key('bd')),
              ),
            ),
            width: 300,
            height: 200,
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropContainer)),
          const Size(300, 200),
        );
        expect(
          tester.getSize(find.byKey(const Key('bg'))),
          const Size(300, 200),
        );

        await tester.pumpWidget(
          _wrap(
            const Column(
              children: [
                EcBackdropContainer(
                  sizeBehavior: .child,
                  background: SizedBox(key: Key('bg'), width: 180, height: 90),
                ),
              ],
            ),
            width: 320,
            height: 240,
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropContainer)),
          const Size(320, 0),
        );
        expect(tester.getSize(find.byKey(const Key('bg'))), const Size(320, 0));
      },
    );

    testWidgets(
      'background mode sizes to background and aligns child within padded interior',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            Center(
              child: EcBackdropContainer(
                sizeBehavior: .background,
                alignment: AlignmentDirectional.bottomStart,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: .antiAlias,
                background: const SizedBox(
                  key: Key('bg'),
                  width: 300,
                  height: 180,
                ),
                backdrop: const SizedBox(key: Key('bd')),
                child: const SizedBox(key: Key('child'), width: 60, height: 24),
              ),
            ),
            width: 400,
            height: 300,
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropContainer)),
          const Size(300, 180),
        );
        expect(
          tester.getSize(find.byKey(const Key('bg'))),
          const Size(300, 180),
        );
        expect(
          tester.getSize(find.byKey(const Key('bd'))),
          const Size(300, 180),
        );
        expect(
          tester.getBottomLeft(find.byKey(const Key('child'))) -
              tester.getTopLeft(find.byType(EcBackdropContainer)),
          const Offset(16, 180 - 16),
        );
      },
    );

    testWidgets(
      'background mode falls back to empty Container sizing when background is null',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: EcBackdropContainer(
                sizeBehavior: .background,
                alignment: Alignment.center,
                padding: EdgeInsets.all(10),
                backdrop: SizedBox(key: Key('bd')),
                child: SizedBox(key: Key('child'), width: 60, height: 30),
              ),
            ),
            width: 260,
            height: 160,
          ),
        );

        expect(
          tester.getSize(find.byType(EcBackdropContainer)),
          const Size(260, 160),
        );
        expect(
          tester.getSize(find.byKey(const Key('bd'))),
          const Size(260, 160),
        );
        expect(
          tester.getCenter(find.byKey(const Key('child'))),
          tester.getCenter(find.byType(EcBackdropContainer)),
        );
      },
    );

    testWidgets(
      'supports intrinsics, dry layout, baseline, and dynamic sizeBehavior updates',
      (tester) async {
        final containerKey = GlobalKey();
        await tester.pumpWidget(
          _wrap(
            Center(
              child: IntrinsicWidth(
                child: IntrinsicHeight(
                  child: EcBackdropContainer(
                    key: containerKey,
                    sizeBehavior: .background,
                    padding: const EdgeInsets.all(12),
                    background: const SizedBox(width: 180, height: 100),
                    child: const SizedBox(width: 40, height: 20),
                  ),
                ),
              ),
            ),
          ),
        );

        final renderBox =
            containerKey.currentContext!.findRenderObject()! as RenderBox;
        expect(renderBox.size, const Size(180, 100));
        expect(
          renderBox.getDryLayout(const BoxConstraints(maxWidth: 300)),
          const Size(180, 100),
        );
        expect(renderBox.getMinIntrinsicWidth(double.infinity), 180);
        expect(renderBox.getMaxIntrinsicWidth(double.infinity), 180);
        expect(renderBox.getMinIntrinsicHeight(double.infinity), 100);
        expect(renderBox.getMaxIntrinsicHeight(double.infinity), 100);

        await tester.pumpWidget(
          _wrap(
            Center(
              child: EcBackdropContainer(
                key: containerKey,
                sizeBehavior: .child,
                padding: const EdgeInsets.all(12),
                background: const SizedBox(width: 180, height: 100),
                child: const SizedBox(width: 40, height: 20),
              ),
            ),
          ),
        );
        expect(renderBox.size, const Size(64, 44));

        await tester.pumpWidget(
          _wrap(
            const Center(
              child: Row(
                crossAxisAlignment: .baseline,
                textBaseline: .alphabetic,
                children: [
                  EcBackdropContainer(
                    sizeBehavior: .background,
                    alignment: Alignment.bottomCenter,
                    padding: EdgeInsets.only(bottom: 8),
                    background: SizedBox(width: 80, height: 60),
                    child: Text('Hi', style: TextStyle(fontSize: 16)),
                  ),
                  Text('There', style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('EcBackdropContainer decoration, clipping, margin, and transform', () {
    testWidgets(
      'accounts for decoration border padding, paints foregroundDecoration, and clips hit-tests',
      (tester) async {
        var childHits = 0;

        await tester.pumpWidget(
          _wrap(
            Center(
              child: EcBackdropContainer(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  color: Color(0xFF0F172A),
                  shape: .circle,
                  border: Border.fromBorderSide(
                    BorderSide(color: Color(0xFF38BDF8), width: 6),
                  ),
                ),
                foregroundDecoration: const BoxDecoration(
                  shape: .circle,
                  border: Border.fromBorderSide(
                    BorderSide(color: Color(0xFFFFFFFF), width: 2),
                  ),
                ),
                clipBehavior: .antiAlias,
                backdrop: const EcBackdrop.aurora(speed: 0.0),
                child: GestureDetector(
                  behavior: .opaque,
                  onTap: () => childHits++,
                  child: const SizedBox.expand(key: Key('child')),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester.getSize(find.byKey(const Key('child'))),
          const Size(108, 108),
        );

        final topLeft = tester.getTopLeft(find.byType(EcBackdropContainer));
        // Far corner is outside the inscribed circle clip.
        await tester.tapAt(topLeft + const Offset(2, 2));
        await tester.pump();
        expect(childHits, 0);

        // Center is inside the circle.
        await tester.tapAt(topLeft + const Offset(60, 60));
        await tester.pump();
        expect(childHits, 1);
      },
    );

    testWidgets('applies margin and transform only when provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: EcBackdropContainer(
              width: 100,
              height: 60,
              color: Color(0xFF0B1120),
              child: Text('Plain'),
            ),
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(EcBackdropContainer),
          matching: find.byType(Padding),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(EcBackdropContainer),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );

      await tester.pumpWidget(
        _wrap(
          Center(
            child: EcBackdropContainer(
              width: 100,
              height: 60,
              margin: const EdgeInsets.all(12),
              transform: Matrix4.translationValues(10, 0, 0),
              transformAlignment: Alignment.center,
              color: const Color(0xFF0B1120),
              child: const Text('Styled'),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(EcBackdropContainer)),
        const Size(124, 84),
      );
      expect(
        find.descendant(
          of: find.byType(EcBackdropContainer),
          matching: find.byType(Padding),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(EcBackdropContainer),
          matching: find.byType(Transform),
        ),
        findsOneWidget,
      );
    });
  });

  group(
    'EcBackdropContainer protocols, controller, updates, and assertions',
    () {
      testWidgets('supports intrinsics, dry layout, and baseline', (
        tester,
      ) async {
        final containerKey = GlobalKey();
        await tester.pumpWidget(
          _wrap(
            Center(
              child: IntrinsicWidth(
                child: IntrinsicHeight(
                  child: EcBackdropContainer(
                    key: containerKey,
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFF0B1120),
                      border: Border.fromBorderSide(BorderSide(width: 2)),
                    ),
                    child: const SizedBox(width: 60, height: 24),
                  ),
                ),
              ),
            ),
          ),
        );

        final renderBox =
            containerKey.currentContext!.findRenderObject()! as RenderBox;
        expect(renderBox.size, const Size(84, 48));
        expect(
          renderBox.getDryLayout(const BoxConstraints(maxWidth: 200)),
          const Size(84, 48),
        );
        expect(renderBox.getMinIntrinsicWidth(double.infinity), 84);
        expect(renderBox.getMaxIntrinsicWidth(double.infinity), 84);
        expect(renderBox.getMinIntrinsicHeight(double.infinity), 48);
        expect(renderBox.getMaxIntrinsicHeight(double.infinity), 48);

        await tester.pumpWidget(
          _wrap(
            const Center(
              child: Row(
                crossAxisAlignment: .baseline,
                textBaseline: .alphabetic,
                children: [
                  EcBackdropContainer(
                    alignment: Alignment.bottomCenter,
                    height: 60,
                    padding: EdgeInsets.only(bottom: 8),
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
        'stopping backdrop controller preserves container decoration and child',
        (tester) async {
          final controller = EcBackdropController();
          addTearDown(controller.dispose);

          await tester.pumpWidget(
            _wrap(
              EcBackdropContainer(
                decoration: BoxDecoration(
                  color: const Color(0xFF0B1120),
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: .antiAlias,
                backdrop: EcBackdrop.starfield(
                  controller: controller,
                  fadeInDuration: Duration.zero,
                  fadeOutDuration: Duration.zero,
                ),
                child: const Text('Card'),
              ),
            ),
          );

          await tester.pump(const Duration(milliseconds: 16));
          expect(find.text('Card'), findsOneWidget);
          expect(find.byType(CustomPaint), findsOneWidget);

          controller.stop();
          await tester.pumpAndSettle();

          expect(find.text('Card'), findsOneWidget);
          expect(find.byType(CustomPaint), findsNothing);
        },
      );

      testWidgets(
        'toggles color, decoration, clipBehavior, and slots cleanly',
        (tester) async {
          await tester.pumpWidget(
            _wrap(
              const EcBackdropContainer(
                color: Color(0xFF0B1120),
                background: SizedBox(key: Key('bg')),
                backdrop: EcBackdrop.aurora(speed: 0.0),
                child: Text('A'),
              ),
            ),
          );
          await tester.pumpAndSettle();

          await tester.pumpWidget(
            _wrap(
              EcBackdropContainer(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x55FFFFFF)),
                ),
                clipBehavior: .antiAlias,
                child: const Text('B'),
              ),
            ),
          );
          await tester.pumpAndSettle();

          await tester.pumpWidget(
            _wrap(
              const EcBackdropContainer(
                color: Color(0xFF0F172A),
                child: Text('C'),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('C'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'real backdrops pass taps through to interactive background',
        (tester) async {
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
                  child: EcBackdropContainer(
                    width: 200,
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: .antiAlias,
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

            await tester.tapAt(
              tester.getCenter(find.byType(EcBackdropContainer)),
            );
            await tester.pump();
            expect(
              hits,
              1,
              reason: '${entry.key} must allow hits through to background',
            );
          }
        },
      );

      test('enforces Container assertions', () {
        expect(
          () => EcBackdropContainer(
            color: const Color(0xFF000000),
            decoration: const BoxDecoration(),
          ),
          throwsAssertionError,
        );
        expect(
          () => EcBackdropContainer(clipBehavior: .antiAlias),
          throwsAssertionError,
        );
        expect(() => EcBackdropContainer(width: -1), throwsAssertionError);
        expect(() => EcBackdropContainer(height: -1), throwsAssertionError);
      });
    },
  );
}
