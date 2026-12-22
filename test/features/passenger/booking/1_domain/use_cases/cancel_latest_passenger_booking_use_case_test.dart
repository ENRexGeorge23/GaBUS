import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/cancel_latest_passenger_booking_use_case.dart';

import '../../../wallet/support/fake_passenger_wallet_repository.dart';
import '../../support/fake_passenger_booking_repository.dart';

void main() {
  test('cancels the booking then applies the wallet refund credit', () async {
    final bookingRepository = FakePassengerBookingRepository();
    final walletRepository = FakePassengerWalletRepository();
    final useCase = CancelLatestPassengerBookingUseCase(
      bookingRepository: bookingRepository,
      walletRepository: walletRepository,
    );

    final result = await useCase(currentPassword: 'secret');

    expect(result, bookingRepository.cancelLatestBookingResult);
    expect(bookingRepository.cancelLatestBookingCallCount, 1);
    expect(bookingRepository.lastCancellationPassword, 'secret');
    expect(walletRepository.applyRefundCreditCallCount, 1);
    expect(walletRepository.lastRefundAmount, 37.5);
    expect(bookingRepository.restoreCancelledBookingCallCount, 0);
  });

  test('does not apply a refund when cancellation fails', () async {
    final bookingRepository = FakePassengerBookingRepository();
    final walletRepository = FakePassengerWalletRepository();
    final useCase = CancelLatestPassengerBookingUseCase(
      bookingRepository: bookingRepository,
      walletRepository: walletRepository,
    );
    bookingRepository.cancelLatestBookingResult = const Left(
      ValidationFailure(message: 'No active booking found to cancel.'),
    );

    final result = await useCase(currentPassword: 'secret');

    expect(result, bookingRepository.cancelLatestBookingResult);
    expect(walletRepository.applyRefundCreditCallCount, 0);
    expect(bookingRepository.restoreCancelledBookingCallCount, 0);
  });

  test('restores the booking when wallet crediting fails', () async {
    final bookingRepository = FakePassengerBookingRepository();
    final walletRepository = FakePassengerWalletRepository();
    final useCase = CancelLatestPassengerBookingUseCase(
      bookingRepository: bookingRepository,
      walletRepository: walletRepository,
    );
    walletRepository.applyRefundCreditResult = const Left(
      ServerFailure(message: 'Unable to apply the refund right now.'),
    );

    final result = await useCase(currentPassword: 'secret');

    expect(result, walletRepository.applyRefundCreditResult);
    expect(walletRepository.applyRefundCreditCallCount, 1);
    expect(bookingRepository.restoreCancelledBookingCallCount, 1);
    expect(
      bookingRepository.lastRestoreCancellation,
      bookingRepository.cancelLatestBookingResult.getOrElse(
        () => throw StateError('Expected a cancelled booking value.'),
      ),
    );
  });

  test(
    'returns a restore failure when wallet crediting and restore both fail',
    () async {
      final bookingRepository = FakePassengerBookingRepository();
      final walletRepository = FakePassengerWalletRepository();
      final useCase = CancelLatestPassengerBookingUseCase(
        bookingRepository: bookingRepository,
        walletRepository: walletRepository,
      );
      walletRepository.applyRefundCreditResult = const Left(
        ServerFailure(message: 'Unable to apply the refund right now.'),
      );
      bookingRepository.restoreCancelledBookingResult = const Left(
        ServerFailure(
          message: 'Unable to restore the cancelled booking right now.',
        ),
      );

      final result = await useCase(currentPassword: 'secret');

      expect(result, isA<Left<Failure, dynamic>>());
      final failure = result.swap().getOrElse(
        () => throw StateError('Expected a failure result.'),
      );
      expect(failure, isA<ServerFailure>());
      expect(
        failure.message,
        'Unable to apply the refund right now. The cancelled booking could not be restored automatically. Please contact support.',
      );
      expect(bookingRepository.restoreCancelledBookingCallCount, 1);
    },
  );
}
