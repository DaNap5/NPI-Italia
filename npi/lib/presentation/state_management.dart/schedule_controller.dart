import 'package:flutter/foundation.dart';

import '../../domain/entities/schedule_item.dart';
import '../../domain/repositories/schedule_repository.dart';

class ScheduleController extends ChangeNotifier {
  final ScheduleRepository _repository;

  ScheduleController(this._repository) {
    loadSchedule();
  }

  bool _isRegistered = true;
  String _selectedDay = 'M';
  List<ScheduleItem> _items = [];
  bool _isLoading = false;

  bool get isRegistered => _isRegistered;
  String get selectedDay => _selectedDay;
  List<ScheduleItem> get items => _items;
  bool get isLoading => _isLoading;

  Future<void> toggleUserMode() async {
    _isRegistered = !_isRegistered;
    await loadSchedule();
  }

  Future<void> selectDay(String day) async {
    _selectedDay = day;
    await loadSchedule();
  }

  Future<void> loadSchedule() async {
    _isLoading = true;
    notifyListeners();

    _items = await _repository.getScheduleForDay(
      _selectedDay,
      isRegistered: _isRegistered,
    );

    _isLoading = false;
    notifyListeners();
  }
}
