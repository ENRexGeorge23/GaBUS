import 'package:gabus_build/features/passenger/wallet/1_domain/entities/booking_charge_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';

class WatchPassengerWalletBookingChargeTransactionsUseCase {
  const WatchPassengerWalletBookingChargeTransactionsUseCase({
    required this.repository,
  });

  final PassengerWalletRepository repository;

  Stream<List<BookingChargeTransaction>> call() {
    return repository.watchBookingChargeTransactions();
  }
}
