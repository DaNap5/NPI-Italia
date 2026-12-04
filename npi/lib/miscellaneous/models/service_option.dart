// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questo modello descrive i dati necessari per visualizzare un servizio.
import 'package:flutter/material.dart';

@immutable
class ServiceOption {
  final String id;
  final String title;
  final String description;
  final String url;
  final String imageAsset;
  final Color accentColor;

  const ServiceOption({
    required this.id,
    required this.title,
    required this.description,
    required this.url,
    required this.imageAsset,
    required this.accentColor,
  });
}
