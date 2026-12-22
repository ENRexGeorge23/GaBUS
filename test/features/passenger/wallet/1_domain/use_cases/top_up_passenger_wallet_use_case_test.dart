import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/top_up_passenger_wallet_use_case.dart';

import '../../support/fake_passenger_wallet_repository.dart';

void main() {
  test('forwards the top up request to the repository', () async {
    final repository = FakePassengerWalletRepository();
    final useCase = TopUpPassengerWalletUseCase(repository: repository);

    final result = await useCase(
      amount: 150,
      currentPassword: 'secret',
    );

    expect(result, repository.topUpWalletResult);
    expect(repository.topUpWalletCallCount, 1);
    expect(repository.lastTopUpAmount, 150);
    expect(repository.lastTopUpPassword, 'secret');
  });
}
