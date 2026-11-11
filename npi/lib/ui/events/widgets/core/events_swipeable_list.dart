// Creates a card for each event on a given list of events
import 'package:flutter/material.dart';
import 'package:npi/ui/events/view_models/discover_events_view_model.dart';
import 'package:npi/ui/events/view_models/events_view_model.dart';
import 'package:npi/ui/events/widgets/event_details/event_detail_screen.dart';
import '../../../../domain/models/event.dart';
import 'event_card.dart';

class EventsSwipeableList extends StatefulWidget {
  const EventsSwipeableList({
    super.key,
    required DiscoverEventsViewModel viewModel,
  }) : _viewModel = viewModel;

  final DiscoverEventsViewModel _viewModel;

  // Getter dinámico limpio: evita el bloque {} en el constructor
  List<Event> get events => _viewModel.events ?? [];

  void reloadEvents() async{
    await _viewModel.loadEvents();
  }

  @override
  State<StatefulWidget> createState() => _EventsSwipeableListState();
}

class _EventsSwipeableListState extends State<EventsSwipeableList> {
  List<Event>? _currentEvents;

  @override
  void initState() {
    super.initState();
    _currentEvents = List.from(widget.events);
    _currentEvents = _currentEvents?.reversed.toList();
  }

  @override
  void didUpdateWidget(EventsSwipeableList oldWidget) {
    super.didUpdateWidget(oldWidget);
    setState(() {
      _currentEvents = List.from(widget.events);
      _currentEvents = _currentEvents?.reversed.toList();

    });
  }
  // void didUpdateWidget(EventsSwipeableList oldWidget) {
  //   super.didUpdateWidget(oldWidget);
  //   if ((_currentEvents == null || _currentEvents!.isEmpty) && widget.events.isNotEmpty) {
  //     setState(() {
  //       _currentEvents = List.from(widget.events);
  //     });
  //   }
  // }

  void _onSwipe(DismissDirection direction, Event event) {
    setState(() {
      // Usamos la lista como mazo de cartas (Stack)
      _currentEvents?.removeLast();

      // Guardar a la derecha / Descartar a la izquierda
      if (direction == DismissDirection.startToEnd) {
        widget._viewModel.saveEvent(event);
        debugPrint('Evento guardado: ${event.title}');
      } else if (direction == DismissDirection.endToStart) {
        widget._viewModel.discardEvent(event);
        debugPrint('Evento descartado: ${event.title}');
      }
    });

    // Comprobamos si nos hemos quedado sin cartas
    if (_currentEvents != null && _currentEvents!.isEmpty) {
      debugPrint("¡Baraja terminada! Navegando...");
      _finishSwiping();
    }
  }

  void _finishSwiping() {
    if (!mounted) return;
  }

  @override
  Widget build(BuildContext context) {
    if (_currentEvents == null) {
      return const Center(
        child: Text('Loading'),
      );
    }

    if (_currentEvents!.isEmpty) {
      return const Center(
        child: Text('No hay más eventos disponibles.'),
      );
    }

    final topEvent = _currentEvents!.last;

    return Scaffold(
      body: Center(
        child: Dismissible(
          key: ValueKey('dismiss_${topEvent.id}'),
          direction: DismissDirection.horizontal,
          onDismissed: (direction) => _onSwipe(direction, topEvent),
          background: Container(
            color: Colors.green,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 32),
            child: const Icon(Icons.bookmark, color: Color.fromARGB(255, 255, 255, 255), size: 48),
          ),
          secondaryBackground: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 32),
            child: const Icon(Icons.close, color: Colors.white, size: 48),
          ),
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
    );
  }
}