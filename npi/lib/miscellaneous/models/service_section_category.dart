// Miscellanea visualizza sezioni universitarie e categorie informative senza autenticazione.
// Questo modello rappresenta una pillola informativa di una sezione universitaria.
import 'package:flutter/material.dart';

@immutable
class ServiceSectionCategory {
  final String title;
  final String description;
  final List<String> details;
  final IconData icon;
  final String? url;
  final String actionLabel;
  final bool isQrResource;

  const ServiceSectionCategory({
    required this.title,
    required this.description,
    this.details = const [],
    required this.icon,
    this.url,
    this.actionLabel = 'Abrir información oficial',
    this.isQrResource = false,
  });

  List<String> get contentItems => [description, ...details];
}
