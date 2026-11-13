import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/ui/orientation/directions_page.dart';

import 'support/fake_location_repository.dart';

void main() {
  Future<void> openDirections(
    WidgetTester tester, {
    FacultyProximity proximity = FacultyProximity.near,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DirectionsPage(
                    locationRepository: FakeLocationRepository(proximity),
                  ),
                ),
              ),
              child: const Text('Abrir rutas'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir rutas'));
    await tester.pumpAndSettle();
  }

  testWidgets('inside destination reaches the near branch', (tester) async {
    await openDirections(tester);
    await tester.tap(find.text('Dentro de la facultad'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Secretaría'));
    await tester.pumpAndSettle();
    expect(find.text('Puerta de la facultad'), findsOneWidget);

    await tester.tap(find.text('Puerta de la facultad'));
    await tester.pumpAndSettle();
    expect(find.text('¿Estás en el aula 2.7?'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Puerta de la facultad'), findsOneWidget);

    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(
      find.text('¿El sitio está dentro o fuera de la facultad?'),
      findsOneWidget,
    );
  });

  testWidgets(
    'question choices use large shared-color buttons on narrow screens',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await openDirections(tester);
      final button = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('Dentro de la facultad'),
          matching: find.byType(FilledButton),
        ),
      );
      final rect = tester.getRect(
        find.ancestor(
          of: find.text('Dentro de la facultad'),
          matching: find.byType(FilledButton),
        ),
      );

      expect(
        button.style!.backgroundColor!.resolve({}),
        const Color(0xFF1E88E5),
      );
      expect(rect.height, greaterThanOrEqualTo(84));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('working destinations are highlighted over inactive choices', (
    tester,
  ) async {
    await openDirections(tester);
    await tester.tap(find.text('Dentro de la facultad'));
    await tester.pumpAndSettle();

    Color buttonColor(String label) {
      final button = find.ancestor(
        of: find.text(label),
        matching: find.byType(FilledButton),
      );
      return tester
          .widget<FilledButton>(button)
          .style!
          .backgroundColor!
          .resolve({})!;
    }

    expect(buttonColor('Secretaría'), const Color(0xFFBBDEFB));
    await tester.ensureVisible(find.text('Puerta de la facultad'));
    expect(buttonColor('Puerta de la facultad'), const Color(0xFF0D47A1));

    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fuera de la facultad'));
    await tester.pumpAndSettle();
    expect(buttonColor('CSIRC'), const Color(0xFFBBDEFB));
    expect(buttonColor('Edificio auxiliar'), const Color(0xFF0D47A1));
  });

  testWidgets('unavailable GPS can reach the far branch and close to Home', (
    tester,
  ) async {
    await openDirections(tester, proximity: FacultyProximity.unavailable);
    await tester.tap(find.text('Dentro de la facultad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Puerta de la facultad'));
    await tester.pumpAndSettle();
    expect(find.text('Estoy en la ETSIIT'), findsOneWidget);
    await tester.tap(find.text('Estoy lejos de la ETSIIT'));
    await tester.pumpAndSettle();
    expect(find.text('Google Maps: ETSIIT'), findsOneWidget);

    await tester.tap(find.text('Google Maps: ETSIIT'));
    await tester.pumpAndSettle();
    expect(find.text('Google Maps: ETSIIT'), findsOneWidget);

    await tester.tap(find.byTooltip('Volver a inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir rutas'), findsOneWidget);
    expect(find.byType(DirectionsPage), findsNothing);
  });

  testWidgets('outside destination shares the location branch', (tester) async {
    await openDirections(tester, proximity: FacultyProximity.unavailable);
    await tester.tap(find.text('Fuera de la facultad'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('CSIRC'));
    await tester.pumpAndSettle();
    expect(find.text('Edificio auxiliar'), findsOneWidget);

    await tester.tap(find.text('Edificio auxiliar'));
    await tester.pumpAndSettle();
    expect(find.text('Ya estoy en la Entrada'), findsOneWidget);

    await tester.tap(find.text('Llévame a la Entrada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estoy lejos de la ETSIIT'));
    await tester.pumpAndSettle();
    expect(find.text('Google Maps: Edificio auxiliar'), findsOneWidget);
  });
}
