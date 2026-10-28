import '../../../domain/models/commitment.dart';
import '../../../data/repositories/calendar_repository.dart';

class CalendarViewModel {
  final CalendarRepository _repository;

  CalendarViewModel({CalendarRepository? repository})
    : _repository = repository ?? CalendarRepository();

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
    final futureCommitments = userCommitments
        .where((c) => c.dateTime.isAfter(now))
        .toList();

    if (futureCommitments.isEmpty) {
      return null;
    }

    // 2. Ordenar cronológicamente ascendente
    futureCommitments.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    // 3. Devolver el primero (el que ocurre antes)
    return futureCommitments.first;
  }
}
