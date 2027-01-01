import 'package:ec_backdrop_flutter/ec_backdrop_flutter.dart';
import 'package:ec_backdrop_flutter_demo/widgets.dart';
import 'package:ec_backdrop_flutter_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Desktop gallery preserves brightness, pattern, and expanded state when switching demos',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const EcBackdropExampleApp());
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.byTooltip('Open settings'));
      await tester.pump(const Duration(milliseconds: 32));
      expect(find.text('const EcBackdrop.aurora()'), findsOneWidget);
      expect(find.byType(EcBackdropControllerBar), findsOneWidget);

      await tester.tap(find.byTooltip('Brightness: dark'));
      await tester.pump(const Duration(milliseconds: 32));
      await tester.tap(find.byTooltip('Background pattern: off'));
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
      expect(find.byTooltip('Brightness: light'), findsOneWidget);
      expect(find.byTooltip('Background pattern: on'), findsOneWidget);
      expect(
        tester
            .widget<EcBackdropBox>(find.byType(EcBackdropBox))
            .color!
            .computeLuminance(),
        greaterThan(0.5),
      );
    },
  );

  testWidgets(
    'Mobile gallery supports ColorScheme palette picker and preserves state across drawer switches',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const EcBackdropExampleApp());
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.byTooltip('Open settings'));
      await tester.pump(const Duration(milliseconds: 32));
      expect(find.text('const EcBackdrop.aurora()'), findsOneWidget);

      await tester.tap(find.byTooltip('Background color'));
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

  testWidgets(
    'iPad rotation resizes EcBackdropDemoFrame and preserves open settings and brightness',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(768, 1024));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const EcBackdropExampleApp());
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.byTooltip('Open settings'));
      await tester.pump(const Duration(milliseconds: 32));
      await tester.tap(find.byTooltip('Brightness: dark'));
      await tester.pump(const Duration(milliseconds: 32));

      expect(
        tester.getSize(find.byType(EcBackdropDemoFrame)),
        const Size(547, 1024),
      );
      expect(find.byTooltip('Close settings'), findsOneWidget);
      expect(find.text('const EcBackdrop.aurora()'), findsOneWidget);
      expect(find.byTooltip('Brightness: light'), findsOneWidget);

      // Rotate to landscape (1024x768).
      await tester.binding.setSurfaceSize(const Size(1024, 768));
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        tester.getSize(find.byType(EcBackdropDemoFrame)),
        const Size(803, 768),
      );
      expect(find.byTooltip('Close settings'), findsOneWidget);
      expect(find.text('const EcBackdrop.aurora()'), findsOneWidget);
      expect(find.byTooltip('Brightness: light'), findsOneWidget);

      // Rotate back to portrait (768x1024).
      await tester.binding.setSurfaceSize(const Size(768, 1024));
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        tester.getSize(find.byType(EcBackdropDemoFrame)),
        const Size(547, 1024),
      );
      expect(find.byTooltip('Close settings'), findsOneWidget);
      expect(find.text('const EcBackdrop.aurora()'), findsOneWidget);
      expect(find.byTooltip('Brightness: light'), findsOneWidget);
    },
  );

  testWidgets(
    'Shared controller auto-starts when switching to another animated effect after pause or stop',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const EcBackdropExampleApp());
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('running'), findsOneWidget);

      // Pause Aurora, switch to Snow -> auto-starts.
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      expect(find.text('paused'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Snow'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Snow'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('running'), findsOneWidget);

      // Stop Snow, switch back to Aurora -> auto-starts.
      await tester.tap(find.byTooltip('Stop'));
      await tester.pumpAndSettle();
      expect(find.text('stopped'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Aurora'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Aurora'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('running'), findsOneWidget);

      // Stop Aurora -> switch to static Grid -> switch to Snow -> auto-starts.
      await tester.tap(find.byTooltip('Stop'));
      await tester.pumpAndSettle();
      expect(find.text('stopped'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Grid'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Grid'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(EcBackdropControllerBar), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Snow'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Snow'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(EcBackdropControllerBar), findsOneWidget);
      expect(find.text('running'), findsOneWidget);
    },
  );
}
