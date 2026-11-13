import 'package:flutter_test/flutter_test.dart';
import 'package:npi/main.dart';
import 'package:npi/ui/auth/language/widgets/language_selection_screen.dart';
import 'package:npi/ui/home/view_models/schedule_controller.dart';
import 'package:npi/ui/home/widgets/schedule_screen.dart';

void main() {
  testWidgets('Opens ScheduleScreen directly when onboarding is completed', (
    WidgetTester tester,
  ) async {
    final scheduleController = ScheduleController();

    await tester.pumpWidget(MyApp(controller: scheduleController));

    expect(find.byType(ScheduleScreen), findsOneWidget);
  });

  testWidgets('Shows LanguageSelectionScreen on first launch', (
    WidgetTester tester,
  ) async {
    final scheduleController = ScheduleController();

    await tester.pumpWidget(
      MyApp(controller: scheduleController, showLanguageOnboarding: true),
    );

    expect(find.byType(LanguageSelectionScreen), findsOneWidget);
  });
}
