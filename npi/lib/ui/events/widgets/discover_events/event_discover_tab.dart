import 'package:flutter/material.dart';
import 'package:npi/data/repositories/events_repository.dart';
import 'package:npi/ui/events/view_models/discover_events_view_model.dart';
import 'package:npi/ui/events/widgets/core/events_swipeable_list/events_swipeable_list.dart';

class EventDiscoverTab extends StatefulWidget {
  const EventDiscoverTab({
    super.key,
    this.startTutorial = false,
  });

  final bool startTutorial;

  @override
  State<EventDiscoverTab> createState() => _EventDiscoverTabState();
}

class _EventDiscoverTabState extends State<EventDiscoverTab> {
  late final DiscoverEventsViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    _viewModel = DiscoverEventsViewModel(
      eventsRepository: const EventsRepository(),
    );

    _viewModel.loadEvents();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, child) {
          if (_viewModel.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (_viewModel.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'No se pudieron cargar los eventos.',
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _viewModel.loadEvents,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          return EventsSwipeableList(
            viewModel: _viewModel,
            startTutorial: widget.startTutorial,
          );
        },
      ),
    );
  }
}