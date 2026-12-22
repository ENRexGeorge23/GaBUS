import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/entities/booking_charge_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/entities/wallet_credit_transaction.dart';

abstract class PassengerWalletRepository {
  Future<Either<Failure, double>> getWalletBalance();

  Future<Either<Failure, WalletCreditTransaction>> topUpWallet({
    required double amount,
    required String currentPassword,
  });

  Future<Either<Failure, Unit>> deductWalletBalance({
    required double amount,
  });

  Future<Either<Failure, WalletCreditTransaction>> applyRefundCredit({
    required double amount,
  });

  Stream<List<WalletCreditTransaction>> watchWalletCreditTransactions();

  Stream<List<BookingChargeTransaction>> watchBookingChargeTransactions();
}
