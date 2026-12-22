import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/dependencies_injection.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/screens/view_states/passenger_forgot_password_screen_loaded.dart';

class PassengerForgotPasswordScreen extends StatelessWidget {
  const PassengerForgotPasswordScreen({super.key, this.bloc});

  final ForgotPasswordBloc? bloc;

  @override
  Widget build(BuildContext context) {
    if (bloc != null) {
      return BlocProvider<ForgotPasswordBloc>.value(
        value: bloc!,
        child: const PassengerForgotPasswordScreenLoaded(),
      );
    }

    return BlocProvider<ForgotPasswordBloc>(
      create: (_) => sl<ForgotPasswordBloc>(),
      child: const PassengerForgotPasswordScreenLoaded(),
    );
  }
}
