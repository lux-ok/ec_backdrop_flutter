import 'package:flutter/widgets.dart';
import 'package:flutter_ec_backdrop_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Gallery renders and switches between animated and static demos',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const EcBackdropExampleApp());
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Aurora'), findsOneWidget);
      expect(find.byTooltip('Open settings'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Grid'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Grid'));
      await tester.pump();
      expect(find.byTooltip('Open settings'), findsOneWidget);
    },
  );
}
