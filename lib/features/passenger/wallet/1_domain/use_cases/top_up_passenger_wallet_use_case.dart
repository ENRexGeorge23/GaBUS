import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/entities/wallet_credit_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';

class TopUpPassengerWalletUseCase {
  const TopUpPassengerWalletUseCase({required this.repository});

  final PassengerWalletRepository repository;

  Future<Either<Failure, WalletCreditTransaction>> call({
    required double amount,
    required String currentPassword,
  }) {
    return repository.topUpWallet(
      amount: amount,
      currentPassword: currentPassword,
    );
  }
}
