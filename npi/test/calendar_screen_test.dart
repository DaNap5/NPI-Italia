import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/ui/calendar/widgets/calendar_screen.dart';
import 'package:npi/ui/home/widgets/logged_in_buttons.dart';

void main() {
  testWidgets('shows the selected week and navigates to the next month', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CalendarScreen(initialDate: DateTime(2026, 10, 28)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('26/10/2026 – 01/11/2026'), findsOneWidget);
    expect(find.text('Fundamentos de Programación'), findsOneWidget);

    await tester.tap(find.text('Mes'));
    await tester.pumpAndSettle();
    expect(find.text('Octubre 2026'), findsOneWidget);
    expect(find.text('Compromisos del 28/10/2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Mes siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('Noviembre 2026'), findsOneWidget);
  });

  testWidgets('opens the calendar from the logged-in home actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoggedInButtons(username: 'ana'))),
    );

    // L'istruzione di tap è stata aggiornata per cercare il pulsante "Horarios"
    await tester.tap(find.text('Horarios'));
    await tester.pumpAndSettle();

    expect(find.text('Mi calendario'), findsOneWidget);
    expect(find.text('Semana'), findsOneWidget);
    expect(find.text('Mes'), findsOneWidget);
  });
}