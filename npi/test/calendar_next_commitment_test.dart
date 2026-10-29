import 'package:flutter_test/flutter_test.dart';
import 'package:npi/domain/models/commitment.dart';
import 'package:npi/ui/calendar/view_models/calendar_view_model.dart';
import 'package:npi/data/repositories/calendar_repository.dart';

void main() {
  group('Próximo Compromiso - Tests de Lógica (TASK-56)', () {
    late CalendarViewModel viewModel;

    setUp(() {
      viewModel = CalendarViewModel();
    });

    test('Selecciona el compromiso más cercano en el tiempo futuro', () async {
      final now = DateTime(2026, 10, 29);
      final next = await viewModel.getNextCommitment(
        userCourseId: 'GII_1',
        referenceTime: now,
      );

      expect(next, isNotNull);
      expect(next!.title, equals('Fundamentos de Programación'));
    });

    test(
      'Aísla correctamente los calendarios entre dos cursos distintos',
      () async {
        final now = DateTime(2026, 10, 29);
        final nextGii1 = await viewModel.getNextCommitment(
          userCourseId: 'GII_1',
          referenceTime: now,
        );
        final nextGii2 = await viewModel.getNextCommitment(
          userCourseId: 'GII_2',
          referenceTime: now,
        );

        expect(nextGii1!.courseId, equals('GII_1'));
        expect(nextGii2!.courseId, equals('GII_2'));
        expect(nextGii1.title, isNot(equals(nextGii2.title)));
      },
    );

    test('Devuelve null si no existen compromisos futuros', () async {
      final farFuture = DateTime.now().add(const Duration(days: 365));
      final next = await viewModel.getNextCommitment(
        userCourseId: 'GII_1',
        referenceTime: farFuture,
      );

      expect(next, isNull);
    });
  });
}
