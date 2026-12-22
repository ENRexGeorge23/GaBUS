import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/check_username_availability_use_case.dart';

import '../../support/fake_auth_repository.dart';

void main() {
  test('returns repository username availability result', () async {
    final repository = FakeAuthRepository();
    final useCase = CheckUsernameAvailabilityUseCase(repository: repository);

    final result = await useCase(username: 'passenger_1');

    expect(result, repository.usernameAvailabilityResult);
    expect(repository.lastUsername, 'passenger_1');
  });
}
