import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/dependencies_injection.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_sign_in_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/screens/view_states/passenger_login_screen_loaded.dart';

class PassengerLoginScreen extends StatelessWidget {
  const PassengerLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PassengerSignInBloc>(
      create: (_) => sl<PassengerSignInBloc>(),
      child: const PassengerLoginScreenLoaded(),
    );
  }
}
