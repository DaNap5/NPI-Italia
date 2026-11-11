import 'package:flutter/material.dart';

class Waypoint {
  const Waypoint({
    required this.id,
    required this.name,
    required this.image,
    this.direction = Icons.arrow_upward,
  });

  final String id;
  final String name;
  final String image;
  final IconData direction;
}