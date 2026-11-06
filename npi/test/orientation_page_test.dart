import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/ui/orientation/orientation_page.dart';
import 'package:npi/ui/orientation/widgets/inside_view.dart';

void main() {
  testWidgets('manual entry navigates through both views', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: OrientationPage(username: null)),
    );
    expect(find.text('Actualizar distancia'), findsNothing);
    await tester.tap(find.text('Vista superior de la ETSIIT'));
    await tester.pumpAndSettle();
    expect(find.text('Planta: Baja'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vista intermedia'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Vista provisional: esta pantalla'),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/orientation/Etsii.jpg')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Ver mapa ETSIIT'));
    await tester.tap(find.text('Ver mapa ETSIIT'));
    await tester.pumpAndSettle();
    expect(find.text('Planta: Baja'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Ver mapa ETSIIT'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Vista superior de la ETSIIT'), findsOneWidget);
  });

  testWidgets('floors preserve the viewport and reset restores it', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: InsideView()));
    await tester.pumpAndSettle();
    expect(find.text('Planta: Baja'), findsOneWidget);
    final controller = tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!;
    final transformed = Matrix4.identity()
      ..setEntry(0, 0, 2)
      ..setEntry(1, 1, 2)
      ..setEntry(0, 3, -50);
    controller.value = transformed;
    for (var i = 0; i < orientationFloors.length; i++) {
      tester.widget<Slider>(find.byType(Slider)).onChanged!(i.toDouble());
      await tester.pumpAndSettle();
      expect(find.text('Planta: ${orientationFloors[i].name}'), findsOneWidget);
      expect(
        find.image(
          AssetImage('assets/orientation/${orientationFloors[i].asset}'),
        ),
        findsOneWidget,
      );
      expect(controller.value, transformed);
    }
    await tester.drag(find.byType(InteractiveViewer), const Offset(-30, -20));
    await tester.pumpAndSettle();
    expect(controller.value, isNot(transformed));
    await tester.tap(find.text('Restablecer vista'));
    await tester.pump();
    expect(controller.value, Matrix4.identity());
  });

  testWidgets('viewer fits portrait and landscape', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final size in [const Size(390, 844), const Size(844, 390)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const MaterialApp(home: InsideView()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        size.width > size.height
            ? find.byKey(const ValueKey('reset-map-view')).hitTestable()
            : find.text('Restablecer vista').hitTestable(),
        findsOneWidget,
      );
    }
  });
}
