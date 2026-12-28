import 'package:flutter_ec_backdrop/demo.dart';
import 'package:flutter_ec_backdrop_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Desktop gallery preserves surface and expanded state when switching demos',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const EcBackdropExampleApp());
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.byTooltip('Open settings'));
      await tester.pump(const Duration(milliseconds: 32));
      expect(find.text('const EcBackdrop.aurora()'), findsOneWidget);
      expect(find.byType(EcBackdropControllerBar), findsOneWidget);

      await tester.tap(find.byTooltip('Surface: light'));
      await tester.pump(const Duration(milliseconds: 32));

      await tester.scrollUntilVisible(
        find.text('Grid'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Grid'));
      await tester.pump(const Duration(milliseconds: 32));

      expect(find.byTooltip('Close settings'), findsOneWidget);
      expect(find.text('const EcBackdrop.grid()'), findsOneWidget);
      expect(find.byType(EcBackdropControllerBar), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == const Color(0xFFF8FAFC),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Mobile gallery supports custom surface picker and preserves state across drawer switches',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const EcBackdropExampleApp());
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.byTooltip('Open settings'));
      await tester.pump(const Duration(milliseconds: 32));
      expect(find.text('const EcBackdrop.aurora()'), findsOneWidget);

      await tester.tap(find.byTooltip('Surface: custom'));
      await tester.pump(const Duration(milliseconds: 32));
      expect(find.byTooltip('Close color picker'), findsOneWidget);

      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final snowItem = find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Snow'),
      );
      await tester.scrollUntilVisible(
        snowItem,
        300,
        scrollable: find
            .descendant(
              of: find.byType(Drawer),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(snowItem);
      await tester.pump();
      await tester.tap(snowItem);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Snow')),
        findsOneWidget,
      );
      expect(find.byTooltip('Close settings'), findsOneWidget);
      expect(find.text('const EcBackdrop.snow()'), findsOneWidget);
    },
  );
}
