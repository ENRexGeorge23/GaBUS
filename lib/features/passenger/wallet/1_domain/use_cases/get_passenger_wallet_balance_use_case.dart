import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';

class GetPassengerWalletBalanceUseCase {
  const GetPassengerWalletBalanceUseCase({required this.repository});

  final PassengerWalletRepository repository;

  Future<Either<Failure, double>> call() {
    return repository.getWalletBalance();
  }
}
