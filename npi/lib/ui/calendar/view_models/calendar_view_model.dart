import '../../../domain/models/commitment.dart';
import '../../../data/repositories/calendar_repository.dart';

class CalendarViewModel {
  final CalendarRepository _repository;

  CalendarViewModel({CalendarRepository? repository})
      : _repository = repository ?? CalendarRepository();

  /// Devuelve las lecciones de lunes a domingo de la semana de [selectedDate].
  Future<List<Commitment>> getCommitmentsForWeek({
    required String userCourseId,
    required DateTime selectedDate,
  }) {
    final start = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day - (selectedDate.weekday - DateTime.monday),
    );

    return _getCommitmentsForPeriod(
      userCourseId: userCourseId,
      firstDate: start,
      lastDate: DateTime(start.year, start.month, start.day + 6),
    );
  }

  /// Devuelve las lecciones del mes de [selectedDate], incluido su último día.
  Future<List<Commitment>> getCommitmentsForMonth({
    required String userCourseId,
    required DateTime selectedDate,
  }) {
    final start = DateTime(selectedDate.year, selectedDate.month);

    return _getCommitmentsForPeriod(
      userCourseId: userCourseId,
      firstDate: start,
      lastDate: DateTime(start.year, start.month + 1, 0),
    );
  }

  Future<List<Commitment>> _getCommitmentsForPeriod({
    required String userCourseId,
    required DateTime firstDate,
    required DateTime lastDate,
  }) {
    return _repository.getCommitmentsForPeriod(
      courseId: userCourseId,
      firstDate: firstDate,
      lastDate: lastDate,
    );
  }

  /// Determina el próximo compromiso para el usuario basado en su courseId (TASK-54)
  Future<Commitment?> getNextCommitment({
    required String userCourseId,
    DateTime? referenceTime,
  }) async {
    final now = referenceTime ?? DateTime.now();
    final userCommitments = await _repository.getCommitmentsForCourse(
      userCourseId,
    );

    // 1. Filtrar solo los eventos futuros respecto al momento de consulta
    final futureCommitments =
        userCommitments.where((c) => c.dateTime.isAfter(now)).toList();

    if (futureCommitments.isEmpty) {
      return null;
    }

    // 2. Ordenar cronológicamente ascendente
    futureCommitments.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    // 3. Devolver el primero (el que ocurre antes)
    return futureCommitments.first;
  }
}
