class Commitment {
  final String id;
  final String title;

  /// Fecha y hora de la primera lección de la serie.
  final DateTime dateTime;

  /// Fecha de la última lección, incluida; si es null, el compromiso es único.
  final DateTime? lastLessonDate;
  final String location;
  final String courseId;

  Commitment({
    required this.id,
    required this.title,
    required this.dateTime,
    this.lastLessonDate,
    required this.location,
    required this.courseId,
  });
}
