import 'package:flutter/material.dart';

class SensorSnapshot {
  const SensorSnapshot({
    this.accelerometer,
    this.gyroscope,
    this.orientation,
    this.magneticField,
    this.ambientLight,
  });

  final ({double x, double y, double z})? accelerometer;
  final ({double x, double y, double z})? gyroscope;
  final ({double azimuth, double pitch, double roll})? orientation;
  final double? magneticField;
  final double? ambientLight;
}

class Waypoint {
  const Waypoint({
    required this.id,
    required this.name,
    required this.image,
    this.latitude,
    this.longitude,
    this.floor,
    this.gpsRadiusMeters = 20,
    this.requiresManualConfirmation = false,
    this.sensorSnapshot,
    this.direction = Icons.arrow_upward,
  });

  final String id;
  final String name;
  final String image;
  final double? latitude;
  final double? longitude;
  final int? floor;
  final double gpsRadiusMeters;
  final bool requiresManualConfirmation;
  final SensorSnapshot? sensorSnapshot;
  final IconData direction;

  bool get hasGpsCoordinates => latitude != null && longitude != null;

  bool get canBeValidatedAutomatically =>
      hasGpsCoordinates && !requiresManualConfirmation;
}