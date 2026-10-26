import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';

// -----------------------------------------------------------------------------
// MODELO DE DATOS DE EJEMPLO (Ajustar a tu modelo Event real)
// -----------------------------------------------------------------------------
class Event {
  final String id;
  final String title;
  final String date;
  final String description;
  final String? url; // URL Opcional (Cumple Criterio 9 y 10)

  Event({
    required this.id,
    required this.title,
    required this.date,
    required this.description,
    this.url,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date,
    'description': description,
    'url': url ?? '',
  };
}

// -----------------------------------------------------------------------------
// PANTALLA DE DETALLE DEL EVENTO (TASK-38)
// -----------------------------------------------------------------------------
class EventDetailScreen extends StatelessWidget {
  final Event event;

  const EventDetailScreen({super.key, required this.event});

  // TASK-39: Lógica de compartición nativa
  void _shareEvent() {
    final String urlText = (event.url != null && event.url!.isNotEmpty)
        ? '\nMás info: ${event.url}'
        : '';

    final String shareText =
        '¡Hola! Te comparto este evento:\n\n'
        '📌 ${event.title}\n'
        '📅 ${event.date}\n'
        '📝 ${event.description}'
        '$urlText';

    Share.share(shareText, subject: 'Evento: ${event.title}');
  }

  // TASK-39: Modal para mostrar QR y opción de Share Plus
  void _showShareOptions(BuildContext context) {
    final String eventJson = jsonEncode(event.toJson());

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Compartir Evento',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text('Escanea este QR (Offline) o compártelo online:'),
              const SizedBox(height: 20),
              // Generación de QR (Formato JSON)
              QrImageView(
                data: eventJson,
                version: QrVersions.auto,
                size: 180.0,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 20),
              // Botón de Compartir Nativo (WhatsApp, Telegram, etc.)
              ElevatedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('Compartir por WhatsApp / Redes'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(context); // Cierra el modal
                  _shareEvent(); // Llama a share_plus
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Evento'),
        actions: [
          // TASK-38: Botón "Compartir con amigo" en la barra superior
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Compartir con amigo',
            onPressed: () => _showShareOptions(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  event.date,
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
            const Divider(height: 30),
            const Text(
              'Descripción',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(event.description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            if (event.url != null && event.url!.isNotEmpty)
              Text(
                'Enlace: ${event.url}',
                style: const TextStyle(
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
          ],
        ),
      ),
      // TASK-38: Alternativa de Botón Flotante para mayor visibilidad
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.share),
        label: const Text('Compartir'),
        onPressed: () => _showShareOptions(context),
      ),
    );
  }
}
