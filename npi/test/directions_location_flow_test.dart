import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/data/services/location_service.dart';
import 'package:npi/ui/orientation/directions_page.dart';
import 'package:npi/ui/orientation/view_models/directions_flow_view_model.dart';

class PendingLocationRepository extends LocationRepository {
  PendingLocationRepository() : super(GeolocatorLocationService());

  final result = Completer<FacultyProximity>();
  int calls = 0;

  @override
  Future<FacultyProximity> checkFacultyProximity() {
    calls++;
    return result.future;
  }
}

void main() {
  testWidgets('external entry checks location and shows progress', (
    tester,
  ) async {
    final repository = PendingLocationRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: DirectionsPage(
          initialDestination: DirectionsDestination.facultyEntrance,
          locationRepository: repository,
        ),
      ),
    );
    expect(repository.calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repository.result.complete(FacultyProximity.far);
    await tester.pumpAndSettle();
    expect(find.text('Google Maps: ETSIIT'), findsOneWidget);
  });

  test('one location request runs and Back discards a late answer', () async {
    final repository = PendingLocationRepository();
    final viewModel = DirectionsFlowViewModel(locationRepository: repository);
    viewModel.chooseDestinationArea(inside: true);
    viewModel.chooseFacultyEntrance();
    final first = viewModel.checkLocation();
    await viewModel.checkLocation();
    expect(repository.calls, 1);
    expect(viewModel.stage, DirectionsStage.checkingLocation);
    viewModel.goBack();
    expect(viewModel.stage, DirectionsStage.insideDestinations);
    repository.result.complete(FacultyProximity.near);
    await first;
    expect(viewModel.stage, DirectionsStage.insideDestinations);
    viewModel.dispose();
  });

  test('far answer preserves the auxiliary destination', () async {
    final repository = PendingLocationRepository();
    final viewModel = DirectionsFlowViewModel(locationRepository: repository);
    viewModel.chooseDestinationArea(inside: false);
    viewModel.chooseAuxiliaryBuilding();
    final request = viewModel.checkLocation();
    repository.result.complete(FacultyProximity.far);
    await request;
    expect(viewModel.stage, DirectionsStage.farFromFaculty);
    expect(viewModel.destination, DirectionsDestination.auxiliaryBuilding);
    viewModel.dispose();
  });
}
