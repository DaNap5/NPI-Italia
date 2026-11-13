import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/ui/orientation/directions_page.dart';
import 'package:npi/ui/orientation/models/waypoint.dart';
import 'package:npi/ui/orientation/view_models/directions_flow_view_model.dart';
import 'package:npi/ui/orientation/widgets/waypoint_guide.dart';

import 'support/fake_location_repository.dart';

void main() {
  Future<void> openDirections(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DirectionsPage(
                    locationRepository: FakeLocationRepository(
                      FacultyProximity.near,
                    ),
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

  Future<void> next(WidgetTester tester) async {
    final button = find.byTooltip('Siguiente paso');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Finder currentImageText(String label) => find.descendant(
    of: find.byKey(const ValueKey('current-waypoint-image')),
    matching: find.text(label),
  );

  Finder nextImageText(String label) => find.descendant(
    of: find.byKey(const ValueKey('next-waypoint-image')),
    matching: find.text(label),
  );

  testWidgets('photo arrows and direction panel match the guide design', (
    tester,
  ) async {
    Future<void> showStep(List<Waypoint> waypoints, int index) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WaypointGuide(
              waypoints: waypoints,
              currentIndex: index,
              onPrevious: () {},
              onNext: () {},
              onHome: () {},
              distanceMeters: null,
              waypointReached: false,
              automaticValidation: false,
              locationUnavailable: false,
              trackedWaypointName: null,
            ),
          ),
        ),
      );
    }

    void expectPhotoArrow(IconData direction) {
      final image = find.byKey(const ValueKey('current-waypoint-image'));
      final arrow = find.descendant(
        of: image,
        matching: find.byIcon(direction),
      );
      expect(arrow, findsOneWidget);
      expect(tester.widget<Icon>(arrow).size, 76);
      expect(
        find.descendant(
          of: image,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration ==
                    const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
          ),
        ),
        findsOneWidget,
      );
    }

    await showStep(DirectionsFlowViewModel.indoorWaypoints, 0);
    expectPhotoArrow(DirectionsFlowViewModel.indoorWaypoints[0].direction);
    expect(
      find.textContaining('Indicaciones:', findRichText: true),
      findsOneWidget,
    );

    await showStep(DirectionsFlowViewModel.outdoorWaypoints, 0);
    expectPhotoArrow(DirectionsFlowViewModel.outdoorWaypoints[0].direction);
    expect(
      find.textContaining('Indicaciones:', findRichText: true),
      findsOneWidget,
    );

    await showStep(DirectionsFlowViewModel.outdoorWaypoints, 2);
    expectPhotoArrow(DirectionsFlowViewModel.outdoorWaypoints[2].direction);
    expect(find.text('Has llegado a tu destino'), findsOneWidget);
    expect(
      find.textContaining('Indicaciones:', findRichText: true),
      findsNothing,
    );
  });

  testWidgets('distance follows directions and hides without location', (
    tester,
  ) async {
    var advanced = false;

    Future<void> showStep({
      int index = 0,
      bool automaticValidation = true,
      bool locationUnavailable = false,
      bool waypointReached = false,
      double? distanceMeters,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WaypointGuide(
              waypoints: DirectionsFlowViewModel.outdoorWaypoints,
              currentIndex: index,
              onPrevious: () {},
              onNext: () => advanced = true,
              onHome: () {},
              distanceMeters: distanceMeters,
              waypointReached: waypointReached,
              automaticValidation: automaticValidation,
              locationUnavailable: locationUnavailable,
              trackedWaypointName: 'Siguiente punto',
            ),
          ),
        ),
      );
    }

    await showStep(distanceMeters: 123.6);
    final directions = find.textContaining('Indicaciones:', findRichText: true);
    final distance = find.text('124m hasta llegar');
    expect(distance, findsOneWidget);
    expect(
      tester.getTopLeft(directions).dy,
      lessThan(tester.getTopLeft(distance).dy),
    );
    expect(find.textContaining('Siguiente punto'), findsNothing);

    await showStep();
    expect(find.text('Calculando distancia...'), findsOneWidget);

    await showStep(distanceMeters: 0, waypointReached: true);
    expect(find.text('Has llegado a Siguiente punto'), findsOneWidget);

    await showStep(locationUnavailable: true);
    expect(find.text('Navegación manual'), findsNothing);
    expect(find.text('Calculando distancia...'), findsNothing);
    expect(find.text('124m hasta llegar'), findsNothing);
    await tester.tap(find.byTooltip('Siguiente paso'));
    expect(advanced, isTrue);

    await showStep(index: 2, locationUnavailable: true);
    expect(find.text('Has llegado a tu destino'), findsOneWidget);
    expect(find.text('Navegación manual'), findsNothing);

    await showStep(automaticValidation: false, distanceMeters: 123.6);
    expect(find.text('124m hasta llegar'), findsNothing);
  });

  testWidgets('indoor guide advances, retreats and returns Home', (
    tester,
  ) async {
    await openDirections(tester);
    await tester.tap(find.text('Dentro de la facultad'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Puerta de la facultad'), 100);
    await tester.tap(find.text('Puerta de la facultad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sí'));
    await tester.pumpAndSettle();

    expect(currentImageText('Puerta 2.7'), findsOneWidget);
    expect(
      nextImageText('Lugar entre el Aula 2.7 y puerta facultad'),
      findsOneWidget,
    );
    expect(find.byTooltip('Paso anterior'), findsNothing);

    await next(tester);
    expect(
      currentImageText('Lugar entre el Aula 2.7 y puerta facultad'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Paso anterior'));
    await tester.pumpAndSettle();
    expect(currentImageText('Puerta 2.7'), findsOneWidget);

    await next(tester);
    await next(tester);
    expect(currentImageText('Puerta facultad'), findsOneWidget);
    expect(find.byKey(const ValueKey('next-waypoint-image')), findsNothing);
    expect(find.byTooltip('Siguiente paso'), findsNothing);
    expect(find.text('Has llegado a tu destino'), findsOneWidget);

    await tester.ensureVisible(find.text('Volver a pantalla de inicio'));
    await tester.tap(find.text('Volver a pantalla de inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir rutas'), findsOneWidget);
    expect(find.byType(DirectionsPage), findsNothing);
  });

  testWidgets('outdoor guide starts at the entrance and ends at auxiliary', (
    tester,
  ) async {
    await openDirections(tester);
    await tester.tap(find.text('Fuera de la facultad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edificio auxiliar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya estoy en la Entrada'));
    await tester.pumpAndSettle();

    expect(currentImageText('Puerta facultad'), findsOneWidget);
    expect(
      nextImageText(
        'Lugar entre la puerta de la facultad y el edificio auxiliar',
      ),
      findsOneWidget,
    );
    await next(tester);
    await next(tester);
    expect(currentImageText('Puerta edificio Auxiliar'), findsOneWidget);
    expect(find.text('Has llegado a tu destino'), findsOneWidget);
  });

  testWidgets('combined guide shows the entrance once and continues outside', (
    tester,
  ) async {
    await openDirections(tester);
    await tester.tap(find.text('Fuera de la facultad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edificio auxiliar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Llévame a la Entrada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sí'));
    await tester.pumpAndSettle();

    expect(currentImageText('Puerta 2.7'), findsOneWidget);
    await next(tester);
    await next(tester);
    expect(currentImageText('Puerta facultad'), findsOneWidget);
    expect(find.text('Puerta facultad'), findsOneWidget);
    expect(
      nextImageText(
        'Lugar entre la puerta de la facultad y el edificio auxiliar',
      ),
      findsOneWidget,
    );
    expect(find.text('Has llegado a tu destino'), findsNothing);

    await next(tester);
    await next(tester);
    expect(currentImageText('Puerta edificio Auxiliar'), findsOneWidget);
    expect(find.text('Has llegado a tu destino'), findsOneWidget);
  });

  testWidgets('next waypoint returns the guide to the top on a small screen', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(390, 400);
    tester.view.devicePixelRatio = 1;

    await openDirections(tester);
    await tester.tap(find.text('Dentro de la facultad'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Puerta de la facultad'), 100);
    await tester.tap(find.text('Puerta de la facultad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sí'));
    await tester.pumpAndSettle();

    final nextButton = find.byTooltip('Siguiente paso');
    await tester.ensureVisible(nextButton);
    await tester.pumpAndSettle();
    final scrollable = find.descendant(
      of: find.byType(WaypointGuide),
      matching: find.byType(Scrollable),
    );
    expect(
      tester.state<ScrollableState>(scrollable).position.pixels,
      greaterThan(0),
    );

    await tester.tap(nextButton);
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(scrollable).position.pixels, 0);
    expect(
      currentImageText('Lugar entre el Aula 2.7 y puerta facultad')
          .hitTestable(),
      findsOneWidget,
    );
  });
}
