

import 'package:flutter/material.dart';
import 'package:npi/ui/events/view_models/discarded_events_viewModel.dart';

import 'package:npi/ui/events/widgets/core/events_list.dart';

class EventRecoveryTab extends StatefulWidget{

  const EventRecoveryTab({super.key});

  @override
  State<EventRecoveryTab> createState() => _EventRecoveryTabState();

}

class _EventRecoveryTabState extends State<EventRecoveryTab>{
  late final DiscardedEventsViewmodel _viewModel;

  @override
  void initState() {
    super.initState();

    _viewModel = DiscardedEventsViewmodel();

    _viewModel.loadEvents();
  }


  _EventRecoveryTabState(){}

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eventos Descartados'),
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
            viewModel: _viewModel,
          );
        },
      ),
    );
  }
}