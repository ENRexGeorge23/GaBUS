import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_confirmation_request.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/confirm_passenger_booking_use_case.dart';

import '../../../wallet/support/fake_passenger_wallet_repository.dart';
import '../../support/fake_passenger_booking_repository.dart';

void main() {
  test('confirms the booking then deducts the wallet balance', () async {
    final bookingRepository = FakePassengerBookingRepository();
    final walletRepository = FakePassengerWalletRepository();
    final useCase = ConfirmPassengerBookingUseCase(
      bookingRepository: bookingRepository,
      walletRepository: walletRepository,
    );
    final request = PassengerBookingConfirmationRequest(
      receiptId: 'receipt-1',
      bookingDate: DateTime(2026, 3, 28, 9),
      origin: 'Terminal A',
      destination: 'Terminal B',
      fareAmount: 75,
      busNumber: 'Bus-9',
      plateNumber: 'ABC123',
      seatNumbers: const ['1A'],
      seatKeys: const ['1A'],
      travelDateTime: DateTime(2026, 3, 30, 8),
      travelDateLabel: 'Mar 30, 2026 8:00 AM',
      terminal: 'Route 1',
      currentPassword: 'secret',
    );

    final result = await useCase(request: request);

    expect(result, bookingRepository.confirmBookingResult);
    expect(bookingRepository.confirmBookingCallCount, 1);
    expect(bookingRepository.lastConfirmationRequest, request);
    expect(walletRepository.deductWalletBalanceCallCount, 1);
    expect(walletRepository.lastDeductAmount, 75);
    expect(bookingRepository.rollbackConfirmedBookingCallCount, 0);
  });

  test('does not deduct the wallet when booking confirmation fails', () async {
    final bookingRepository = FakePassengerBookingRepository();
    final walletRepository = FakePassengerWalletRepository();
    final useCase = ConfirmPassengerBookingUseCase(
      bookingRepository: bookingRepository,
      walletRepository: walletRepository,
    );
    final request = PassengerBookingConfirmationRequest(
      receiptId: 'receipt-1',
      bookingDate: DateTime(2026, 3, 28, 9),
      origin: 'Terminal A',
      destination: 'Terminal B',
      fareAmount: 75,
      busNumber: 'Bus-9',
      plateNumber: 'ABC123',
      seatNumbers: const ['1A'],
      seatKeys: const ['1A'],
      travelDateTime: DateTime(2026, 3, 30, 8),
      travelDateLabel: 'Mar 30, 2026 8:00 AM',
      terminal: 'Route 1',
      currentPassword: 'secret',
    );
    bookingRepository.confirmBookingResult = const Left(
      ValidationFailure(message: 'Seat unavailable'),
    );

    final result = await useCase(request: request);

    expect(result, bookingRepository.confirmBookingResult);
    expect(walletRepository.deductWalletBalanceCallCount, 0);
    expect(bookingRepository.rollbackConfirmedBookingCallCount, 0);
  });

  test('rolls back the booking when wallet deduction fails', () async {
    final bookingRepository = FakePassengerBookingRepository();
    final walletRepository = FakePassengerWalletRepository();
    final useCase = ConfirmPassengerBookingUseCase(
      bookingRepository: bookingRepository,
      walletRepository: walletRepository,
    );
    final request = PassengerBookingConfirmationRequest(
      receiptId: 'receipt-1',
      bookingDate: DateTime(2026, 3, 28, 9),
      origin: 'Terminal A',
      destination: 'Terminal B',
      fareAmount: 75,
      busNumber: 'Bus-9',
      plateNumber: 'ABC123',
      seatNumbers: const ['1A'],
      seatKeys: const ['1A'],
      travelDateTime: DateTime(2026, 3, 30, 8),
      travelDateLabel: 'Mar 30, 2026 8:00 AM',
      terminal: 'Route 1',
      currentPassword: 'secret',
    );
    walletRepository.deductWalletBalanceResult = const Left(
      ServerFailure(message: 'Unable to deduct the fare right now.'),
    );

    final result = await useCase(request: request);

    expect(result, walletRepository.deductWalletBalanceResult);
    expect(walletRepository.deductWalletBalanceCallCount, 1);
    expect(bookingRepository.rollbackConfirmedBookingCallCount, 1);
    expect(bookingRepository.lastRollbackRequest, request);
  });

  test(
    'returns a rollback failure when wallet deduction and rollback both fail',
    () async {
      final bookingRepository = FakePassengerBookingRepository();
      final walletRepository = FakePassengerWalletRepository();
      final useCase = ConfirmPassengerBookingUseCase(
        bookingRepository: bookingRepository,
        walletRepository: walletRepository,
      );
      final request = PassengerBookingConfirmationRequest(
        receiptId: 'receipt-1',
        bookingDate: DateTime(2026, 3, 28, 9),
        origin: 'Terminal A',
        destination: 'Terminal B',
        fareAmount: 75,
        busNumber: 'Bus-9',
        plateNumber: 'ABC123',
        seatNumbers: const ['1A'],
        seatKeys: const ['1A'],
        travelDateTime: DateTime(2026, 3, 30, 8),
        travelDateLabel: 'Mar 30, 2026 8:00 AM',
        terminal: 'Route 1',
        currentPassword: 'secret',
      );
      walletRepository.deductWalletBalanceResult = const Left(
        ServerFailure(message: 'Unable to deduct the fare right now.'),
      );
      bookingRepository.rollbackConfirmedBookingResult = const Left(
        ServerFailure(message: 'Unable to roll back the booking right now.'),
      );

      final result = await useCase(request: request);

      expect(result, isA<Left<Failure, dynamic>>());
      final failure = result.swap().getOrElse(
        () => throw StateError('Expected a failure result.'),
      );
      expect(failure, isA<ServerFailure>());
      expect(
        failure.message,
        'Unable to deduct the fare right now. The booking could not be rolled back automatically. Please contact support.',
      );
      expect(bookingRepository.rollbackConfirmedBookingCallCount, 1);
    },
  );
}
