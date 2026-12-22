import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/send_password_reset_email_use_case.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_event.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_state.dart';

class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  ForgotPasswordBloc({required this.sendPasswordResetEmailUseCase})
    : super(const ForgotPasswordState()) {
    on<ForgotPasswordSubmitted>(_onSubmitted);
    on<ForgotPasswordStatusReset>(_onStatusReset);
  }

  final SendPasswordResetEmailUseCase sendPasswordResetEmailUseCase;

  Future<void> _onSubmitted(
    ForgotPasswordSubmitted event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    emit(state.copyWith(status: ForgotPasswordStatus.submitting, message: ''));

    final result = await sendPasswordResetEmailUseCase(email: event.email);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          message: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: ForgotPasswordStatus.success,
          message: 'Password reset email sent to ${event.email.trim()}',
        ),
      ),
    );
  }

  void _onStatusReset(
    ForgotPasswordStatusReset event,
    Emitter<ForgotPasswordState> emit,
  ) {
    emit(state.copyWith(status: ForgotPasswordStatus.initial, message: ''));
  }
}
