import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/data/services/location_service.dart';
import 'package:npi/ui/orientation/directions_page.dart';
import 'package:npi/ui/orientation/models/waypoint.dart';
import 'package:npi/ui/orientation/view_models/directions_flow_view_model.dart';

class ControlledLocationRepository extends LocationRepository {
  ControlledLocationRepository() : super(GeolocatorLocationService());

  final List<Completer<WaypointProximity>> checks = [];

  @override
  Future<FacultyProximity> checkFacultyProximity() async =>
      FacultyProximity.near;

  @override
  Future<WaypointProximity> checkWaypointProximity(Waypoint waypoint) {
    final check = Completer<WaypointProximity>();
    checks.add(check);
    return check.future;
  }

  void complete(int index, {required bool reached}) {
    checks[index].complete(
      WaypointProximity(
        distanceMeters: reached ? 20 : 100,
        accuracyMeters: 10,
        reached: reached,
      ),
    );
  }

  void completeUnavailable(int index) {
    checks[index].complete(const WaypointProximity.unavailable());
  }
}

void main() {
  Future<void> openOutdoorGuide(
    WidgetTester tester,
    ControlledLocationRepository repository,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      DirectionsPage(locationRepository: repository),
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
    await tester.tap(find.text('Fuera de la facultad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edificio auxiliar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya estoy en la Entrada'));
    await tester.pump();
  }

  testWidgets('manual next works during a slow GPS request', (tester) async {
    final repository = ControlledLocationRepository();
    await openOutdoorGuide(tester, repository);
    expect(repository.checks, hasLength(1));

    await tester.pump(const Duration(seconds: 4));
    expect(repository.checks, hasLength(1));
    repository.complete(0, reached: false);
    await tester.pumpAndSettle();
    expect(find.text('¿Has llegado?'), findsNothing);
    expect(find.text('100m hasta llegar'), findsOneWidget);

    await tester.tap(find.byTooltip('Siguiente paso'));
    await tester.pump();
    expect(repository.checks, hasLength(2));
    expect(
      find.text('Lugar entre la puerta de la facultad y el edificio auxiliar'),
      findsWidgets,
    );
  });

  testWidgets('arrival asks once and Yes advances without repeating', (
    tester,
  ) async {
    final repository = ControlledLocationRepository();
    await openOutdoorGuide(tester, repository);
    repository.complete(0, reached: true);
    await tester.pump();
    await tester.pump();
    expect(find.text('¿Has llegado?'), findsOneWidget);

    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    expect(repository.checks, hasLength(2));
    repository.complete(1, reached: true);
    await tester.pump();
    expect(find.text('¿Has llegado?'), findsNothing);

    await tester.tap(find.byTooltip('Siguiente paso'));
    await tester.pump();
    expect(repository.checks, hasLength(3));
    await tester.tap(find.byTooltip('Paso anterior'));
    await tester.pump();
    expect(repository.checks, hasLength(4));
    repository.complete(3, reached: true);
    await tester.pump();
    expect(find.text('¿Has llegado?'), findsNothing);

    await tester.tap(find.byTooltip('Siguiente paso'));
    await tester.pump();
    repository.complete(4, reached: true);
    await tester.pump();
    await tester.pump();
    expect(find.text('¿Has llegado?'), findsOneWidget);
    await tester.tap(find.text('Sí'));
    await tester.pumpAndSettle();
    expect(find.text('Has llegado a tu destino'), findsOneWidget);
    expect(find.text('¿Has llegado?'), findsNothing);
  });

  testWidgets('dismissing final arrival stays and does not prompt again', (
    tester,
  ) async {
    final repository = ControlledLocationRepository();
    await openOutdoorGuide(tester, repository);
    await tester.tap(find.byTooltip('Siguiente paso'));
    await tester.pump();
    await tester.tap(find.byTooltip('Siguiente paso'));
    await tester.pump();
    expect(find.text('Has llegado a tu destino'), findsOneWidget);
    repository.complete(2, reached: true);
    await tester.pump();
    await tester.pump();
    expect(find.text('¿Has llegado?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('¿Has llegado?'), findsNothing);
    expect(find.text('Has llegado a tu destino'), findsOneWidget);

    await tester.tap(find.byTooltip('Paso anterior'));
    await tester.pump();
    await tester.tap(find.byTooltip('Siguiente paso'));
    await tester.pump();
    repository.complete(4, reached: true);
    await tester.pump();
    expect(find.text('¿Has llegado?'), findsNothing);
  });

  testWidgets('confirming arrival on the final step returns Home', (
    tester,
  ) async {
    final repository = ControlledLocationRepository();
    await openOutdoorGuide(tester, repository);
    await tester.tap(find.byTooltip('Siguiente paso'));
    await tester.pump();
    await tester.tap(find.byTooltip('Siguiente paso'));
    await tester.pump();
    repository.complete(2, reached: true);
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Sí'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir rutas'), findsOneWidget);
    expect(find.byType(DirectionsPage), findsNothing);
  });

  testWidgets('unavailable GPS leaves manual next enabled', (tester) async {
    final repository = ControlledLocationRepository();
    await openOutdoorGuide(tester, repository);
    repository.completeUnavailable(0);
    await tester.pumpAndSettle();
    expect(find.text('¿Has llegado?'), findsNothing);
    await tester.tap(find.byTooltip('Siguiente paso'));
    await tester.pump();
    expect(repository.checks, hasLength(2));
  });

  testWidgets('late result from an earlier step is ignored', (tester) async {
    final repository = ControlledLocationRepository();
    final viewModel = DirectionsFlowViewModel(locationRepository: repository);
    viewModel.chooseDestinationArea(inside: false);
    viewModel.chooseAuxiliaryBuilding();
    viewModel.startGuideFromEntrance();
    viewModel.nextWaypoint();
    expect(repository.checks, hasLength(2));
    repository.complete(0, reached: true);
    await tester.pump();
    expect(viewModel.pendingArrivalWaypointIndex, isNull);
    repository.complete(1, reached: true);
    await tester.pump();
    expect(viewModel.pendingArrivalWaypointIndex, 2);
    viewModel.dispose();
  });

  testWidgets('combined route starts GPS prompts only outdoors', (
    tester,
  ) async {
    final repository = ControlledLocationRepository();
    final viewModel = DirectionsFlowViewModel(locationRepository: repository);
    viewModel.chooseDestinationArea(inside: false);
    viewModel.chooseAuxiliaryBuilding();
    await viewModel.checkLocation();
    viewModel.startGuideFromClassroom();
    expect(repository.checks, isEmpty);
    viewModel.nextWaypoint();
    viewModel.nextWaypoint();
    expect(repository.checks, isEmpty);
    viewModel.nextWaypoint();
    expect(repository.checks, hasLength(1));
    repository.complete(0, reached: true);
    await tester.pump();
    expect(viewModel.pendingArrivalWaypointIndex, 4);
    viewModel.dispose();
  });
}
