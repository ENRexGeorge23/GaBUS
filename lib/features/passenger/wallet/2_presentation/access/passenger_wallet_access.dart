import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/dependencies_injection.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/entities/booking_charge_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/entities/wallet_credit_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/apply_passenger_wallet_refund_credit_use_case.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/deduct_passenger_wallet_balance_use_case.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/get_passenger_wallet_balance_use_case.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/top_up_passenger_wallet_use_case.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/watch_passenger_wallet_booking_charge_transactions_use_case.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/watch_passenger_wallet_credit_transactions_use_case.dart';

Future<double> getCurrentPassengerWalletBalanceOrZero() async {
  final result = await sl<GetPassengerWalletBalanceUseCase>()();
  return result.getOrElse(() => 0);
}

Stream<List<WalletCreditTransaction>> watchPassengerWalletCreditTransactions() {
  return sl<WatchPassengerWalletCreditTransactionsUseCase>()();
}

Stream<List<BookingChargeTransaction>>
watchPassengerWalletBookingChargeTransactions() {
  return sl<WatchPassengerWalletBookingChargeTransactionsUseCase>()();
}

Future<Either<Failure, WalletCreditTransaction>> topUpCurrentPassengerWallet({
  required double amount,
  required String currentPassword,
}) {
  return sl<TopUpPassengerWalletUseCase>()(
    amount: amount,
    currentPassword: currentPassword,
  );
}

Future<Either<Failure, Unit>> deductCurrentPassengerWalletBalance({
  required double amount,
}) {
  return sl<DeductPassengerWalletBalanceUseCase>()(amount: amount);
}

Future<Either<Failure, WalletCreditTransaction>>
applyCurrentPassengerWalletRefundCredit({
  required double amount,
}) {
  return sl<ApplyPassengerWalletRefundCreditUseCase>()(amount: amount);
}
