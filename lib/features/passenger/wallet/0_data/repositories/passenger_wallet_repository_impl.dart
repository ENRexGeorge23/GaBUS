import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/wallet/0_data/data_sources/passenger_wallet_remote_data_source.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/entities/booking_charge_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/entities/wallet_credit_transaction.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';

class PassengerWalletRepositoryImpl implements PassengerWalletRepository {
  const PassengerWalletRepositoryImpl({required this.remoteDataSource});

  final PassengerWalletRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, double>> getWalletBalance() async {
    try {
      final balance = await remoteDataSource.getWalletBalance();
      return Right(balance);
    } on FirebaseException catch (error) {
      return Left(_mapFirebaseFailure(error));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to load wallet balance.'),
      );
    }
  }

  @override
  Future<Either<Failure, WalletCreditTransaction>> topUpWallet({
    required double amount,
    required String currentPassword,
  }) async {
    if (amount <= 0) {
      return const Left(
        ValidationFailure(message: 'Amount must be greater than zero.'),
      );
    }

    if (currentPassword.trim().isEmpty) {
      return const Left(
        ValidationFailure(message: 'Current password is required.'),
      );
    }

    try {
      final transaction = await remoteDataSource.topUpWallet(
        amount: amount,
        currentPassword: currentPassword,
      );
      return Right(transaction);
    } on FirebaseAuthException catch (error) {
      return Left(_mapAuthFailure(error));
    } on FirebaseException catch (error) {
      return Left(_mapFirebaseFailure(error));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to add funds right now.'),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> deductWalletBalance({
    required double amount,
  }) async {
    if (amount <= 0) {
      return const Left(
        ValidationFailure(message: 'Amount must be greater than zero.'),
      );
    }

    try {
      await remoteDataSource.deductWalletBalance(amount: amount);
      return const Right(unit);
    } on FirebaseException catch (error) {
      return Left(_mapFirebaseFailure(error));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to deduct wallet balance right now.'),
      );
    }
  }

  @override
  Future<Either<Failure, WalletCreditTransaction>> applyRefundCredit({
    required double amount,
  }) async {
    if (amount <= 0) {
      return const Left(
        ValidationFailure(message: 'Refund amount must be greater than zero.'),
      );
    }

    try {
      final transaction = await remoteDataSource.applyRefundCredit(
        amount: amount,
      );
      return Right(transaction);
    } on FirebaseException catch (error) {
      return Left(_mapFirebaseFailure(error));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to apply the refund right now.'),
      );
    }
  }

  @override
  Stream<List<BookingChargeTransaction>> watchBookingChargeTransactions() {
    return remoteDataSource.watchBookingChargeTransactions();
  }

  @override
  Stream<List<WalletCreditTransaction>> watchWalletCreditTransactions() {
    return remoteDataSource.watchWalletCreditTransactions();
  }

  Failure _mapFirebaseFailure(FirebaseException error) {
    switch (error.code) {
      case 'network-request-failed':
      case 'unavailable':
        return const NetworkFailure(
          message: 'Network error. Please check your connection.',
        );
      case 'user-not-found':
        return const AuthFailure(message: 'No authenticated user found.');
      default:
        return ServerFailure(
          message: error.message ?? 'Unable to load wallet data.',
        );
    }
  }

  Failure _mapAuthFailure(FirebaseAuthException error) {
    switch (error.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthFailure(message: 'Incorrect password.');
      case 'too-many-requests':
        return const AuthFailure(
          message: 'Too many attempts. Please try again later.',
        );
      case 'network-request-failed':
        return const NetworkFailure(
          message: 'Network error. Please check your connection.',
        );
      case 'user-not-found':
        return const AuthFailure(message: 'No authenticated user found.');
      default:
        return AuthFailure(
          message: error.message ?? 'Unable to verify your account.',
        );
    }
  }
}
