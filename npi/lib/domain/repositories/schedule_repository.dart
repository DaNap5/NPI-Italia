import '../entities/schedule_item.dart';

abstract class ScheduleRepository {
  Future<List<ScheduleItem>> getScheduleForDay(
    String dayCode, {
    required bool isRegistered,
  });
}
