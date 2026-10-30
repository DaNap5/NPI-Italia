// Creates the events page
import 'package:flutter/material.dart';
import 'package:npi/ui/events/widgets/my_events/my_events_tab.dart';

import '../../../data/repositories/events_repository.dart';
import '../view_models/events_view_model.dart';
import './event_discover_tab.dart';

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
  late final EventsViewModel _viewModel;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    _viewModel = EventsViewModel(
      eventsRepository: const EventsRepository(),
    );

    _viewModel.loadEvents();

    _tabController = TabController(
      length: 2,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eventos'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.people_outline),
              text: 'Nuevos eventos',
            ),
            Tab(
              icon: Icon(Icons.groups_outlined),
              text: 'Mis eventos',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          EventDiscoverTab(),
          MyEventsTab()          
        ],
      ),
    );
  }
}