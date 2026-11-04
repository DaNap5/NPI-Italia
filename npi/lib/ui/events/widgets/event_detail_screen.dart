import 'package:flutter/material.dart';

import '../../../data/repositories/user/user_repository.dart';
import '../../../data/repositories/events_repository.dart';
import '../../../domain/models/event.dart';

import 'event_detail_content.dart';
import 'event_share_options.dart';
import '../../../utils/utils.dart';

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
                onPressed: () => showEventShareOptions(context, event),
              ),
            ],
          ),
          body: EventDetailContent(
            event: event,
            isLoggedIn: _isLoggedIn,
            onAttendPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Aún hay que implementar la funcionalidad de añadir evento al calendario.',
                  ),
                ),
              );
            },
          ),
          // TASK-38: Botón Flotante para mayor visibilidad
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.share),
            label: const Text('Compartir'),
            onPressed: () => showEventShareOptions(context, event),
          ),
        );
      },
    );
  }
}
