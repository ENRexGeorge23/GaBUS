import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/get_passenger_wallet_balance_use_case.dart';

import '../../support/fake_passenger_wallet_repository.dart';

void main() {
  test('returns the repository wallet balance result', () async {
    final repository = FakePassengerWalletRepository();
    final useCase = GetPassengerWalletBalanceUseCase(repository: repository);

    final result = await useCase();

    expect(result, repository.walletBalanceResult);
    expect(repository.getWalletBalanceCallCount, 1);
  });
}
