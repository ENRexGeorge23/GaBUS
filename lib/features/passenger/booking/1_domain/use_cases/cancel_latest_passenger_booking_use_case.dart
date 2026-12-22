import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/cancelled_passenger_booking.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/repositories/passenger_booking_repository.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';

class CancelLatestPassengerBookingUseCase {
  const CancelLatestPassengerBookingUseCase({
    required this.bookingRepository,
    required this.walletRepository,
  });

  final PassengerBookingRepository bookingRepository;
  final PassengerWalletRepository walletRepository;

  Future<Either<Failure, CancelledPassengerBooking>> call({
    required String currentPassword,
  }) async {
    final cancellationResult = await bookingRepository.cancelLatestBooking(
      currentPassword: currentPassword,
    );

    if (cancellationResult.isLeft()) {
      return cancellationResult;
    }

    final cancelledBooking = cancellationResult.getOrElse(
      () => throw StateError('Cancellation result unexpectedly missing.'),
    );

    final refundResult = await walletRepository.applyRefundCredit(
      amount: cancelledBooking.refundAmount,
    );

    return refundResult.fold((refundFailure) async {
      final restoreResult = await bookingRepository.restoreCancelledBooking(
        cancellation: cancelledBooking,
      );

      return restoreResult.fold(
        (_) => Left(
          ServerFailure(
            message:
                '${refundFailure.message} The cancelled booking could not be restored automatically. Please contact support.',
          ),
        ),
        (_) => Left(refundFailure),
      );
    }, (_) async => Right(cancelledBooking));
  }
}
