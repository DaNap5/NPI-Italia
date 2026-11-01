import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/ui/calendar/widgets/calendar_screen.dart';

void main() {
  testWidgets('CalendarScreen loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: CalendarScreen()));

    expect(find.byType(CalendarScreen), findsOneWidget);
  });
}
