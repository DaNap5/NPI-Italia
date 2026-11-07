import 'package:flutter/foundation.dart';

class ScheduleItem {
  final String id;
  final String time;
  final String title;
  final String subtitle;
  final bool isEvent;

  const ScheduleItem({
    required this.id,
    required this.time,
    required this.title,
    required this.subtitle,
    this.isEvent = false,
  });
}

class ScheduleController extends ChangeNotifier {
  bool _isRegistered = true;
  String _selectedDay = 'M';
  List<ScheduleItem> _items = [];
  bool _isLoading = false;

  ScheduleController() {
    loadSchedule();
  }

  bool get isRegistered => _isRegistered;
  String get selectedDay => _selectedDay;
  List<ScheduleItem> get items => _items;
  bool get isLoading => _isLoading;

  void toggleUserMode() {
    _isRegistered = !_isRegistered;
    loadSchedule();
  }

  void selectDay(String day) {
    _selectedDay = day;
    loadSchedule();
  }

  void loadSchedule() {
    _isLoading = true;
    notifyListeners();

    // Se l'utente non è registrato, vede solo gli eventi generali del giorno selezionato
    if (!_isRegistered) {
      _items = _getEventsForDay(_selectedDay);
    } else {
      // Se è registrato, vede sia le sue lezioni che gli eventi
      _items = [
        ..._getClassesForDay(_selectedDay),
        ..._getEventsForDay(_selectedDay),
      ];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Mappa delle lezioni per giorno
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
            subtitle: 'Diseño e Integración de Sistemas',
          ),
        ];
      case 'J':
        return const [
          ScheduleItem(
            id: 'cls_j1',
            time: '10:00 - 12:00',
            title: 'AC',
            subtitle: 'Arquitectura de Computadores',
          ),
          ScheduleItem(
            id: 'cls_j2',
            time: '12:00 - 14:00',
            title: 'SO',
            subtitle: 'Sistemas Operativos',
          ),
        ];
      case 'V':
        return const [
          ScheduleItem(
            id: 'cls_v1',
            time: '09:00 - 11:00',
            title: 'IG',
            subtitle: 'Informática Gráfica',
          ),
        ];
      default:
        return const [];
    }
  }

  // Mappa degli eventi per giorno
  List<ScheduleItem> _getEventsForDay(String day) {
    switch (day) {
      case 'L':
        return const [
          ScheduleItem(
            id: 'evt_l1',
            time: '17:00 - 18:30',
            title: 'Taller de Hackathon',
            subtitle: 'Salón de Grados',
            isEvent: true,
          ),
        ];
      case 'M':
        return const [
          ScheduleItem(
            id: 'evt_m1',
            time: '16:00 - 17:00',
            title: 'Eventos de música',
            subtitle: 'Entrada ETSIIT',
            isEvent: true,
          ),
        ];
      case 'X':
        return const [
          ScheduleItem(
            id: 'evt_x1',
            time: '18:00 - 19:30',
            title: 'Conferencia de IA',
            subtitle: 'Paraninfo',
            isEvent: true,
          ),
        ];
      case 'J':
        return const [
          ScheduleItem(
            id: 'evt_j1',
            time: '16:30 - 18:00',
            title: 'Torneo de Ajedrez',
            subtitle: 'Cafetería ETSIIT',
            isEvent: true,
          ),
        ];
      case 'V':
        return const [
          ScheduleItem(
            id: 'evt_v1',
            time: '15:00 - 17:00',
            title: 'Feria de Empresas',
            subtitle: 'Hall Principal',
            isEvent: true,
          ),
        ];
      default:
        return const [];
    }
  }
}
