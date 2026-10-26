import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/data/services/location_service.dart';
import 'package:npi/ui/orientation/view_models/orientation_view_model.dart';

class FakeLocationRepository extends LocationRepository {
  FakeLocationRepository({
    this.currentLocation,
    this.distance = 0,
    this.error,
  }) : super(LocationService());

  LatLng? currentLocation;
  double distance;
  Object? error;
  Future<LatLng?> Function()? currentLocationLoader;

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

void main() {
  group('LocationRepository', () {
    late LocationRepository repository;

    setUp(() {
      repository = LocationRepository(LocationService());
    });

    test('returns zero at the ETSIIT reference location', () {
      final etsiit = repository.getEtsiitLocation();

      expect(repository.distanceToEtsiitMeters(etsiit), closeTo(0, 0.001));
    });

    test('calculates a reasonable distance from a nearby location', () {
      const nearbyLocation = LatLng(37.197067, -3.614149);

      final distance = repository.distanceToEtsiitMeters(nearbyLocation);

      expect(distance, greaterThan(800));
      expect(distance, lessThan(1_000));
    });
  });

  group('OrientationViewModel proximity classification', () {
    late OrientationViewModel viewModel;

    setUp(() {
      viewModel = OrientationViewModel(FakeLocationRepository());
    });

    test('classifies distances up to 180 meters as inside', () {
      viewModel.updateProximityFromDistance(0);
      expect(viewModel.proximityState, ProximityState.inside);

      viewModel.updateProximityFromDistance(180);
      expect(viewModel.proximityState, ProximityState.inside);
    });

    test('classifies distances above 180 through 1500 meters as near', () {
      viewModel.updateProximityFromDistance(180.001);
      expect(viewModel.proximityState, ProximityState.near);

      viewModel.updateProximityFromDistance(1500);
      expect(viewModel.proximityState, ProximityState.near);
    });

    test('classifies distances above 1500 meters as far', () {
      viewModel.updateProximityFromDistance(1500.001);

      expect(viewModel.proximityState, ProximityState.far);
    });
  });

  group('OrientationViewModel distance refresh', () {
    test('starts idle without a distance', () {
      final viewModel = OrientationViewModel(FakeLocationRepository());

      expect(viewModel.status, OrientationStatus.idle);
      expect(viewModel.distanceMeters, isNull);
    });

    test('stores the distance and updates proximity on success', () async {
      final viewModel = OrientationViewModel(
        FakeLocationRepository(
          currentLocation: const LatLng(37.197067, -3.624149),
          distance: 750,
        ),
      );
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      await viewModel.refreshDistance();

      expect(viewModel.status, OrientationStatus.success);
      expect(viewModel.distanceMeters, 750);
      expect(viewModel.proximityState, ProximityState.near);
      expect(notifications, greaterThanOrEqualTo(2));
    });

    test('becomes unavailable when the location cannot be obtained', () async {
      final viewModel = OrientationViewModel(
        FakeLocationRepository(currentLocation: null),
      );

      await viewModel.refreshDistance();

      expect(viewModel.status, OrientationStatus.unavailable);
      expect(viewModel.distanceMeters, isNull);
    });

    test('becomes error when the repository throws', () async {
      final viewModel = OrientationViewModel(
        FakeLocationRepository(error: StateError('test error')),
      );

      await viewModel.refreshDistance();

      expect(viewModel.status, OrientationStatus.error);
      expect(viewModel.distanceMeters, isNull);
    });

    test('reports loading while the location request is pending', () async {
      final locationCompleter = Completer<LatLng?>();
      final repository = FakeLocationRepository();
      repository.currentLocationLoader = () => locationCompleter.future;
      final viewModel = OrientationViewModel(repository);

      final refresh = viewModel.refreshDistance();

      expect(viewModel.status, OrientationStatus.loading);
      expect(viewModel.distanceMeters, isNull);

      locationCompleter.complete(const LatLng(37.197067, -3.624149));
      await refresh;
    });

    test('clears the previous distance before a new refresh', () async {
      final repository = FakeLocationRepository(
        currentLocation: const LatLng(37.197067, -3.624149),
        distance: 500,
      );
      final viewModel = OrientationViewModel(repository);

      await viewModel.refreshDistance();
      expect(viewModel.distanceMeters, 500);

      final locationCompleter = Completer<LatLng?>();
      repository.currentLocationLoader = () => locationCompleter.future;
      final refresh = viewModel.refreshDistance();

      expect(viewModel.status, OrientationStatus.loading);
      expect(viewModel.distanceMeters, isNull);

      locationCompleter.complete(const LatLng(37.197067, -3.624149));
      repository.distance = 1200;
      await refresh;

      expect(viewModel.status, OrientationStatus.success);
      expect(viewModel.distanceMeters, 1200);
    });
  });
}
