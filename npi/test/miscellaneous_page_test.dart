// Questi test verificano la navigazione e il ritorno mock delle sezioni Miscellanea.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/miscellaneous/miscellaneous_page.dart';

void main() {
  Future<void> pumpMiscellaneousPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: MiscellaneousPage()));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Asistencia opens its section and the mock gesture returns to services',
    (tester) async {
      await pumpMiscellaneousPage(tester);

      expect(find.text('Vista del sensor'), findsNothing);
      expect(find.text('Detectado'), findsNothing);
      final homeHeaderTop = tester
          .getTopLeft(find.text('¿Qué necesitas hoy?'))
          .dy;

      await tester.tap(find.text('Asistencia'));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Asistencia')).dy,
        closeTo(homeHeaderTop, 1),
      );
      expect(find.text('Secretaría'), findsNWidgets(2));

      await tester.tap(find.text('Becas y SAE').first);
      await tester.pumpAndSettle();
      expect(find.text('Becas y SAE'), findsNWidgets(2));

      await tester.tap(find.text('Simular regreso al inicio'));
      await tester.pumpAndSettle();

      expect(find.text('¿Qué necesitas hoy?'), findsOneWidget);
      expect(find.text('Vista del sensor'), findsNothing);
      expect(find.text('Detectado'), findsNothing);
    },
  );

  testWidgets('Comedor selects its first category and returns home by gesture', (
    tester,
  ) async {
    await pumpMiscellaneousPage(tester);

    await tester.tap(find.text('Cafeteria'));
    await tester.pumpAndSettle();
    expect(find.text('Tostadas'), findsNWidgets(2));
    expect(find.text('Vista del sensor'), findsNothing);

    await tester.tap(find.text('Pizza').first);
    await tester.pumpAndSettle();
    expect(find.text('Pizza'), findsNWidgets(2));
    expect(find.textContaining('Consulta la oferta del día'), findsOneWidget);

    await tester.tap(find.text('Simular gesto para volver'));
    await tester.pumpAndSettle();
    expect(find.text('¿Qué necesitas hoy?'), findsOneWidget);

    await tester.tap(find.text('Cafeteria'));
    await tester.pumpAndSettle();
    expect(find.text('Tostadas'), findsNWidgets(2));
  });
}
