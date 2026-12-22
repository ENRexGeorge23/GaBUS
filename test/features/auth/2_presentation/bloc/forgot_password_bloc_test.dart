import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/send_password_reset_email_use_case.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_event.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_state.dart';

import '../../support/fake_auth_repository.dart';

void main() {
  group('ForgotPasswordBloc', () {
    test('emits submitting then success on reset email success', () async {
      final repository = FakeAuthRepository();
      final bloc = ForgotPasswordBloc(
        sendPasswordResetEmailUseCase: SendPasswordResetEmailUseCase(
          repository: repository,
        ),
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const ForgotPasswordState(status: ForgotPasswordStatus.submitting),
          const ForgotPasswordState(
            status: ForgotPasswordStatus.success,
            message: 'Password reset email sent to passenger@example.com',
          ),
        ]),
      );

      bloc.add(const ForgotPasswordSubmitted(email: 'passenger@example.com'));

      await expectation;
      await bloc.close();
    });

    test('emits submitting then failure on reset email failure', () async {
      final repository = FakeAuthRepository()
        ..sendPasswordResetEmailResult = const Left(
          AuthFailure(message: 'Invalid email address.'),
        );
      final bloc = ForgotPasswordBloc(
        sendPasswordResetEmailUseCase: SendPasswordResetEmailUseCase(
          repository: repository,
        ),
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const ForgotPasswordState(status: ForgotPasswordStatus.submitting),
          const ForgotPasswordState(
            status: ForgotPasswordStatus.failure,
            message: 'Invalid email address.',
          ),
        ]),
      );

      bloc.add(const ForgotPasswordSubmitted(email: 'bad-email'));

      await expectation;
      await bloc.close();
    });
  });
}
