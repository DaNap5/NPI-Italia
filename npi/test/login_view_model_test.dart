import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/user/user_repository.dart';
import 'package:npi/ui/auth/login/view_models/login_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('accepts any non-empty password for a valid email', () async {
    final viewModel = LoginViewModel(userRepository: UserRepository());

    final result = await viewModel.login(
      email: 'e.student@go.ugr.es',
      password: 'different-password',
    );

    expect(result, LoginResult.success);
    expect(await UserRepository().getUserSession(), 'e.student@go.ugr.es');

    viewModel.dispose();
  });
}
