import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/calendar_repository.dart';
import 'package:npi/domain/models/commitment.dart';
import 'package:npi/ui/calendar/view_models/calendar_view_model.dart';

void main() {
  group('Consulta de compromisos por periodo', () {
    test('consulta de lunes a domingo al cruzar el año', () async {
      final viewModel = _viewModelWith([
        _commitment('sabado-anterior', DateTime(2024, 12, 28)),
        _commitment('domingo-anterior', DateTime(2024, 12, 29)),
        _commitment('lunes', DateTime(2024, 12, 30)),
        _commitment('viernes', DateTime(2025, 1, 3, 23, 59)),
        _commitment('sabado', DateTime(2025, 1, 4)),
        _commitment('domingo', DateTime(2025, 1, 5, 23, 59)),
        _commitment('siguiente-lunes', DateTime(2025, 1, 6)),
      ]);

      final commitments = await viewModel.getCommitmentsForWeek(
        userCourseId: 'GII_1',
        selectedDate: DateTime(2025, 1, 1),
      );

      expect(
        commitments.map((commitment) => commitment.id),
        ['lunes', 'viernes', 'sabado', 'domingo'],
      );
    });

    test(
      'incluye el último día y excluye el primer día del mes siguiente',
      () async {
        final viewModel = _viewModelWith([
          _commitment('anterior', DateTime(2024, 11, 30, 23, 59)),
          _commitment('último-día', DateTime(2024, 12, 31, 23, 59)),
          _commitment('siguiente', DateTime(2025, 1, 1)),
        ]);

        final commitments = await viewModel.getCommitmentsForMonth(
          userCourseId: 'GII_1',
          selectedDate: DateTime(2024, 12, 15),
        );

        expect(commitments.map((commitment) => commitment.id), ['último-día']);
      },
    );

    test('expande semanalmente hasta incluir la última lección', () async {
      final viewModel = _viewModelWith([
        Commitment(
          id: 'curso',
          title: 'Curso semanal',
          dateTime: DateTime(2026, 9, 7, 9),
          lastLessonDate: DateTime(2026, 10, 5),
          location: 'Aula',
          courseId: 'GII_1',
        ),
      ]);

      final lastWeek = await viewModel.getCommitmentsForWeek(
        userCourseId: 'GII_1',
        selectedDate: DateTime(2026, 10, 5),
      );
      final followingWeek = await viewModel.getCommitmentsForWeek(
        userCourseId: 'GII_1',
        selectedDate: DateTime(2026, 10, 12),
      );

      expect(lastWeek, hasLength(1));
      expect(lastWeek.single.dateTime, DateTime(2026, 10, 5, 9));
      expect(lastWeek.single.lastLessonDate, DateTime(2026, 10, 5));
      expect(followingWeek, isEmpty);
    });

    test('filtra por curso y devuelve resultados ordenados', () async {
      final viewModel = _viewModelWith([
        _commitment('tarde', DateTime(2025, 2, 20, 12)),
        _commitment('otro-curso', DateTime(2025, 2, 10), courseId: 'GII_2'),
        _commitment('temprano', DateTime(2025, 2, 10)),
      ]);

      final commitments = await viewModel.getCommitmentsForMonth(
        userCourseId: 'GII_1',
        selectedDate: DateTime(2025, 2, 1),
      );

      expect(
        commitments.map((commitment) => commitment.id),
        ['temprano', 'tarde'],
      );
    });
  });
}

CalendarViewModel _viewModelWith(List<Commitment> commitments) {
  return CalendarViewModel(
    repository: CalendarRepository(commitments: commitments),
  );
}

Commitment _commitment(
  String id,
  DateTime dateTime, {
  String courseId = 'GII_1',
}) {
  return Commitment(
    id: id,
    title: id,
    dateTime: dateTime,
    location: 'Aula',
    courseId: courseId,
  );
}
