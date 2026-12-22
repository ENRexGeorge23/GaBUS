import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/sign_out_current_user_use_case.dart';

import '../../support/fake_auth_repository.dart';

void main() {
  test('forwards sign out to the repository', () async {
    final repository = FakeAuthRepository();
    final useCase = SignOutCurrentUserUseCase(repository: repository);

    final result = await useCase();

    expect(result, repository.signOutCurrentUserResult);
    expect(repository.signOutCallCount, 1);
  });
}
