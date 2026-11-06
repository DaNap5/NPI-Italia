import 'package:flutter/material.dart';
import 'package:npi/utils/utils.dart' as CalendarUtils;

import '../../../data/repositories/user/user_repository.dart';
import '../../../data/repositories/events_repository.dart';
import '../../../domain/models/event.dart';

import 'event_detail_content.dart';
import 'event_share_options.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del evento'),
      ),
      body: FutureBuilder<Event?>(
        future: _eventFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('No se pudo cargar el evento.'),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('No se encontró el evento.'),
            );
          }

          final event = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.emoji,
                      style: const TextStyle(fontSize: 40),
                    ),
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
                  'Categoría: ${event.category.name}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Fecha: ${CalendarUtils.formatDate(event.date)}',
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
                if (event.url != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'URL',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    event.url.toString(),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
