// Creates the events page
import 'package:flutter/material.dart';
import 'package:npi/ui/events/widgets/core/events_list.dart';
import 'package:npi/ui/events/widgets/discarded_events/event_recovery_tab.dart';
import 'package:npi/ui/events/widgets/my_events/my_events_tab.dart';

import '../../../data/repositories/events_repository.dart';
import '../view_models/discover_events_view_model.dart';
import 'discover_events/event_discover_tab.dart';

class EventsMainPage extends StatefulWidget {
  const EventsMainPage({
    super.key,
    required this.username,

  });

  final String? username;

  @override
  State<EventsMainPage> createState() => _EventsMainPageState();
}

class _EventsMainPageState extends State<EventsMainPage> with SingleTickerProviderStateMixin{
  late final DiscoverEventsViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    _viewModel = DiscoverEventsViewModel(
      eventsRepository: const EventsRepository(),
    );

    _viewModel.loadEvents();


  }

  Key _refreshKey = UniqueKey();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    if(_viewModel.isLoading){}
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        if (_viewModel.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (_viewModel.isLoggedIn) {
          return Scaffold(
            key: _refreshKey,
            appBar: AppBar(
              title: const Text('Eventos'),
              actions: [
                TextButton(
                  onPressed: () async{
                    await _viewModel.resetEvents();
                    setState(() {
                      _refreshKey = UniqueKey();
                    });
                  },
                  child: const Text('Reset'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const EventRecoveryTab(),
                      ),
                    );
                  },
                  child: const Text('Discarded events'),
                ),
              ],
            ),
            body: EventDiscoverTab(),
          );
        } else {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Eventos'),
            ),
            body: EventsList(viewModel: _viewModel),
          );
        }
      },
    );
  }
}