import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/get_current_auth_session_use_case.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/confirm_passenger_booking_use_case.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_payment_event.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_payment_state.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/get_passenger_wallet_balance_use_case.dart';

/// Coordinates the migrated passenger payment flow while legacy providers still
/// supply the selected route, seats, and fare details.
class PassengerPaymentBloc
    extends Bloc<PassengerPaymentEvent, PassengerPaymentState> {
  PassengerPaymentBloc({
    required this.getCurrentAuthSessionUseCase,
    required this.getPassengerWalletBalanceUseCase,
    required this.confirmPassengerBookingUseCase,
  }) : super(const PassengerPaymentState()) {
    on<PassengerPaymentSubmitted>(_onSubmitted);
    on<PassengerPaymentStatusReset>(_onStatusReset);
  }

  final GetCurrentAuthSessionUseCase getCurrentAuthSessionUseCase;
  final GetPassengerWalletBalanceUseCase getPassengerWalletBalanceUseCase;
  final ConfirmPassengerBookingUseCase confirmPassengerBookingUseCase;

  Future<void> _onSubmitted(
    PassengerPaymentSubmitted event,
    Emitter<PassengerPaymentState> emit,
  ) async {
    if (state.isSubmitting) {
      return;
    }

    emit(
      state.copyWith(
        status: PassengerPaymentStatus.submitting,
        message: '',
        clearBooking: true,
      ),
    );

    final currentSession = getCurrentAuthSessionUseCase();
    if (currentSession == null) {
      emit(
        state.copyWith(
          status: PassengerPaymentStatus.failure,
          message: 'Please sign in to continue with this payment.',
          clearBooking: true,
        ),
      );
      return;
    }

    final walletBalanceResult = await getPassengerWalletBalanceUseCase();
    final walletBalance = walletBalanceResult.fold<double?>((failure) {
      emit(
        state.copyWith(
          status: PassengerPaymentStatus.failure,
          message: failure.message,
          clearBooking: true,
        ),
      );
      return null;
    }, (balance) => balance);

    if (walletBalance == null) {
      return;
    }

    if (walletBalance < event.request.fareAmount) {
      emit(
        state.copyWith(
          status: PassengerPaymentStatus.failure,
          message: 'Insufficient balance. Please add more funds.',
          clearBooking: true,
        ),
      );
      return;
    }

    final bookingResult = await confirmPassengerBookingUseCase(
      request: event.request,
    );
    bookingResult.fold(
      (failure) => emit(
        state.copyWith(
          status: PassengerPaymentStatus.failure,
          message: failure.message,
          clearBooking: true,
        ),
      ),
      (booking) => emit(
        state.copyWith(
          status: PassengerPaymentStatus.success,
          message: '',
          booking: booking,
        ),
      ),
    );
  }

  void _onStatusReset(
    PassengerPaymentStatusReset event,
    Emitter<PassengerPaymentState> emit,
  ) {
    emit(state.copyWith(status: PassengerPaymentStatus.initial, message: ''));
  }
}
