import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';

class DeductPassengerWalletBalanceUseCase {
  const DeductPassengerWalletBalanceUseCase({required this.repository});

  final PassengerWalletRepository repository;

  Future<Either<Failure, Unit>> call({required double amount}) {
    return repository.deductWalletBalance(amount: amount);
  }
}
