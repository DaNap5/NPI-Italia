import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/data/services/location_service.dart';

class FakeLocationRepository extends LocationRepository {
  FakeLocationRepository(this.proximity) : super(GeolocatorLocationService());

  final FacultyProximity proximity;

  @override
  Future<FacultyProximity> checkFacultyProximity() async => proximity;
}
