import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/watch_passenger_wallet_credit_transactions_use_case.dart';

import '../../support/fake_passenger_wallet_repository.dart';

void main() {
  test('returns the wallet credit stream from the repository', () async {
    final repository = FakePassengerWalletRepository();
    final useCase = WatchPassengerWalletCreditTransactionsUseCase(
      repository: repository,
    );

    final transactions = await useCase().first;

    expect(transactions, repository.walletCredits);
    expect(repository.watchWalletCreditsCallCount, 1);
  });
}
