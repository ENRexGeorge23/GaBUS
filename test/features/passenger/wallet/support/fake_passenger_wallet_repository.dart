import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/entities/booking_charge_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/entities/wallet_credit_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';

class FakePassengerWalletRepository implements PassengerWalletRepository {
  Either<Failure, double> walletBalanceResult = const Right(250);
  Either<Failure, WalletCreditTransaction> topUpWalletResult = Right(
    WalletCreditTransaction(amount: 150, timestamp: DateTime(2026, 3, 28, 9)),
  );
  Either<Failure, Unit> deductWalletBalanceResult = const Right(unit);
  Either<Failure, WalletCreditTransaction> applyRefundCreditResult = Right(
    WalletCreditTransaction(amount: 37.5, timestamp: DateTime(2026, 3, 28, 10)),
  );
  List<WalletCreditTransaction> walletCredits = [
    WalletCreditTransaction(amount: 150, timestamp: DateTime(2026, 3, 28, 9)),
  ];
  List<BookingChargeTransaction> bookingCharges = [
    BookingChargeTransaction(date: DateTime(2026, 3, 28, 8), fare: '75'),
  ];

  int getWalletBalanceCallCount = 0;
  int topUpWalletCallCount = 0;
  int deductWalletBalanceCallCount = 0;
  int applyRefundCreditCallCount = 0;
  int watchWalletCreditsCallCount = 0;
  int watchBookingChargesCallCount = 0;
  double? lastTopUpAmount;
  String? lastTopUpPassword;
  double? lastDeductAmount;
  double? lastRefundAmount;

  @override
  Future<Either<Failure, double>> getWalletBalance() async {
    getWalletBalanceCallCount++;
    return walletBalanceResult;
  }

  @override
  Future<Either<Failure, WalletCreditTransaction>> topUpWallet({
    required double amount,
    required String currentPassword,
  }) async {
    topUpWalletCallCount++;
    lastTopUpAmount = amount;
    lastTopUpPassword = currentPassword;
    return topUpWalletResult;
  }

  @override
  Future<Either<Failure, Unit>> deductWalletBalance({
    required double amount,
  }) async {
    deductWalletBalanceCallCount++;
    lastDeductAmount = amount;
    return deductWalletBalanceResult;
  }

  @override
  Future<Either<Failure, WalletCreditTransaction>> applyRefundCredit({
    required double amount,
  }) async {
    applyRefundCreditCallCount++;
    lastRefundAmount = amount;
    return applyRefundCreditResult;
  }

  @override
  Stream<List<BookingChargeTransaction>> watchBookingChargeTransactions() {
    watchBookingChargesCallCount++;
    return Stream.value(bookingCharges);
  }

  @override
  Stream<List<WalletCreditTransaction>> watchWalletCreditTransactions() {
    watchWalletCreditsCallCount++;
    return Stream.value(walletCredits);
  }
}
