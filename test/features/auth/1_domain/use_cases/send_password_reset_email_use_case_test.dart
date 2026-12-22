import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/send_password_reset_email_use_case.dart';

import '../../support/fake_auth_repository.dart';

void main() {
  test('forwards email to repository', () async {
    final repository = FakeAuthRepository();
    final useCase = SendPasswordResetEmailUseCase(repository: repository);

    final result = await useCase(email: 'passenger@example.com');

    expect(result, repository.sendPasswordResetEmailResult);
    expect(repository.lastResetEmail, 'passenger@example.com');
  });
}
