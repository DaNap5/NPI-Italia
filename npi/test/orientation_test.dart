import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/data/services/location_service.dart';
import 'package:npi/ui/orientation/view_models/orientation_view_model.dart';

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
      viewModel = OrientationViewModel();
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
}
