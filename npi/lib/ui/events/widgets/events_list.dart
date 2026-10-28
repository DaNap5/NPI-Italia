// Creates a card for each event on a given list of events
import 'package:flutter/material.dart';

import '../../../domain/models/event.dart';
import 'event_card.dart';
import 'event_detail_screen.dart';

class EventsList extends StatelessWidget {
  const EventsList({
    super.key,
    required this.events,
  });

  final List<Event> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Center(
        child: Text('No hay eventos disponibles.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return EventCard(
          event: event,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => EventDetailScreen(eventId: event.id),
              ),
            );
          },
        );
      },
    );
  }
}