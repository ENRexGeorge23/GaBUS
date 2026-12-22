import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/watch_passenger_wallet_booking_charge_transactions_use_case.dart';

import '../../support/fake_passenger_wallet_repository.dart';

void main() {
  test('returns the booking charge stream from the repository', () async {
    final repository = FakePassengerWalletRepository();
    final useCase = WatchPassengerWalletBookingChargeTransactionsUseCase(
      repository: repository,
    );

    final transactions = await useCase().first;

    expect(transactions, repository.bookingCharges);
    expect(repository.watchBookingChargesCallCount, 1);
  });
}
