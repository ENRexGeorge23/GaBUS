import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/check_username_availability_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/register_passenger_use_case.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_event.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_state.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/test_auth_data.dart';

void main() {
  group('PassengerRegisterBloc', () {
    test('emits submitting then success when registration succeeds', () async {
      final repository = FakeAuthRepository();
      final bloc = PassengerRegisterBloc(
        checkUsernameAvailabilityUseCase: CheckUsernameAvailabilityUseCase(
          repository: repository,
        ),
        registerPassengerUseCase: RegisterPassengerUseCase(
          repository: repository,
        ),
      );
      bloc.add(const PassengerRegisterSelectedGenderChanged('Male'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.selectedGender, 'Male');

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const PassengerRegisterState(
            status: PassengerRegisterStatus.submitting,
            selectedGender: 'Male',
          ),
          const PassengerRegisterState(
            status: PassengerRegisterStatus.success,
            message:
                'Please check your email and verify your account before logging in.',
            selectedGender: 'Male',
            session: testAuthSession,
          ),
        ]),
      );

      bloc.add(
        PassengerRegisterSubmitted(
          email: testRegistrationRequest.email,
          password: testRegistrationRequest.password,
          username: testRegistrationRequest.username,
          displayName: testRegistrationRequest.displayName,
          phoneNumber: testRegistrationRequest.phoneNumber,
          birthdate: testRegistrationRequest.birthdate,
          address: testRegistrationRequest.address,
        ),
      );

      await expectation;
      await bloc.close();
    });

    test('emits failure when username is unavailable', () async {
      final repository = FakeAuthRepository()
        ..usernameAvailabilityResult = const Right(false);
      final bloc = PassengerRegisterBloc(
        checkUsernameAvailabilityUseCase: CheckUsernameAvailabilityUseCase(
          repository: repository,
        ),
        registerPassengerUseCase: RegisterPassengerUseCase(
          repository: repository,
        ),
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const PassengerRegisterState(
            status: PassengerRegisterStatus.submitting,
          ),
          const PassengerRegisterState(
            status: PassengerRegisterStatus.failure,
            message: 'The username is already in use',
          ),
        ]),
      );

      bloc.add(
        PassengerRegisterSubmitted(
          email: testRegistrationRequest.email,
          password: testRegistrationRequest.password,
          username: testRegistrationRequest.username,
          displayName: testRegistrationRequest.displayName,
          phoneNumber: testRegistrationRequest.phoneNumber,
          birthdate: testRegistrationRequest.birthdate,
          address: testRegistrationRequest.address,
        ),
      );

      await expectation;
      await bloc.close();
    });

    test('emits failure when repository rejects duplicate email', () async {
      final repository = FakeAuthRepository()
        ..registerPassengerResult = const Left(
          AuthFailure(message: 'Email provided is already in use'),
        );
      final bloc = PassengerRegisterBloc(
        checkUsernameAvailabilityUseCase: CheckUsernameAvailabilityUseCase(
          repository: repository,
        ),
        registerPassengerUseCase: RegisterPassengerUseCase(
          repository: repository,
        ),
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const PassengerRegisterState(
            status: PassengerRegisterStatus.submitting,
          ),
          const PassengerRegisterState(
            status: PassengerRegisterStatus.failure,
            message: 'Email provided is already in use',
          ),
        ]),
      );

      bloc.add(
        PassengerRegisterSubmitted(
          email: testRegistrationRequest.email,
          password: testRegistrationRequest.password,
          username: testRegistrationRequest.username,
          displayName: testRegistrationRequest.displayName,
          phoneNumber: testRegistrationRequest.phoneNumber,
          birthdate: testRegistrationRequest.birthdate,
          address: testRegistrationRequest.address,
        ),
      );

      await expectation;
      await bloc.close();
    });
  });
}
