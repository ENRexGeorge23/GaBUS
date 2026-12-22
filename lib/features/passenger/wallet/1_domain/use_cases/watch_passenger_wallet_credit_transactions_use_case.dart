import 'package:gabus_build/features/passenger/wallet/1_domain/entities/wallet_credit_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';

class WatchPassengerWalletCreditTransactionsUseCase {
  const WatchPassengerWalletCreditTransactionsUseCase({
    required this.repository,
  });

  final PassengerWalletRepository repository;

  Stream<List<WalletCreditTransaction>> call() {
    return repository.watchWalletCreditTransactions();
  }
}
