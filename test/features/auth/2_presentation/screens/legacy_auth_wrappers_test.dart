import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:gabus_build/dependencies_injection.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/check_username_availability_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/register_passenger_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/send_password_reset_email_use_case.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/screens/passenger_forgot_password_screen.dart';
import 'package:gabus_build/features/auth/2_presentation/screens/passenger_register_screen.dart';
import 'package:gabus_build/screens/authentication/users/forgot_password.dart';
import 'package:gabus_build/screens/authentication/users/register_screen.dart';

import '../../support/fake_auth_repository.dart';

void main() {
  setUp(() async {
    await sl.reset();
    final repository = FakeAuthRepository();
    sl.registerFactory<PassengerRegisterBloc>(
      () => PassengerRegisterBloc(
        checkUsernameAvailabilityUseCase: CheckUsernameAvailabilityUseCase(
          repository: repository,
        ),
        registerPassengerUseCase: RegisterPassengerUseCase(
          repository: repository,
        ),
      ),
    );
    sl.registerFactory<ForgotPasswordBloc>(
      () => ForgotPasswordBloc(
        sendPasswordResetEmailUseCase: SendPasswordResetEmailUseCase(
          repository: repository,
        ),
      ),
    );
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('register wrapper renders the new feature screen', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

    expect(find.byType(PassengerRegisterScreen), findsOneWidget);
  });

  testWidgets('forgot password wrapper renders the new feature screen', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordScreen()));

    expect(find.byType(PassengerForgotPasswordScreen), findsOneWidget);
  });
}
