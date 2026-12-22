import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/dependencies_injection.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_bloc.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_event.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/screens/view_states/passenger_booking_summary_screen_loaded.dart';

class PassengerBookingSummaryScreen extends StatelessWidget {
  const PassengerBookingSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PassengerBookingSummaryBloc>(
      create: (_) =>
          sl<PassengerBookingSummaryBloc>()
            ..add(const PassengerBookingSummarySubscriptionRequested()),
      child: const PassengerBookingSummaryScreenLoaded(),
    );
  }
}
