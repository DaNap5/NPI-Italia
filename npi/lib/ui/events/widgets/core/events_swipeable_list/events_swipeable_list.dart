import 'package:flutter/material.dart';
import 'package:npi/data/repositories/tilt_sensor/tilt_repository_impl.dart';
import 'package:npi/ui/events/view_models/discover_events_view_model.dart';
import 'package:npi/ui/events/view_models/swipe_deck_view_model.dart';
import 'package:npi/ui/events/widgets/core/event_card.dart';
import 'package:npi/ui/events/widgets/core/events_swipeable_list/swipe_background.dart';
import 'package:npi/ui/events/widgets/core/events_swipeable_list/swipeable_card_wrapper.dart';
import 'package:npi/ui/events/widgets/event_details/event_detail_screen.dart';

class EventsSwipeableList extends StatefulWidget {
  const EventsSwipeableList({
    super.key,
    required DiscoverEventsViewModel viewModel,
  }) : _viewModel = viewModel;

  final DiscoverEventsViewModel _viewModel;

  @override
  State<EventsSwipeableList> createState() => _EventsSwipeableListState();
}

class _EventsSwipeableListState extends State<EventsSwipeableList> {
  late final SwipeDeckViewModel _deckViewModel;

  @override
  void initState() {
    super.initState();
    _deckViewModel = SwipeDeckViewModel(
      discoverViewModel: widget._viewModel,
      tiltRepository: TiltRepositoryImpl(),
    );
  }

  @override
  void dispose() {
    _deckViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return ListenableBuilder(
      listenable: widget._viewModel,
      builder: (context, _) {
        final events = widget._viewModel.events;

        if (events.isEmpty) {
          return const Center(
            child: Text('No hay más eventos disponibles.'),
          );
        }

        final topEvent = events.last;

        return ListenableBuilder(
          listenable: _deckViewModel,
          builder: (context, _) {
            return Scaffold(
              body: Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // Layer 1: Fondo dinámico (Verde / Rojo)
                    SwipeBackground(
                      dragOffset: _deckViewModel.dragOffset,
                      progress: _deckViewModel.swipeProgress,
                    ),

                    // Layer 2: Tarjeta con gestos y rotación limpia
                    SwipeableCardWrapper(
                      dragOffset: _deckViewModel.dragOffset,
                      isAnimating: _deckViewModel.isProcessingSwipe ||
                          _deckViewModel.isSnappingBack,
                      onPanStart: _deckViewModel.handlePanStart,
                      onPanUpdate: (details) => _deckViewModel.handlePanUpdate(details, screenWidth),
                      onPanEnd: (details) => _deckViewModel.handlePanEnd(details, screenWidth),
                      child: SizedBox(
                        width: screenWidth, // Ocupa la ventana completa
                        child: EventCard(
                          key: ValueKey('card_${topEvent.id}'),
                          event: topEvent,
                          showBookmarks: widget._viewModel.showBookmarks,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => EventDetailScreen(
                                  eventId: topEvent.id,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}