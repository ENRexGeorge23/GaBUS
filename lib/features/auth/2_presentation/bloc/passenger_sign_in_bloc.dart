import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/sign_in_passenger_use_case.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_sign_in_event.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_sign_in_state.dart';

class PassengerSignInBloc
    extends Bloc<PassengerSignInEvent, PassengerSignInState> {
  PassengerSignInBloc({required this.signInPassengerUseCase})
    : super(const PassengerSignInState()) {
    on<PassengerSignInSubmitted>(_onSubmitted);
    on<PassengerSignInStatusReset>(_onStatusReset);
  }

  final SignInPassengerUseCase signInPassengerUseCase;

  Future<void> _onSubmitted(
    PassengerSignInSubmitted event,
    Emitter<PassengerSignInState> emit,
  ) async {
    emit(
      state.copyWith(
        status: PassengerSignInStatus.submitting,
        message: '',
        resetSession: true,
      ),
    );

    final result = await signInPassengerUseCase(
      emailOrUsername: event.emailOrUsername,
      password: event.password,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PassengerSignInStatus.failure,
          message: failure.message,
          resetSession: true,
        ),
      ),
      (session) => emit(
        state.copyWith(
          status: PassengerSignInStatus.success,
          message: '',
          session: session,
        ),
      ),
    );
  }

  void _onStatusReset(
    PassengerSignInStatusReset event,
    Emitter<PassengerSignInState> emit,
  ) {
    emit(state.copyWith(status: PassengerSignInStatus.initial, message: ''));
  }
}
