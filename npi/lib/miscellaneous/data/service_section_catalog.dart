import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/service_section_category.dart';

typedef ServiceCategoryList = List<ServiceSectionCategory>;
typedef ServiceSectionMap = Map<String, ServiceCategoryList>;

ServiceCategoryList? findCategoriesForService(
  ServiceSectionMap catalog,
  String serviceId,
) {
  final direct = catalog[serviceId];
  if (direct != null && direct.isNotEmpty) return direct;

  final normalized = serviceId.toLowerCase().trim();
  const aliases = <String, List<String>>{
    'asistencia': ['asistencia', 'support', 'assistance', 'atencion'],
    'support': ['asistencia', 'support', 'assistance', 'atencion'],
    'assistance': ['asistencia', 'support', 'assistance', 'atencion'],
    'transporte': ['transporte', 'transport', 'mobility', 'movilidad'],
    'transport': ['transporte', 'transport', 'mobility', 'movilidad'],
    'deporte': ['deporte', 'deportes', 'sports', 'sport'],
    'deportes': ['deporte', 'deportes', 'sports', 'sport'],
    'sports': ['deporte', 'deportes', 'sports', 'sport'],
    'sport': ['deporte', 'deportes', 'sports', 'sport'],
  };

  for (final key in aliases[normalized] ?? [normalized]) {
    final found = catalog[key];
    if (found != null && found.isNotEmpty) return found;
  }
  return null;
}

class ServiceSectionRepository {
  static const String assetPath =
      'lib/miscellaneous/assets/service_sections.json';

  static ServiceSectionMap? _cached;

  static Future<ServiceSectionMap> loadFromAsset() async {
    if (_cached != null) return _cached!;

    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Service sections asset must be a JSON map.');
    }

    final parsed = <String, ServiceCategoryList>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is! List) {
        throw FormatException(
          'Service section "${entry.key}" must contain a category list.',
        );
      }

      final categories = <ServiceSectionCategory>[];
      for (final item in value) {
        if (item is! Map<String, dynamic>) {
          throw FormatException(
            'Every category in "${entry.key}" must be a JSON object.',
          );
        }
        categories.add(ServiceSectionCategory.fromJson(item));
      }
      parsed[entry.key] = List<ServiceSectionCategory>.unmodifiable(categories);
    }

    if (parsed.isEmpty) {
      throw const FormatException('Service sections asset is empty.');
    }

    _cached = Map<String, ServiceCategoryList>.unmodifiable(parsed);
    return _cached!;
  }
}
