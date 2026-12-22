import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/sign_in_passenger_use_case.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_sign_in_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_sign_in_event.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_sign_in_state.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/test_auth_data.dart';

void main() {
  group('PassengerSignInBloc', () {
    test('emits submitting then success when sign in succeeds', () async {
      final repository = FakeAuthRepository();
      final useCase = SignInPassengerUseCase(repository: repository);
      final bloc = PassengerSignInBloc(signInPassengerUseCase: useCase);

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const PassengerSignInState(status: PassengerSignInStatus.submitting),
          const PassengerSignInState(
            status: PassengerSignInStatus.success,
            session: testAuthSession,
          ),
        ]),
      );

      bloc.add(
        const PassengerSignInSubmitted(
          emailOrUsername: 'success@example.com',
          password: 'secret123',
        ),
      );

      await expectation;
      await bloc.close();
    });

    test('emits submitting then failure when sign in fails', () async {
      final repository = FakeAuthRepository()
        ..signInPassengerResult = const Left(
          AuthFailure(message: 'Invalid email/username or password.'),
        );
      final useCase = SignInPassengerUseCase(repository: repository);
      final bloc = PassengerSignInBloc(signInPassengerUseCase: useCase);

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const PassengerSignInState(status: PassengerSignInStatus.submitting),
          const PassengerSignInState(
            status: PassengerSignInStatus.failure,
            message: 'Invalid email/username or password.',
          ),
        ]),
      );

      bloc.add(
        const PassengerSignInSubmitted(
          emailOrUsername: 'wrong-user',
          password: 'bad-pass',
        ),
      );

      await expectation;
      await bloc.close();
    });
  });
}
