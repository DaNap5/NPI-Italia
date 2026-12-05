import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

@immutable
class ComedorProduct {
  final String id;
  final String name;
  final String description;
  final double price;
  final String calories;
  final List<String> allergens;
  final String imageAsset;

  const ComedorProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.calories,
    required this.allergens,
    required this.imageAsset,
  });

  String get formattedPrice =>
      '${price.toStringAsFixed(2).replaceAll('.', ',')} €';

  factory ComedorProduct.fromJson(Map<String, dynamic> json) {
    return ComedorProduct(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      calories: json['calories'] as String? ?? '',
      allergens: (json['allergens'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
      imageAsset:
          json['imageAsset'] as String? ??
          'lib/miscellaneous/assets/service_cafeteria.png',
    );
  }
}

@immutable
class ComedorMenuCategory {
  final String id;
  final String title;
  final String description;
  final List<ComedorProduct> products;

  const ComedorMenuCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.products,
  });

  factory ComedorMenuCategory.fromJson(Map<String, dynamic> json) {
    return ComedorMenuCategory(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      products: (json['products'] as List<dynamic>? ?? const [])
          .map((e) => ComedorProduct.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

class ComedorMenuRepository {
  static const _defaultAssetPath = 'lib/miscellaneous/assets/comedor_menu.json';
  static Future<List<ComedorMenuCategory>>? _cachedMenu;

  static Future<List<ComedorMenuCategory>> loadFromAsset([
    String assetPath = _defaultAssetPath,
  ]) async {
    if (assetPath != _defaultAssetPath) {
      return _readAsset(assetPath);
    }

    final pendingLoad = _cachedMenu ??= _readAsset(assetPath);
    try {
      return await pendingLoad;
    } catch (_) {
      if (identical(_cachedMenu, pendingLoad)) _cachedMenu = null;
      rethrow;
    }
  }

  static Future<List<ComedorMenuCategory>> _readAsset(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = decoded['categories'] as List<dynamic>? ?? const [];
    return list
        .map((e) => ComedorMenuCategory.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }
}
