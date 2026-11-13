// Creates the events page
import 'package:flutter/material.dart';
import 'package:npi/ui/events/widgets/core/events_list.dart';
import 'package:npi/ui/events/widgets/discarded_events/event_recovery_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class _EventsMainPageState extends State<EventsMainPage>
    with SingleTickerProviderStateMixin {
  static const String _tutorialSeenKey = 'has_seen_events_swipe_tutorial';

  late final DiscoverEventsViewModel _viewModel;

  Key _refreshKey = UniqueKey();
  bool _startTutorial = false;

  @override
  void initState() {
    super.initState();

    _viewModel = DiscoverEventsViewModel(
      eventsRepository: const EventsRepository(),
    );

    _viewModel.loadEvents();
    _checkFirstTimeTutorial();
  }

  Future<void> _checkFirstTimeTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenTutorial = prefs.getBool(_tutorialSeenKey) ?? false;

    if (!hasSeenTutorial) {
      await prefs.setBool(_tutorialSeenKey, true);
      if (!mounted) return;
      setState(() {
        _startTutorial = true;
        _refreshKey = UniqueKey();
      });
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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

        // Parche: Guardamos el estado actual y lo volvemos false para el próximo build. 
        // Así evitamos que la app entre en un bucle infinito de tutoriales al reconstruirse el widget.
        final currentStartTutorial = _startTutorial;
        if (_startTutorial) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _startTutorial = false;
            }
          });
        }

        return Scaffold(
          key: _refreshKey,
          appBar: AppBar(
            title: const Text('Eventos'),
            actions: [
              TextButton(
                onPressed: () async {
                  await _viewModel.resetEvents();
                  setState(() {
                    _startTutorial = true;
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
          body: EventDiscoverTab(
            startTutorial: currentStartTutorial,
          ),
        );
      },
    );
  }
}