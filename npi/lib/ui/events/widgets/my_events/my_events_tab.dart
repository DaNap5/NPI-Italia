

import 'package:flutter/material.dart';
import 'package:npi/data/repositories/events_repository.dart';
import 'package:npi/domain/models/event.dart';
import 'package:npi/ui/events/view_models/events_view_model.dart';

import 'package:npi/ui/events/widgets/events_list.dart';
import 'package:npi/ui/events/widgets/my_events/my_events_empty_states.dart';

class MyEventsTab extends StatefulWidget{

  const MyEventsTab({super.key});

  @override
  State<MyEventsTab> createState() => _MyEventsTabState();

}

class _MyEventsTabState extends State<MyEventsTab>{
  late final EventsViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    _viewModel = EventsViewModel(
      eventsRepository: const EventsRepository(),
    );

    _viewModel.loadEvents();
    _viewModel.loadActiveUserEvents();
  }


  _MyEventsTabState(){}

    @override
  Widget build(BuildContext context){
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

          List<Event>? events = _viewModel.userEvents;


          //TODO: Sería mejor gestionar esto como errores en vez de distinguir por tipo de retorno, no es intuitivo ahora mismo
          //* maybe con un try catch o similares
          if(events == null){
            return UnregisteredUserEmptyState();
          }
          if (events.isEmpty){
            return NoEventsEmptyState();
          }
          return EventsList(viewModel: _viewModel,);
        },
      ),
    );
  }
}