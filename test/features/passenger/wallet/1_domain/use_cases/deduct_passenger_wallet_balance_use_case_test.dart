import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/deduct_passenger_wallet_balance_use_case.dart';

import '../../support/fake_passenger_wallet_repository.dart';

void main() {
  test('forwards the wallet deduction amount to the repository', () async {
    final repository = FakePassengerWalletRepository();
    final useCase = DeductPassengerWalletBalanceUseCase(repository: repository);

    final result = await useCase(amount: 75);

    expect(result, repository.deductWalletBalanceResult);
    expect(repository.deductWalletBalanceCallCount, 1);
    expect(repository.lastDeductAmount, 75);
  });
}
