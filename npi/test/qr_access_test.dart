import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/ui/auth/sign_in/view_models/sign_in_view_model.dart';
import 'package:npi/ui/auth/sign_in/widgets/sign_in_screen.dart';
import 'package:npi/ui/home/widgets/schedule_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'guest_session': true});
  });

  test('any nonblank QR text replaces the guest session', () async {
    final viewModel = SignInViewModel();
    addTearDown(viewModel.dispose);

    expect(
      await viewModel.signInWithQr('  arbitrary QR text  '),
      'arbitrary QR text',
    );

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('user_session'), 'arbitrary QR text');
    expect(preferences.containsKey('guest_session'), isFalse);
    expect(viewModel.isLoading, isFalse);
  });

  test('blank QR text does not create a session', () async {
    final viewModel = SignInViewModel();
    addTearDown(viewModel.dispose);

    await expectLater(viewModel.signInWithQr('  '), throwsArgumentError);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('user_session'), isNull);
    expect(preferences.getBool('guest_session'), isTrue);
    expect(viewModel.isLoading, isFalse);
  });

  testWidgets('cancelling a scan stays on access selection', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: SignInScreen(scanQr: (_) async => null)),
    );

    await tester.tap(find.text('Puedo escanear la TUI'));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(ScheduleScreen), findsNothing);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('user_session'), isNull);
  });

  testWidgets('scanned text opens Home with the mock user', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SignInScreen(scanQr: (_) async => '  test-user  '),
      ),
    );

    await tester.tap(find.text('Puedo escanear la TUI'));
    await tester.pumpAndSettle();

    final screen = tester.widget<ScheduleScreen>(find.byType(ScheduleScreen));
    expect(screen.controller.username, 'test-user');
    expect(screen.controller.isRegistered, isTrue);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('user_session'), 'test-user');

    await tester.pumpWidget(const SizedBox.shrink());
    screen.controller.dispose();
  });
}
