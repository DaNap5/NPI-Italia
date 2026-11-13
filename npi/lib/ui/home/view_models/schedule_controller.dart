import 'package:flutter/foundation.dart';
import 'package:npi/data/repositories/user/user_repository.dart';

enum ScheduleEventCategory { music, gaming, educational, other }

class ScheduleItem {
  static const facultyEntranceLocation = 'Entrada principal';

  final String id;
  final String time;
  final String title;
  final String subtitle;
  final String? location;
  final bool isEvent;
  final ScheduleEventCategory category;

  const ScheduleItem({
    required this.id,
    required this.time,
    required this.title,
    required this.subtitle,
    this.location,
    this.isEvent = false,
    this.category = ScheduleEventCategory.other,
  });
}

class ScheduleController extends ChangeNotifier {
  final UserRepository _userRepository;
  bool _isRegistered = false;
  String? _username;
  String _selectedDay = 'M';
  List<ScheduleItem> _items = [];
  bool _isLoading = false;

  ScheduleController({UserRepository? userRepository, String? initialUsername})
    : _userRepository = userRepository ?? UserRepository() {
    if (initialUsername != null && initialUsername.isNotEmpty) {
      _username = initialUsername;
      _isRegistered = true;
    }
    loadSchedule();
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
      loadSchedule();
      return true;
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');
      return false;
    }
  }

  void selectDay(String day) {
    _selectedDay = day;
    loadSchedule();
  }

  void loadSchedule() {
    _isLoading = true;
    notifyListeners();

    _items = getItemsForDay(_selectedDay);

    _isLoading = false;
    notifyListeners();
  }

  List<ScheduleItem> getItemsForDay(String day) {
    if (!_isRegistered) {
      return _getEventsForDay(day);
    }
    return [..._getClassesForDay(day), ..._getEventsForDay(day)];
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
