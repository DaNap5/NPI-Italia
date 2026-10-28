import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:npi/data/services/location_service.dart';

class LocationRepository {
  final LocationService _locationService;

  LocationRepository(this._locationService);

  // Obtains the location and translates it into LatLng
  // TODO: LatLng only stores for now (lat, lon)
  // LatLng will serve us later to use maps libraries
  Future<LatLng?> getCurrentLocation() async {
    // If GPS is not active returns null
    final bool isActive = await _locationService.isGpsActive();
    if (!isActive) return null;

    // If permission is not activate asks for it
    LocationPermission permission = await _locationService.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _locationService.requestPermission();

      // If permission is denied returns null
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    // Returns the position
    try {
      final position = await _locationService.getDevicePosition();
      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      return null;
    }
  }

  LatLng getEtsiitLocation() {
    // Central point of the ETSIIT, extracted with Google Maps
    return LatLng(37.197067, -3.624149);
  }

  // Calculates the distance between two positions in meters
  double distanceBetweenMeters(LatLng start, LatLng end) {
    return _locationService.distanceBetweenMeters(
      start.latitude,
      start.longitude,
      end.latitude,
      end.longitude,
    );
  }

  double distanceToEtsiitMeters(LatLng currentLocation) {
    return distanceBetweenMeters(currentLocation, getEtsiitLocation());
  }
}
