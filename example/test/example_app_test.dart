import 'package:flutter_ec_backdrop/flutter_ec_backdrop.dart';
import 'package:flutter_ec_backdrop_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'BirdsBackdropExampleApp supports start, pause, stop, and restart',
    (tester) async {
      await tester.pumpWidget(const BirdsBackdropExampleApp());
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(EcBirdsBackdrop), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      final birdsPaint = find.descendant(
        of: find.byType(EcBirdsBackdrop),
        matching: find.byType(CustomPaint),
      );
      expect(birdsPaint, findsOneWidget);

      await tester.tap(find.text('Pause'));
      await tester.pumpAndSettle();
      expect(birdsPaint, findsOneWidget);

      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle();
      expect(birdsPaint, findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Stop'))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Restart'),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(birdsPaint, findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Stop'))
            .onPressed,
        isNotNull,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Restart'),
            )
            .onPressed,
        isNotNull,
      );

      await tester.tap(find.text('Restart'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(birdsPaint, findsOneWidget);
    },
  );
}
