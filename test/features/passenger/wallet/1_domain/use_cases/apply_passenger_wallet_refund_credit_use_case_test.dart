import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/apply_passenger_wallet_refund_credit_use_case.dart';

import '../../support/fake_passenger_wallet_repository.dart';

void main() {
  test('forwards the refund amount to the repository', () async {
    final repository = FakePassengerWalletRepository();
    final useCase = ApplyPassengerWalletRefundCreditUseCase(
      repository: repository,
    );

    final result = await useCase(amount: 37.5);

    expect(result, repository.applyRefundCreditResult);
    expect(repository.applyRefundCreditCallCount, 1);
    expect(repository.lastRefundAmount, 37.5);
  });
}
