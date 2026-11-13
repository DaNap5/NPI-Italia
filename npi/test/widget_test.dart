import 'package:flutter_test/flutter_test.dart';
import 'package:npi/main.dart';
import 'package:npi/ui/calendar/view_models/schedule_controller.dart';
import 'package:npi/ui/calendar/widgets/schedule_screen.dart';

void main() {
  testWidgets('App builds smoke test', (WidgetTester tester) async {
    final scheduleController = ScheduleController();

    await tester.pumpWidget(MyApp(controller: scheduleController));

    expect(find.byType(ScheduleScreen), findsOneWidget);
  });
}
