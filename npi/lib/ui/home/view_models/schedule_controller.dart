import 'package:flutter/foundation.dart';
import 'package:npi/data/repositories/events_repository.dart';
import 'package:npi/data/repositories/user/user_repository.dart';
import 'package:npi/domain/models/event.dart';

enum ScheduleEventCategory { music, gaming, educational, other }

class ScheduleItem {
  static const facultyEntranceLocation = 'Entrada principal';

  final String id;
  final String time;
  final String title;
  final String subtitle;
  final String? location;
  final bool isEvent;
  final bool isSavedEvent;
  final ScheduleEventCategory category;

  const ScheduleItem({
    required this.id,
    required this.time,
    required this.title,
    required this.subtitle,
    this.location,
    this.isEvent = false,
    this.isSavedEvent = false,
    this.category = ScheduleEventCategory.other,
  });
}

class ScheduleController extends ChangeNotifier {
  final UserRepository _userRepository;
  final EventsRepository _eventsRepository;

  bool _isRegistered = false;
  String? _username;
  String _selectedDay = 'M';
  List<ScheduleItem> _items = [];
  List<Event> _userEvents = [];
  bool _isLoading = false;

  ScheduleController({
    UserRepository? userRepository,
    EventsRepository? eventsRepository,
    String? initialUsername,
  }) : _userRepository = userRepository ?? UserRepository(),
       _eventsRepository = eventsRepository ?? const EventsRepository() {
    _userRepository.addListener(loadSchedule);
    if (initialUsername != null && initialUsername.isNotEmpty) {
      _username = initialUsername;
      _isRegistered = true;
    }
    loadSchedule();
  }

  @override
  void dispose() {
    _userRepository.removeListener(loadSchedule);
    super.dispose();
  }

  bool get isRegistered => _isRegistered;
  String? get username => _username;
  String get selectedDay => _selectedDay;
  List<ScheduleItem> get items => _items;
  bool get isLoading => _isLoading;

  void setAuthenticatedUser(String? email) {
    _username = email;
    _isRegistered = email != null && email.isNotEmpty;
    loadSchedule();
  }

  Future<bool> logout() async {
    try {
      await _userRepository.logout();
      _username = null;
      _isRegistered = false;
      _userEvents = [];
      loadSchedule();
      return true;
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');
      return false;
    }
  }

  void selectDay(String day) {
    _selectedDay = day;
    _items = getItemsForDay(_selectedDay);
    notifyListeners();
  }

  Future<void> loadSchedule() async {
    _isLoading = true;
    notifyListeners();

    await _loadUserEvents();

    _items = getItemsForDay(_selectedDay);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> removeUserEvent(String eventId) async {
    if (!_isRegistered ||
        _username == null ||
        _username!.isEmpty ||
        !_userEvents.any((event) => event.id == eventId)) {
      return false;
    }

    try {
      await _userRepository.removeUserEvent(_username!, eventId);
      await loadSchedule();
      return true;
    } catch (e) {
      debugPrint('Error al eliminar evento del usuario: $e');
      return false;
    }
  }

  Future<void> _loadUserEvents() async {
    if (!_isRegistered || _username == null || _username!.isEmpty) {
      _userEvents = [];
      return;
    }

    try {
      // Si getUserEventIDs devuelve Future<List<String>>, añade 'await' delante:
      final eventIdList = await _userRepository.getUserEventIDs(_username!);
      var firstFourIds = eventIdList?.take(4);

      firstFourIds ??= [];

      final List<Event> loadedEvents = [];
      for (final id in firstFourIds) {
        final event = await _eventsRepository.getEventById(id);
        if (event != null) {
          loadedEvents.add(event);
        }
      }
      _userEvents = loadedEvents;
    } catch (e) {
      debugPrint('Error cargando eventos del usuario: $e');
      _userEvents = [];
    }
  }

  List<ScheduleItem> getItemsForDay(String day) {
    if (!_isRegistered) {
      return _getEventsForDay(day);
    }
    return [..._getClassesForDay(day), ..._getUserEventsForDay(day)];
  }

  List<ScheduleItem> _getClassesForDay(String day) {
    switch (day) {
      case 'L':
        return const [
          ScheduleItem(
            id: 'cls_l1',
            time: '08:30 - 10:30',
            title: 'IA',
            subtitle: 'Inteligencia Artificial (Aula 1.2)',
          ),
          ScheduleItem(
            id: 'cls_l2',
            time: '10:30 - 12:30',
            title: 'BD',
            subtitle: 'Bases de Datos (Laboratorio 2.1)',
          ),
        ];
      case 'M':
        return const [
          ScheduleItem(
            id: 'cls_m1',
            time: '09:30 - 11:30',
            title: 'NPI',
            subtitle: 'Nuevas Paradigmas de Interacción (Auxiliary Structure)',
          ),
          ScheduleItem(
            id: 'cls_m2',
            time: '11:30 - 13:30',
            title: 'SCD',
            subtitle: 'Sistemas Concurrentes y Distribuidos',
          ),
        ];
      case 'X':
        return const [
          ScheduleItem(
            id: 'cls_x1',
            time: '09:30 - 11:30',
            title: 'TW',
            subtitle: 'Tecnologías Web (Aula 0.1)',
          ),
          ScheduleItem(
            id: 'cls_x2',
            time: '12:00 - 14:00',
            title: 'DD',
            subtitle: 'Diseño e Integración de Sistemas (Aula 1.1)',
          ),
        ];
      case 'J':
        return const [
          ScheduleItem(
            id: 'cls_j1',
            time: '10:00 - 12:00',
            title: 'AC',
            subtitle: 'Arquitectura de Computadores (Aula 2.3)',
          ),
          ScheduleItem(
            id: 'cls_j2',
            time: '12:00 - 14:00',
            title: 'SO',
            subtitle: 'Sistemas Operativos (Laboratorio 1.4)',
          ),
        ];
      case 'V':
        return const [
          ScheduleItem(
            id: 'cls_v1',
            time: '09:00 - 11:00',
            title: 'IG',
            subtitle: 'Informática Gráfica (Laboratorio 0.2)',
          ),
        ];
      default:
        return const [];
    }
  }

  List<ScheduleItem> _getUserEventsForDay(String day) {
    final List<Event> selectedEvents = [];

    switch (day) {
      case 'L':
        if (_userEvents.isNotEmpty) selectedEvents.add(_userEvents[0]);
        break;
      case 'X':
        if (_userEvents.length > 1) selectedEvents.add(_userEvents[1]);
        if (_userEvents.length > 2) selectedEvents.add(_userEvents[2]);
        break;
      case 'J':
        if (_userEvents.length > 3) selectedEvents.add(_userEvents[3]);
        break;
    }

    return selectedEvents.map(_mapEventToScheduleItem).toList();
  }

  ScheduleItem _mapEventToScheduleItem(Event event) {
    final hour = event.date.hour.toString().padLeft(2, '0');
    final minute = event.date.minute.toString().padLeft(2, '0');
    final day = event.date.day.toString().padLeft(2, '0');
    final month = event.date.month.toString().padLeft(2, '0');

    return ScheduleItem(
      id: event.id,
      time: '$hour:$minute',
      title: '${event.emoji} ${event.title}',
      subtitle: '${event.location} ($day/$month)',
      location: ScheduleItem.facultyEntranceLocation,
      isEvent: true,
      isSavedEvent: true,
    );
  }

  List<ScheduleItem> _getEventsForDay(String day) {
    switch (day) {
      case 'L':
        return const [
          ScheduleItem(
            id: 'evt_l1',
            time: '17:00 - 18:30',
            title: 'Taller de Hackathon',
            subtitle: 'Entrada ETSIIT',
            location: ScheduleItem.facultyEntranceLocation,
            isEvent: true,
            category: ScheduleEventCategory.educational,
          ),
        ];
      case 'M':
        return const [
          ScheduleItem(
            id: 'evt_m1',
            time: '16:00 - 17:00',
            title: 'Eventos de música',
            subtitle: 'Entrada ETSIIT',
            location: ScheduleItem.facultyEntranceLocation,
            isEvent: true,
            category: ScheduleEventCategory.music,
          ),
        ];
      case 'X':
        return const [
          ScheduleItem(
            id: 'evt_x1',
            time: '18:00 - 19:30',
            title: 'Conferencia de IA y Ética',
            subtitle: 'Entrada ETSIIT',
            location: ScheduleItem.facultyEntranceLocation,
            isEvent: true,
            category: ScheduleEventCategory.educational,
          ),
        ];
      case 'J':
        return const [
          ScheduleItem(
            id: 'evt_j1',
            time: '16:30 - 18:00',
            title: 'Torneo de Ajedrez',
            subtitle: 'Entrada ETSIIT',
            location: ScheduleItem.facultyEntranceLocation,
            isEvent: true,
            category: ScheduleEventCategory.gaming,
          ),
        ];
      case 'V':
        return const [
          ScheduleItem(
            id: 'evt_v1',
            time: '15:00 - 17:00',
            title: 'Feria de Empresas y Empleo',
            subtitle: 'Entrada ETSIIT',
            location: ScheduleItem.facultyEntranceLocation,
            isEvent: true,
            category: ScheduleEventCategory.educational,
          ),
        ];
      default:
        return const [];
    }
  }
}
