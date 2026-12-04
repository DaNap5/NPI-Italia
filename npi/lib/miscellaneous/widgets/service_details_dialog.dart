// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questo dialogo presenta i dettagli del servizio selezionato e il relativo collegamento.
import 'package:flutter/material.dart';

import '../models/service_option.dart';
import '../utils/open_external_url.dart';

class ServiceDetailsDialog extends StatelessWidget {
  final ServiceOption service;

  const ServiceDetailsDialog({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      // TÍTULO
      title: Row(
        children: [
          Image.asset(
            service.imageAsset,
            width: 36,
            height: 36,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              service.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),

      // CONTENIDO
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // DESCRIPCIÓN
          Text(
            service.description,
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),

          const SizedBox(height: 24),

          // TÍTULO DE LA URL
          const Text(
            'Más información:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263D5A),
            ),
          ),

          const SizedBox(height: 10),

          // ENLACE
          InkWell(
            onTap: () => openExternalUrl(context, Uri.parse(service.url)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.open_in_new,
                  size: 18,
                  color: Color(0xFF1976D2),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    service.url,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1976D2),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // BOTÓN CERRAR
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text(
            'Cerrar',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF263D5A),
            ),
          ),
        ),
      ],
    );
  }
}
