import 'package:flutter/material.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/screens/passenger_booking_summary_screen.dart';

/// Temporary compatibility wrapper while the legacy home screen is still in
/// `lib/screens/`. The booking summary itself now lives under `lib/features/`.
class BookingWidget extends StatelessWidget {
  const BookingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const PassengerBookingSummaryScreen();
  }
}
