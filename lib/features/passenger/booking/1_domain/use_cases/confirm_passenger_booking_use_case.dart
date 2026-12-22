import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_confirmation_request.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/repositories/passenger_booking_repository.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';

class ConfirmPassengerBookingUseCase {
  const ConfirmPassengerBookingUseCase({
    required this.bookingRepository,
    required this.walletRepository,
  });

  final PassengerBookingRepository bookingRepository;
  final PassengerWalletRepository walletRepository;

  Future<Either<Failure, PassengerBookingRecord>> call({
    required PassengerBookingConfirmationRequest request,
  }) async {
    final bookingResult = await bookingRepository.confirmBooking(
      request: request,
    );

    if (bookingResult.isLeft()) {
      return bookingResult;
    }

    final confirmedBooking = bookingResult.getOrElse(
      () => throw StateError('Booking result unexpectedly missing.'),
    );
    final walletResult = await walletRepository.deductWalletBalance(
      amount: request.fareAmount,
    );

    return walletResult.fold((walletFailure) async {
      final rollbackResult = await bookingRepository.rollbackConfirmedBooking(
        request: request,
      );

      return rollbackResult.fold(
        (_) => Left(
          ServerFailure(
            message:
                '${walletFailure.message} The booking could not be rolled back automatically. Please contact support.',
          ),
        ),
        (_) => Left(walletFailure),
      );
    }, (_) async => Right(confirmedBooking));
  }
}
