import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/dependencies_injection.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_payment_bloc.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/screens/view_states/passenger_payment_screen_loaded.dart';

class PassengerPaymentScreen extends StatelessWidget {
  const PassengerPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PassengerPaymentBloc>(
      create: (_) => sl<PassengerPaymentBloc>(),
      child: const PassengerPaymentScreenLoaded(),
    );
  }
}
