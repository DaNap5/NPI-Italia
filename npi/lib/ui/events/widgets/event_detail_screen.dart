import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../data/repositories/user/user_repository.dart';
import '../../../data/repositories/events_repository.dart';
import '../../../domain/models/event.dart';

/// Displays all available fields for an event loaded from [EventsRepository].
class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.eventId,
    this.eventsRepository = const EventsRepository(),
  });

  final String eventId;
  final EventsRepository eventsRepository;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late Future<Event?> _eventFuture;

  final UserRepository _userRepository = UserRepository();
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _eventFuture = widget.eventsRepository.getEventById(widget.eventId);
    _checkUserSession();
  }

  // Comprueba si existe una sesión de usuario.
  Future<void> _checkUserSession() async {
    try {
      final username = await _userRepository.getUserSession();
      if (!mounted) return;

      setState(() {
        _isLoggedIn = username != null && username.isNotEmpty;
      });
    } catch (error, stackTrace) {
      debugPrint('Error al comprobar la sesión: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isLoggedIn = false;
      });
    }
  }

  // TASK-39: Lógica de compartición nativa
  void _shareEvent(Event event) {
    final String urlText =
        (event.url != null && event.url.toString().isNotEmpty)
        ? '\nMás info: ${event.url}'
        : '';

    final String shareText =
        '¡Hola! Te comparto este evento:\n\n'
        '📌 ${event.title}\n'
        '📅 ${_formatDate(event.date)}\n'
        '📝 ${event.description}'
        '$urlText';

    Share.share(shareText, subject: 'Evento: ${event.title}');
  }

  // TASK-39: Modal para mostrar QR y opción de Share Plus
  void _showShareOptions(BuildContext context, Event event) {
    // Creamos el JSON manualmente para no depender de si tu modelo real tiene o no toJson()
    final String eventJson = jsonEncode({
      'id': event.id,
      'title': event.title,
      'description': event.description,
      'location': event.location,
      'date': event.date.toIso8601String(),
      'url': event.url?.toString() ?? '',
    });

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
                  _shareEvent(event); // Llama a share_plus pasándole el evento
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
    return FutureBuilder<Event?>(
      future: _eventFuture,
      builder: (context, snapshot) {
        // 1. Estado de carga
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Cargando...')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Estado de error o evento no encontrado
        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(
              child: Text('No se pudo cargar el evento o no se encontró.'),
            ),
          );
        }

        // 3. Evento cargado exitosamente
        final event = snapshot.data!;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalle del evento'),
            actions: [
              // TASK-38: Botón "Compartir con amigo" en la barra superior
              IconButton(
                icon: const Icon(Icons.share),
                tooltip: 'Compartir con amigo',
                onPressed: () => _showShareOptions(context, event),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.emoji, style: const TextStyle(fontSize: 40)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        event.title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'ID: ${event.id}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  // Accedemos al name de la categoría asumiendo que es un enum en tu modelo
                  'Categoría: ${event.category.name}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Fecha: ${_formatDate(event.date)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Ubicación: ${event.location}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  'Descripción',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  event.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),

                // Solo mostrar el botón si el usuario está autenticado.
                if (_isLoggedIn) ...[
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Aún hay que implementar la funcionalidad de añadir evento al calendario.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Asistir a evento'),
                    ),
                  ),
                ],

                if (event.url != null) ...[
                  const SizedBox(height: 16),
                  Text('URL', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SelectableText(
                    event.url.toString(),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
          // TASK-38: Botón Flotante para mayor visibilidad
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.share),
            label: const Text('Compartir'),
            onPressed: () => _showShareOptions(context, event),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/${date.year} · $hour:$minute';
  }
}
