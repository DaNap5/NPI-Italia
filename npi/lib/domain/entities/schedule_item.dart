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
