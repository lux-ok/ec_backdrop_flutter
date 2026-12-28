import 'package:flutter/widgets.dart';
import 'package:flutter_ec_backdrop/flutter_ec_backdrop.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EcBirdsBackdrop', () {
    testWidgets('renders and animates with default parameters', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: .ltr,
          child: SizedBox(width: 400, height: 300, child: EcBackdrop.birds()),
        ),
      );

      expect(find.byType(EcBirdsBackdrop), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 32));
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('supports all built-in shapes and boundary modes', (
      tester,
    ) async {
      for (final shape in EcBirdShape.values) {
        for (final boundary in EcBirdsBoundary.values) {
          await tester.pumpWidget(
            Directionality(
              textDirection: .ltr,
              child: SizedBox(
                width: 320,
                height: 240,
                child: EcBackdrop.birds(
                  birdCount: 24,
                  shape: shape,
                  boundary: boundary,
                  colors: const [Color(0xFF0EA5E9), Color(0xFF6366F1)],
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 16));
          await tester.pump(const Duration(milliseconds: 32));
        }
      }
    });

    testWidgets('exercises spatial hash grid for large flocks', (tester) async {
      for (final boundary in EcBirdsBoundary.values) {
        await tester.pumpWidget(
          Directionality(
            textDirection: .ltr,
            child: SizedBox(
              width: 500,
              height: 400,
              child: EcBackdrop.birds(birdCount: 120, boundary: boundary),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 32));
        await tester.pump(const Duration(milliseconds: 32));
      }
    });

    testWidgets('invokes custom birdPainter with palette colors and flap', (
      tester,
    ) async {
      const palette = [Color(0xFFFF5500), Color(0xFF00AAFF)];
      var drawCount = 0;

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: SizedBox(
            width: 300,
            height: 200,
            child: EcBackdrop.birds(
              birdCount: 12,
              colors: palette,
              birdPainter: (canvas, size, flap, paint) {
                drawCount++;
                expect(size, greaterThan(0.0));
                expect(flap, inInclusiveRange(-1.0, 1.0));
                expect(
                  palette.map((c) => c.toARGB32()),
                  contains(paint.color.toARGB32()),
                );
                canvas.drawCircle(Offset.zero, size * 0.4, paint);
              },
            ),
          ),
        ),
      );

      expect(drawCount, 12);
      await tester.pump(const Duration(milliseconds: 16));
      expect(drawCount, greaterThanOrEqualTo(24));
    });

    testWidgets('runs no active ticker when speed and flapSpeed are zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: .ltr,
          child: SizedBox(
            width: 300,
            height: 200,
            child: EcBackdrop.birds(speed: 0.0, flapSpeed: 0.0),
          ),
        ),
      );

      // Should settle immediately with no scheduled animation frames.
      await tester.pumpAndSettle();
    });

    testWidgets('handles dynamic parameter updates and viewport resize', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: .ltr,
          child: SizedBox(
            width: 300,
            height: 200,
            child: EcBackdrop.birds(
              birdCount: 20,
              colors: [Color(0xFFFFFFFF)],
              shape: .silhouette,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));

      await tester.pumpWidget(
        const Directionality(
          textDirection: .ltr,
          child: SizedBox(
            width: 600,
            height: 450,
            child: EcBackdrop.birds(
              birdCount: 80,
              colors: [Color(0xFFFFFFFF), Color(0xFF94A3B8)],
              shape: .origami,
              boundary: .wrap,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 32));
    });
  });
}
