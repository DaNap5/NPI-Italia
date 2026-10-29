import '../../domain/models/commitment.dart';

class CalendarRepository {
  CalendarRepository({List<Commitment>? commitments})
      : _commitments = List.unmodifiable(commitments ?? _mockCommitments);

  static final List<Commitment> _mockCommitments = List.unmodifiable([
    Commitment(
      id: 'c1_1',
      title: 'Fundamentos de Programación',
      dateTime: DateTime(2026, 9, 7, 9),
      lastLessonDate: DateTime(2027, 1, 25),
      location: 'Aula 0.1 - Planta Baja',
      courseId: 'GII_1',
    ),
    Commitment(
      id: 'c1_2',
      title: 'Álgebra Lineal',
      dateTime: DateTime(2026, 9, 9, 11),
      lastLessonDate: DateTime(2027, 1, 27),
      location: 'Aula 1.1 - Planta 1',
      courseId: 'GII_1',
    ),
    Commitment(
      id: 'c2_1',
      title: 'Estructura de Datos',
      dateTime: DateTime(2026, 9, 8, 10),
      lastLessonDate: DateTime(2027, 1, 26),
      location: 'Aula 2.3 - Planta 2',
      courseId: 'GII_2',
    ),
    Commitment(
      id: 'c2_2',
      title: 'Sistemas Operativos',
      dateTime: DateTime(2026, 9, 11, 12),
      lastLessonDate: DateTime(2027, 1, 29),
      location: 'Laboratorio 3.02',
      courseId: 'GII_2',
    ),
  ]);

  final List<Commitment> _commitments;

  /// Devuelve los compromisos asociados al curso de un usuario
  Future<List<Commitment>> getCommitmentsForCourse(String courseId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _commitments
        // TODO: Include personal commitments once their ownership is modeled.
        .where((commitment) => commitment.courseId == courseId)
        .expand(_expandWeeklyLessons)
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  /// Devuelve las lecciones entre [firstDate] y [lastDate], ambas inclusivas.
  Future<List<Commitment>> getCommitmentsForPeriod({
    required String courseId,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    final firstDay = DateTime(firstDate.year, firstDate.month, firstDate.day);
    final lastDay = DateTime(lastDate.year, lastDate.month, lastDate.day);
    if (lastDay.isBefore(firstDay)) {
      throw ArgumentError.value(
        lastDate,
        'lastDate',
        'Debe ser igual o posterior a firstDate.',
      );
    }

    await Future.delayed(const Duration(milliseconds: 100));
    final commitments = _commitments
        // TODO: Include personal commitments once their ownership is modeled.
        .where((commitment) => commitment.courseId == courseId)
        .expand(
          (commitment) => _expandWeeklyLessons(
            commitment,
            firstDate: firstDay,
            lastDate: lastDay,
          ),
        )
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    return commitments;
  }

  Iterable<Commitment> _expandWeeklyLessons(
    Commitment commitment, {
    DateTime? firstDate,
    DateTime? lastDate,
  }) sync* {
    final seriesStart = commitment.dateTime;
    final seriesLastDay = commitment.lastLessonDate == null
        ? DateTime(seriesStart.year, seriesStart.month, seriesStart.day)
        : DateTime(
            commitment.lastLessonDate!.year,
            commitment.lastLessonDate!.month,
            commitment.lastLessonDate!.day,
          );
    if (seriesLastDay.isBefore(
      DateTime(seriesStart.year, seriesStart.month, seriesStart.day),
    )) {
      throw ArgumentError.value(
        commitment.lastLessonDate,
        'lastLessonDate',
        'La última lección no puede preceder a la primera.',
      );
    }
    if (commitment.lastLessonDate != null &&
        seriesLastDay.weekday != seriesStart.weekday) {
      throw ArgumentError.value(
        commitment.lastLessonDate,
        'lastLessonDate',
        'La última lección debe caer el mismo día semanal que la primera.',
      );
    }

    final seriesEndExclusive = DateTime(
      seriesLastDay.year,
      seriesLastDay.month,
      seriesLastDay.day + 1,
    );
    final rangeStart = firstDate == null ||
            firstDate.isBefore(
              DateTime(seriesStart.year, seriesStart.month, seriesStart.day),
            )
        ? DateTime(seriesStart.year, seriesStart.month, seriesStart.day)
        : firstDate;
    final requestedEndExclusive = lastDate == null
        ? seriesEndExclusive
        : DateTime(lastDate.year, lastDate.month, lastDate.day + 1);
    final rangeEndExclusive = requestedEndExclusive.isAfter(seriesEndExclusive)
        ? seriesEndExclusive
        : requestedEndExclusive;
    if (!rangeStart.isBefore(rangeEndExclusive)) return;

    final daysFromStart = rangeStart
        .difference(
          DateTime(seriesStart.year, seriesStart.month, seriesStart.day),
        )
        .inDays;
    final weeksToSkip = daysFromStart <= 0 ? 0 : (daysFromStart + 6) ~/ 7;
    var lessonDate = DateTime(
      seriesStart.year,
      seriesStart.month,
      seriesStart.day + weeksToSkip * 7,
      seriesStart.hour,
      seriesStart.minute,
      seriesStart.second,
      seriesStart.millisecond,
      seriesStart.microsecond,
    );

    while (lessonDate.isBefore(rangeEndExclusive)) {
      yield Commitment(
        id: commitment.lastLessonDate == null
            ? commitment.id
            : '${commitment.id}_${lessonDate.year}${lessonDate.month.toString().padLeft(2, '0')}${lessonDate.day.toString().padLeft(2, '0')}',
        title: commitment.title,
        dateTime: lessonDate,
        lastLessonDate: commitment.lastLessonDate,
        location: commitment.location,
        courseId: commitment.courseId,
      );
      lessonDate = DateTime(
        lessonDate.year,
        lessonDate.month,
        lessonDate.day + 7,
        seriesStart.hour,
        seriesStart.minute,
        seriesStart.second,
        seriesStart.millisecond,
        seriesStart.microsecond,
      );
    }
  }
}
