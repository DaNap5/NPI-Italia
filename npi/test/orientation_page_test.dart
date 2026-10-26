import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/data/services/location_service.dart';
import 'package:npi/ui/orientation/orientation_page.dart';
import 'package:npi/ui/orientation/view_models/orientation_view_model.dart';

class PageTestLocationRepository extends LocationRepository {
  PageTestLocationRepository({this.currentLocation, this.distance = 0})
    : super(LocationService());

  LatLng? currentLocation;
  double distance;
  Future<LatLng?> Function()? currentLocationLoader;
  Object? error;

  @override
  Future<LatLng?> getCurrentLocation() async {
    if (error != null) throw error!;
    if (currentLocationLoader != null) return currentLocationLoader!();
    return currentLocation;
  }

  @override
  double distanceToEtsiitMeters(LatLng currentLocation) {
    if (error != null) throw error!;
    return distance;
  }
}

Widget orientationApp(OrientationViewModel viewModel) {
  return MaterialApp(
    home: OrientationPage(username: null, viewModel: viewModel),
  );
}

void main() {
  testWidgets('shows the initial instruction and refresh button', (
    tester,
  ) async {
    final viewModel = OrientationViewModel(PageTestLocationRepository());

    await tester.pumpWidget(orientationApp(viewModel));

    expect(find.text('Distancia a la ETSIIT'), findsOneWidget);
    expect(
      find.text('Pulsa el botón para calcular tu distancia a la ETSIIT.'),
      findsOneWidget,
    );
    expect(find.text('Actualizar distancia'), findsOneWidget);
  });

  testWidgets('shows a progress indicator while calculating', (tester) async {
    final completer = Completer<LatLng?>();
    final repository = PageTestLocationRepository()
      ..currentLocationLoader = () => completer.future;
    final viewModel = OrientationViewModel(repository);

    final refresh = viewModel.refreshDistance();
    await tester.pumpWidget(orientationApp(viewModel));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Actualizar distancia'), findsNothing);

    completer.complete(const LatLng(37.197067, -3.624149));
    await refresh;
  });

  for (final scenario in <({double distance, String label, String threshold})>[
    (
      distance: 179.5,
      label: 'Dentro de la ETSIIT',
      threshold: 'Se considera dentro cuando estás a 180 metros o menos.',
    ),
    (
      distance: 181,
      label: 'Cerca de la ETSIIT',
      threshold: 'Se considera cerca cuando estás a más de 180 metros y hasta 1.500 metros.',
    ),
    (
      distance: 1501,
      label: 'Lejos de la ETSIIT',
      threshold: 'Se considera lejos cuando estás a más de 1.500 metros.',
    ),
  ]) {
    testWidgets('shows ${scenario.label} and its threshold', (tester) async {
      final viewModel = OrientationViewModel(
        PageTestLocationRepository(
          currentLocation: const LatLng(37.197067, -3.624149),
          distance: scenario.distance,
        ),
      );
      await viewModel.refreshDistance();

      await tester.pumpWidget(orientationApp(viewModel));

      expect(find.text('${scenario.distance.round()} metros'), findsOneWidget);
      expect(find.text(scenario.label), findsOneWidget);
      expect(find.text(scenario.threshold), findsOneWidget);
      expect(find.text('Actualizar distancia'), findsOneWidget);
    });
  }

  testWidgets('shows an unavailable location message', (tester) async {
    final viewModel = OrientationViewModel(
      PageTestLocationRepository(currentLocation: null),
    );
    await viewModel.refreshDistance();

    await tester.pumpWidget(orientationApp(viewModel));

    expect(
      find.text(
        'No se ha podido obtener tu ubicación.\n'
        'Comprueba que la ubicación y los permisos estén activados.',
      ),
      findsOneWidget,
    );
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('shows an error message', (tester) async {
    final repository = PageTestLocationRepository()
      ..error = StateError('test error');
    final viewModel = OrientationViewModel(repository);
    await viewModel.refreshDistance();

    await tester.pumpWidget(orientationApp(viewModel));

    expect(
      find.text('Ha ocurrido un error al calcular la distancia.'),
      findsOneWidget,
    );
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('updates the displayed distance when the button is pressed', (
    tester,
  ) async {
    final completer = Completer<LatLng?>();
    final repository = PageTestLocationRepository(distance: 842.5)
      ..currentLocationLoader = () => completer.future;
    final viewModel = OrientationViewModel(repository);

    await tester.pumpWidget(orientationApp(viewModel));
    await tester.tap(find.text('Actualizar distancia'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(const LatLng(37.197067, -3.624149));
    await tester.pumpAndSettle();

    expect(find.text('843 metros'), findsOneWidget);
    expect(find.text('Cerca de la ETSIIT'), findsOneWidget);
  });
}
