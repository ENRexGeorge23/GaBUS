import 'package:flutter/material.dart';
import 'package:gabus_build/features/auth/2_presentation/screens/passenger_register_screen.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  static const routeName = '/register';

  @override
  Widget build(BuildContext context) {
    return const PassengerRegisterScreen();
  }
}
