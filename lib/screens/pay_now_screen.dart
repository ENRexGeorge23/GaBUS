import 'package:flutter/material.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/screens/passenger_payment_screen.dart';

/// Legacy route wrapper kept so existing navigation continues to work while the
/// payment flow is migrated into the booking feature.
class PayNowScreen extends StatelessWidget {
  const PayNowScreen({super.key});

  static const routeName = '/confirm-payment';

  @override
  Widget build(BuildContext context) {
    return const PassengerPaymentScreen();
  }
}
