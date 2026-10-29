

import 'package:flutter/material.dart';
import 'package:npi/data/repositories/events_repository.dart';
import 'package:npi/ui/events/view_models/events_view_model.dart';

import 'package:npi/ui/events/widgets/events_list.dart';

class EventDiscoverTab extends StatefulWidget{

  const EventDiscoverTab({super.key});

  @override
  State<EventDiscoverTab> createState() => _EventDiscoverTabState();

}

class _EventDiscoverTabState extends State<EventDiscoverTab>{
  late final EventsViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    _viewModel = EventsViewModel(
      eventsRepository: const EventsRepository(),
    );

    _viewModel.loadEvents();
  }


  _EventDiscoverTabState(){}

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

          return EventsList(
            events: _viewModel.events,
          );
        },
      ),
    );
  }
}