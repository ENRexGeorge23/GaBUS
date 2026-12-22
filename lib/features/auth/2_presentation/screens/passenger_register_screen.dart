import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/dependencies_injection.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/screens/view_states/passenger_register_screen_loaded.dart';

class PassengerRegisterScreen extends StatelessWidget {
  const PassengerRegisterScreen({super.key, this.bloc});

  final PassengerRegisterBloc? bloc;

  @override
  Widget build(BuildContext context) {
    if (bloc != null) {
      return BlocProvider<PassengerRegisterBloc>.value(
        value: bloc!,
        child: const PassengerRegisterScreenLoaded(),
      );
    }

    return BlocProvider<PassengerRegisterBloc>(
      create: (_) => sl<PassengerRegisterBloc>(),
      child: const PassengerRegisterScreenLoaded(),
    );
  }
}
