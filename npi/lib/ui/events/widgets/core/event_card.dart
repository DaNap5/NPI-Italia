// Creates a card for a given event
import 'package:flutter/material.dart';
import 'package:npi/ui/events/widgets/core/event_bookmark_widget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../domain/models/event.dart';
import '../../view_models/event_card_viewModel.dart';

class EventCard extends StatefulWidget {
  const EventCard({
    super.key,
    required this.event,
    this.showBookmarks = true,
    this.onTap,
  });

  final Event event;
  final bool showBookmarks;
  final VoidCallback? onTap; // Callback function that is called when the card is tapped. It is optional and can be null.

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  late final EventCardViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EventCardViewModel(
      eventId: widget.event.id, 
      showBookmarks: widget.showBookmarks,
      );
    _viewModel.loadBookmarkState();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      clipBehavior: Clip.antiAlias, /// Ensures that the content of the card is clipped to its rounded corners.
      child: InkWell(
        onTap: widget.onTap, /// Calls the onTap callback when the card is tapped.
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.event.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.event.title,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.event.category.name,
                          style: theme.textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  ListenableBuilder(
                    listenable: _viewModel,
                    builder: (context, _) {
                      return EventBookmarkWidget(
                        state: _viewModel.bookmarkState,
                        onPressed: _viewModel.toggleBookmark,
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(widget.event.description),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 18),
                  const SizedBox(width: 6),
                  Expanded(child: Text(widget.event.location)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 18),
                  const SizedBox(width: 6),
                  Text(_formatDate(widget.event.date)),
                ],
              ),
              if (widget.event.url != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () async {
                      final uri = widget.event.url!;

                      try {
                        final launched = await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );

                        if (!launched) {
                          debugPrint('No se pudo abrir la URL: $uri');
                        }
                      } catch (e) {
                        debugPrint('Error al abrir la URL: $e');
                      }
                    },
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Más información'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year · $hour:$minute';
  }
}