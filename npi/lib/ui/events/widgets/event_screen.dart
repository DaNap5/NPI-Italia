// Creates the events page
import 'package:flutter/material.dart';

import '../../data/repositories/events_repository.dart';
import 'view_models/events_view_model.dart';
import 'widgets/events_list.dart';

class EventsMainPage extends StatefulWidget {
  const EventsMainPage({
    super.key,
    required this.username,
  });

  final String? username;

  @override
  State<EventsMainPage> createState() => _EventsMainPageState();
}

class _EventsMainPageState extends State<EventsMainPage> {
  late final EventsViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    _viewModel = EventsViewModel(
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
      appBar: AppBar(
        title: const Text('Eventos'),
      ),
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