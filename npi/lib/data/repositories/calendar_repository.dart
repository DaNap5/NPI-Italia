import '../../domain/models/commitment.dart';

class CalendarRepository {
  // Datos de ejemplo para al menos dos cursos distintos (TASK-53)
  final List<Commitment> _mockCommitments = [
    // --- CURSO 1: 1º Grado en Ingeniería Informática (GII_1) ---
    Commitment(
      id: 'c1_1',
      title: 'Fundamentos de Programación',
      dateTime: DateTime.now().add(const Duration(hours: 2)),
      location: 'Aula 0.1 - Planta Baja',
      courseId: 'GII_1',
    ),
    Commitment(
      id: 'c1_2',
      title: 'Álgebra Lineal',
      dateTime: DateTime.now().add(const Duration(days: 1, hours: 4)),
      location: 'Aula 1.1 - Planta 1',
      courseId: 'GII_1',
    ),

    // --- CURSO 2: 2º Grado en Ingeniería Informática (GII_2) ---
    Commitment(
      id: 'c2_1',
      title: 'Estructura de Datos',
      dateTime: DateTime.now().add(const Duration(hours: 1)),
      location: 'Aula 2.3 - Planta 2',
      courseId: 'GII_2',
    ),
    Commitment(
      id: 'c2_2',
      title: 'Sistemas Operativos',
      dateTime: DateTime.now().add(const Duration(days: 2)),
      location: 'Laboratorio 3.02',
      courseId: 'GII_2',
    ),
  ];

  /// Devuelve los compromisos asociados al curso de un usuario
  Future<List<Commitment>> getCommitmentsForCourse(String courseId) async {
    // Simula una breve latencia de red/DB
    await Future.delayed(const Duration(milliseconds: 100));
    return _mockCommitments
        .where((commitment) => commitment.courseId == courseId)
        .toList();
  }
}
