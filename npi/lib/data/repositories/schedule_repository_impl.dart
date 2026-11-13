import '../../domain/entities/schedule_item.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../datasources/schedule_static_datasource.dart';

class ScheduleRepositoryImpl implements ScheduleRepository {
  final ScheduleStaticDataSource _dataSource;

  ScheduleRepositoryImpl(this._dataSource);

  @override
  Future<List<ScheduleItem>> getScheduleForDay(
    String dayCode, {
    required bool isRegistered,
  }) async {
    return _dataSource.fetchSchedule(dayCode, isRegistered);
  }
}
