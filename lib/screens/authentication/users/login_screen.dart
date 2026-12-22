import 'package:flutter/material.dart';
import 'package:gabus_build/features/auth/2_presentation/screens/passenger_login_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  static const routeName = '/login_user';

  @override
  Widget build(BuildContext context) {
    return const PassengerLoginScreen();
  }
}
