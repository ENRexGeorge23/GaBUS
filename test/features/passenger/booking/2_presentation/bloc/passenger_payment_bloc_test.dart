import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/get_current_auth_session_use_case.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_confirmation_request.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/confirm_passenger_booking_use_case.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_payment_bloc.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_payment_event.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_payment_state.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/get_passenger_wallet_balance_use_case.dart';

import '../../../../auth/support/fake_auth_repository.dart';
import '../../../wallet/support/fake_passenger_wallet_repository.dart';
import '../../support/fake_passenger_booking_repository.dart';

void main() {
  group('PassengerPaymentBloc', () {
    test('emits failure when there is no active auth session', () async {
      final authRepository = FakeAuthRepository()..currentAuthSession = null;
      final bookingRepository = FakePassengerBookingRepository();
      final walletRepository = FakePassengerWalletRepository();
      final bloc = PassengerPaymentBloc(
        getCurrentAuthSessionUseCase: GetCurrentAuthSessionUseCase(
          repository: authRepository,
        ),
        getPassengerWalletBalanceUseCase: GetPassengerWalletBalanceUseCase(
          repository: walletRepository,
        ),
        confirmPassengerBookingUseCase: ConfirmPassengerBookingUseCase(
          bookingRepository: bookingRepository,
          walletRepository: walletRepository,
        ),
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const PassengerPaymentState(
            status: PassengerPaymentStatus.submitting,
          ),
          const PassengerPaymentState(
            status: PassengerPaymentStatus.failure,
            message: 'Please sign in to continue with this payment.',
          ),
        ]),
      );

      bloc.add(PassengerPaymentSubmitted(request: _request()));

      await expectation;
      expect(bookingRepository.confirmBookingCallCount, 0);
      await bloc.close();
    });

    test('emits failure when wallet balance lookup fails', () async {
      final authRepository = FakeAuthRepository();
      final bookingRepository = FakePassengerBookingRepository();
      final walletRepository = FakePassengerWalletRepository()
        ..walletBalanceResult = const Left(
          ServerFailure(message: 'Unable to load the wallet balance.'),
        );
      final bloc = PassengerPaymentBloc(
        getCurrentAuthSessionUseCase: GetCurrentAuthSessionUseCase(
          repository: authRepository,
        ),
        getPassengerWalletBalanceUseCase: GetPassengerWalletBalanceUseCase(
          repository: walletRepository,
        ),
        confirmPassengerBookingUseCase: ConfirmPassengerBookingUseCase(
          bookingRepository: bookingRepository,
          walletRepository: walletRepository,
        ),
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const PassengerPaymentState(
            status: PassengerPaymentStatus.submitting,
          ),
          const PassengerPaymentState(
            status: PassengerPaymentStatus.failure,
            message: 'Unable to load the wallet balance.',
          ),
        ]),
      );

      bloc.add(PassengerPaymentSubmitted(request: _request()));

      await expectation;
      expect(bookingRepository.confirmBookingCallCount, 0);
      await bloc.close();
    });

    test('emits failure when wallet balance is insufficient', () async {
      final authRepository = FakeAuthRepository();
      final bookingRepository = FakePassengerBookingRepository();
      final walletRepository = FakePassengerWalletRepository()
        ..walletBalanceResult = const Right(50);
      final bloc = PassengerPaymentBloc(
        getCurrentAuthSessionUseCase: GetCurrentAuthSessionUseCase(
          repository: authRepository,
        ),
        getPassengerWalletBalanceUseCase: GetPassengerWalletBalanceUseCase(
          repository: walletRepository,
        ),
        confirmPassengerBookingUseCase: ConfirmPassengerBookingUseCase(
          bookingRepository: bookingRepository,
          walletRepository: walletRepository,
        ),
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const PassengerPaymentState(
            status: PassengerPaymentStatus.submitting,
          ),
          const PassengerPaymentState(
            status: PassengerPaymentStatus.failure,
            message: 'Insufficient balance. Please add more funds.',
          ),
        ]),
      );

      bloc.add(PassengerPaymentSubmitted(request: _request()));

      await expectation;
      expect(bookingRepository.confirmBookingCallCount, 0);
      await bloc.close();
    });

    test('emits success when payment confirmation succeeds', () async {
      final authRepository = FakeAuthRepository();
      final bookingRepository = FakePassengerBookingRepository();
      final walletRepository = FakePassengerWalletRepository();
      final bloc = PassengerPaymentBloc(
        getCurrentAuthSessionUseCase: GetCurrentAuthSessionUseCase(
          repository: authRepository,
        ),
        getPassengerWalletBalanceUseCase: GetPassengerWalletBalanceUseCase(
          repository: walletRepository,
        ),
        confirmPassengerBookingUseCase: ConfirmPassengerBookingUseCase(
          bookingRepository: bookingRepository,
          walletRepository: walletRepository,
        ),
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const PassengerPaymentState(
            status: PassengerPaymentStatus.submitting,
          ),
          PassengerPaymentState(
            status: PassengerPaymentStatus.success,
            booking: bookingRepository.confirmBookingResult.getOrElse(
              () => throw StateError('Expected a confirmed booking result.'),
            ),
          ),
        ]),
      );

      bloc.add(PassengerPaymentSubmitted(request: _request()));

      await expectation;
      expect(bookingRepository.confirmBookingCallCount, 1);
      expect(walletRepository.deductWalletBalanceCallCount, 1);
      await bloc.close();
    });
  });
}

PassengerBookingConfirmationRequest _request() {
  return PassengerBookingConfirmationRequest(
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
}
