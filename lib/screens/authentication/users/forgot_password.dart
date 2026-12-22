import 'package:flutter/material.dart';
import 'package:gabus_build/features/auth/2_presentation/screens/passenger_forgot_password_screen.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  static const routeName = '/forgot_password';

  @override
  Widget build(BuildContext context) {
    return const PassengerForgotPasswordScreen();
  }
}
