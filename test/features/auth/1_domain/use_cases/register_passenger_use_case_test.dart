import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/register_passenger_use_case.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/test_auth_data.dart';

void main() {
  test('forwards the full request to the repository', () async {
    final repository = FakeAuthRepository();
    final useCase = RegisterPassengerUseCase(repository: repository);

    final result = await useCase(request: testRegistrationRequest);

    expect(result, repository.registerPassengerResult);
    expect(repository.lastRegistrationRequest, testRegistrationRequest);
  });
}
