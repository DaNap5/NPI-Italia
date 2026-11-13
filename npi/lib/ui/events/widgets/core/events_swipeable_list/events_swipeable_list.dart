import 'package:flutter/material.dart';
import 'package:npi/data/repositories/tilt_sensor/tilt_repository_impl.dart';
import 'package:npi/ui/events/view_models/discover_events_view_model.dart';
import 'package:npi/ui/events/view_models/swipe_deck_view_model.dart';
import 'package:npi/ui/events/widgets/core/event_card.dart';
import 'package:npi/ui/events/widgets/core/events_swipeable_list/swipe_background.dart';
import 'package:npi/ui/events/widgets/core/events_swipeable_list/swipeable_card_wrapper.dart';
import 'package:npi/ui/events/widgets/event_details/event_detail_screen.dart';
import 'package:npi/ui/events/widgets/tilt_tutorial_overlay.dart';

class EventsSwipeableList extends StatefulWidget {
  const EventsSwipeableList({
    super.key,
    required DiscoverEventsViewModel viewModel,
    this.startTutorial = false,
  }) : _viewModel = viewModel;

  final DiscoverEventsViewModel _viewModel;
  final bool startTutorial;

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

    if (widget.startTutorial) {
      _deckViewModel.resetTutorial();
    }
  }

  @override
  void didUpdateWidget(covariant EventsSwipeableList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startTutorial && !oldWidget.startTutorial) {
      _deckViewModel.resetTutorial();
    }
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
              body: Stack(
                children: [
                  Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        SwipeBackground(
                          dragOffset: _deckViewModel.dragOffset,
                          progress: _deckViewModel.swipeProgress,
                        ),
                        SwipeableCardWrapper(
                          dragOffset: _deckViewModel.dragOffset,
                          rotation: _deckViewModel.rotation,
                          isAnimating: _deckViewModel.isProcessingSwipe ||
                              _deckViewModel.isSnappingBack,
                          onPanStart: _deckViewModel.handlePanStart,
                          onPanUpdate: (details) =>
                              _deckViewModel.handlePanUpdate(details, screenWidth),
                          onPanEnd: (details) =>
                              _deckViewModel.handlePanEnd(details, screenWidth),
                          child: SizedBox(
                            width: screenWidth,
                            child: EventCard(
                              key: ValueKey('card_${topEvent.id}'),
                              event: topEvent,
                              showBookmarks: widget._viewModel.showBookmarks,
                              onTap: () {
                                if (_deckViewModel.tutorialManager.isActive) return;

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
                  Positioned.fill(
                    child: TiltTutorialOverlay(
                      tutorialManager: _deckViewModel.tutorialManager,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}