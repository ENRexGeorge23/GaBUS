import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/entities/wallet_credit_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';

class ApplyPassengerWalletRefundCreditUseCase {
  const ApplyPassengerWalletRefundCreditUseCase({required this.repository});

  final PassengerWalletRepository repository;

  Future<Either<Failure, WalletCreditTransaction>> call({
    required double amount,
  }) {
    return repository.applyRefundCredit(amount: amount);
  }
}
