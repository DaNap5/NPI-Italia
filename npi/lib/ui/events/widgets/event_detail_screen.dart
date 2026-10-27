import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';

// -----------------------------------------------------------------------------
// PANTALLA DE DETALLE DEL EVENTO (TASK-38)
// -----------------------------------------------------------------------------
class EventDetailScreen extends StatelessWidget {
  final Event event;

  const EventDetailScreen({super.key, required this.event});

  // TASK-39: Lógica de compartición nativa
  void _shareEvent() {
    final String urlText =
        (event.url != null && event.url.toString().isNotEmpty)
        ? '\nMás info: ${event.url}'
        : '';

    final String shareText =
        '¡Hola! Te comparto este evento:\n\n'
        '📌 ${event.title}\n'
        '📅 ${event.date.toString().substring(0, 10)}\n'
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
                  event.date.toString().substring(
                    0,
                    10,
                  ), // Mostra la data formattata come YYYY-MM-DD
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
            if (event.url != null && event.url.toString().isNotEmpty)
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

// -----------------------------------------------------------------------------
// MODELO DE DATOS
// -----------------------------------------------------------------------------
enum EventCategory {
  technology,
  sports,
  music,
  culture,
  education,
  socialevents,
  other;

  String get label {
    return name;
  }

  String get emoji {
    switch (this) {
      case EventCategory.technology:
        return '💻';
      case EventCategory.sports:
        return '⚽';
      case EventCategory.music:
        return '🎵';
      case EventCategory.culture:
        return '🎨';
      case EventCategory.education:
        return '📚';
      case EventCategory.socialevents:
        return '🤝';
      case EventCategory.other:
        return '📌';
    }
  }
}

class Event {
  const Event({
    required this.id,
    required this.title,
    required this.emoji,
    required this.category,
    required this.description,
    required this.location,
    required this.date,
    this.url,
  });

  final String id;
  final String title;
  final String emoji;
  final EventCategory category;
  final String description;
  final String location;
  final DateTime date;
  final Uri? url;

  factory Event.fromCsvRow(List<dynamic> row) {
    return Event(
      id: row[0].toString(),
      title: row[1].toString(),
      emoji: row[2].toString(),
      category: EventCategory.values.firstWhere(
        (e) => e.name == row[3].toString(),
        orElse: () => EventCategory.technology,
      ),
      description: row[4].toString(),
      location: row[5].toString(),
      date: DateTime.parse(row[6].toString()),
      url: row[7] != null && row[7].toString().isNotEmpty
          ? Uri.parse(row[7].toString())
          : null,
    );
  }

  // Metodo aggiunto per risolvere l'errore undefined_method su 'toJson'
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'emoji': emoji,
      'category': category.name,
      'description': description,
      'location': location,
      'date': date.toIso8601String(),
      'url': url?.toString(),
    };
  }
}
