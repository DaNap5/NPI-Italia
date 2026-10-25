import 'package:flutter/material.dart';
import '../../../data/repositories/events_repository.dart';
import '../../../domain/models/event.dart';

/// A screen that displays the details of a specific event.

/// The [EventDetailScreen] takes an [eventId] as a parameter and fetches the event details 
/// from the [EventsRepository]. It displays the event's emoji, title, category, location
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

/// The state class for [EventDetailScreen]. 
class _EventDetailScreenState extends State<EventDetailScreen> {
  late Future<Event?> _eventFuture;

/// Initializes the state of the [EventDetailScreen] and fetches the event details using the provided [eventId].
/// The event details are fetched from the [EventsRepository] and stored in the [_eventFuture] variable.
  @override
  void initState() {
    super.initState();
    _eventFuture = widget.eventsRepository.getEventById(widget.eventId);
  }


/// Builds the UI for the [EventDetailScreen].
/// It uses a [FutureBuilder] to handle the asynchronous fetching of event details.
/// While the event details are being fetched, a loading indicator is displayed.
/// If the event details are successfully fetched, they are displayed in a scrollable view.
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

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('No se pudo cargar el evento.'),
            );
          }

          final event = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                  'Categoría: ${event.category.name}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Ubicación: ${event.location}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  event.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}