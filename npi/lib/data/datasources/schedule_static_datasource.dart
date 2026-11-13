import '../../domain/entities/schedule_item.dart';

class ScheduleStaticDataSource {
  List<ScheduleItem> fetchSchedule(String dayCode, bool isRegistered) {
    if (!isRegistered) {
      return const [
        ScheduleItem(
          id: 'evt_1',
          time: '16:00 - 17:00',
          title: 'Eventos de música',
          subtitle: 'Entrada ETSIIT',
          isEvent: true,
        ),
      ];
    }

    return const [
      ScheduleItem(
        id: 'cls_1',
        time: '09:30 - 11:30',
        title: 'NPI',
        subtitle: 'Nuevas Paradigmas de Interacción (Auxiliary Structure)',
      ),
      ScheduleItem(
        id: 'cls_2',
        time: '11:30 - 13:30',
        title: 'SCD',
        subtitle: 'Sistemas Concurrentes y Distribuidos',
      ),
      ScheduleItem(
        id: 'evt_1',
        time: '16:00 - 17:00',
        title: 'Eventos de música',
        subtitle: 'Entrada ETSIIT',
        isEvent: true,
      ),
    ];
  }
}
