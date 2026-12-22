import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/sign_in_passenger_use_case.dart';

import '../../support/fake_auth_repository.dart';

void main() {
  test('forwards params to repository and returns repository result', () async {
    final repository = FakeAuthRepository();
    final useCase = SignInPassengerUseCase(repository: repository);

    final result = await useCase(
      emailOrUsername: 'rexg',
      password: 'secret123',
    );

    expect(result, repository.signInPassengerResult);
    expect(repository.lastEmailOrUsername, 'rexg');
    expect(repository.lastPassword, 'secret123');
  });
}
