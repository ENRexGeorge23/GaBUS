import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/check_username_availability_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/register_passenger_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/send_password_reset_email_use_case.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/screens/passenger_forgot_password_screen.dart';
import 'package:gabus_build/features/auth/2_presentation/screens/passenger_register_screen.dart';
import 'package:gabus_build/screens/authentication/users/login_screen.dart';

import '../../support/fake_auth_repository.dart';

void main() {
  testWidgets(
    'successful register navigates to login and shows verification message',
    (tester) async {
      final repository = FakeAuthRepository();
      final bloc = PassengerRegisterBloc(
        checkUsernameAvailabilityUseCase: CheckUsernameAvailabilityUseCase(
          repository: repository,
        ),
        registerPassengerUseCase: RegisterPassengerUseCase(
          repository: repository,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          routes: {
            LoginScreen.routeName: (_) =>
                const Scaffold(body: Text('LOGIN_SCREEN')),
          },
          home: PassengerRegisterScreen(bloc: bloc),
        ),
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'Passenger One');
      await tester.enterText(find.byType(TextFormField).at(1), 'passenger_1');
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'passenger@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(3), '+639123456789');
      await tester.enterText(find.byType(TextFormField).at(4), 'Jan 1, 2000');
      await tester.enterText(find.byType(TextFormField).at(5), 'Cebu City');
      await tester.enterText(find.byType(TextFormField).at(6), 'secret123');
      await tester.enterText(find.byType(TextFormField).at(7), 'secret123');

      final registerButton = find.widgetWithText(ElevatedButton, 'Register');
      await tester.ensureVisible(registerButton);
      await tester.tap(registerButton);
      await tester.pumpAndSettle();

      expect(find.text('LOGIN_SCREEN'), findsOneWidget);
      expect(
        find.text(
          'Please check your email and verify your account before logging in.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('forgot password success shows snackbar', (tester) async {
    final repository = FakeAuthRepository();
    final bloc = ForgotPasswordBloc(
      sendPasswordResetEmailUseCase: SendPasswordResetEmailUseCase(
        repository: repository,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));

    await tester.pumpWidget(
      MaterialApp(home: PassengerForgotPasswordScreen(bloc: bloc)),
    );

    await tester.enterText(
      find.byType(TextFormField).first,
      'passenger@example.com',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Send'));
    await tester.pumpAndSettle();

    expect(
      find.text('Password reset email sent to passenger@example.com'),
      findsOneWidget,
    );
  });
}
