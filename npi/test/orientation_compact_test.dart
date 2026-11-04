import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/ui/orientation/widgets/inside_view.dart';

void main() {
  testWidgets(
    'compact rail selects floors from bottom to top and resets zoom',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(844, 390);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: InsideView()));
      await tester.pumpAndSettle();
      final rail = find.byKey(const ValueKey('compact-floor-controls'));
      expect(tester.getSize(rail).width, 64);
      expect(find.text('Planta: Baja'), findsNothing);
      expect(find.text('Restablecer vista'), findsNothing);
      expect(find.text('1. Hall'), findsOneWidget);
      final mapHeight = tester.getSize(find.byType(InteractiveViewer)).height;
      expect(mapHeight, greaterThan(250));
      final sliderRect = tester.getRect(find.byType(Slider));
      await tester.tapAt(Offset(sliderRect.center.dx, sliderRect.top + 24));
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(find.byType(Slider)).value, 6);
      await tester.tapAt(Offset(sliderRect.center.dx, sliderRect.bottom - 24));
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(find.byType(Slider)).value, 0);
      for (var i = 0; i < 7; i++) {
        tester.widget<Slider>(find.byType(Slider)).onChanged!(i.toDouble());
        await tester.pumpAndSettle();
        expect(
          find.image(
            AssetImage('assets/orientation/${orientationFloors[i].asset}'),
          ),
          findsOneWidget,
        );
        expect(
          tester
              .widget<Text>(find.byKey(ValueKey('floor-label-$i')))
              .style!
              .fontWeight,
          FontWeight.bold,
        );
      }
      final controller = tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!;
      final transform = Matrix4.identity()
        ..setEntry(0, 0, 2)
        ..setEntry(1, 1, 2);
      controller.value = transform;
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(find.text('Planta: Quinta'), findsOneWidget);
      expect(controller.value, transform);
      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();
      expect(controller.value, transform);
      await tester.tap(find.byKey(const ValueKey('reset-map-view')));
      await tester.pump();
      expect(controller.value, Matrix4.identity());
      expect(find.byType(Tooltip), findsNothing);
      tester.view.physicalSize = const Size(1024, 768);
      await tester.pumpAndSettle();
      expect(rail, findsNothing);
      expect(find.text('Planta: Quinta'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
