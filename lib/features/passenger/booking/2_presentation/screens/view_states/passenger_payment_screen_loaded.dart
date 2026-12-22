import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/bus/bus_providers/bus_provider.dart';
import 'package:gabus_build/common/size_config.dart';
import 'package:gabus_build/common/theme_helper.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_confirmation_request.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/access/passenger_booking_access.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_payment_bloc.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_payment_event.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_payment_state.dart';
import 'package:gabus_build/providers/receipt_provider.dart';
import 'package:gabus_build/providers/seat_selection_provider.dart';
import 'package:gabus_build/providers/selected_seat_provider.dart';
import 'package:gabus_build/providers/terminal_provider.dart';
import 'package:gabus_build/providers/terminal_seats_provider.dart';
import 'package:gabus_build/providers/user_provider.dart';
import 'package:gabus_build/screens/book_from_screen.dart';
import 'package:gabus_build/screens/receipt_screen.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PassengerPaymentScreenLoaded extends StatefulWidget {
  const PassengerPaymentScreenLoaded({super.key});

  @override
  State<PassengerPaymentScreenLoaded> createState() =>
      _PassengerPaymentScreenLoadedState();
}

class _PassengerPaymentScreenLoadedState
    extends State<PassengerPaymentScreenLoaded> {
  Timer? _transactionTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final terminalSeatsProvider = Provider.of<TerminalSeatsProvider>(
        context,
        listen: false,
      );
      terminalSeatsProvider.generateRandomId();
      terminalSeatsProvider.getCurrentDateTime();
    });

    _startTransactionTimer(seconds: 30);
  }

  @override
  void dispose() {
    _transactionTimer?.cancel();
    super.dispose();
  }

  void _startTransactionTimer({required int seconds}) {
    _transactionTimer?.cancel();
    _transactionTimer = Timer(
      Duration(seconds: seconds),
      _onTransactionTimeout,
    );
  }

  Future<void> _onTransactionTimeout() async {
    final seatSelectionProvider = Provider.of<SeatSelectionProvider>(
      context,
      listen: false,
    );
    final busProvider = Provider.of<BusProvider>(context, listen: false);
    final busNumber = busProvider.currentBus?.busNumber;
    final selectedSeats = List<String>.from(
      seatSelectionProvider.selectedSeats,
    );

    if (busNumber != null && selectedSeats.isNotEmpty) {
      await releasePassengerSeatSelection(
        busNumber: busNumber,
        travelDateTime: busProvider.dateTime,
        seatKeys: selectedSeats,
      );
    }

    if (!mounted) {
      return;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reservation Failed'),
          content: const Text(
            'You did not complete the transaction within the allotted time.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                _transactionTimer?.cancel();
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushNamedAndRemoveUntil(
                  BookFromScreen.routeName,
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _handlePayNowPressed() async {
    if (context.read<PassengerPaymentBloc>().state.isSubmitting) {
      return;
    }

    _startTransactionTimer(seconds: 20);

    final password = await _showPasswordPrompt();
    if (password == null || !mounted) {
      return;
    }

    final request = _buildConfirmationRequest(currentPassword: password);
    if (request == null) {
      return;
    }

    context.read<PassengerPaymentBloc>().add(
      PassengerPaymentSubmitted(request: request),
    );
  }

  Future<String?> _showPasswordPrompt() async {
    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final controller = TextEditingController();
        return AlertDialog(
          title: Text(
            'Confirm Payment',
            style: TextStyle(
              color: const Color.fromARGB(255, 245, 147, 0),
              fontFamily: 'Inter',
              fontSize: SizeConfig.blockSizeHorizontal * 5,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Please verify your identity by inputing your current password before you can confirm the payment of ₱ ${Provider.of<TerminalSeatsProvider>(context, listen: false).fare}',
                style: TextStyle(
                  color: Colors.black,
                  fontFamily: 'Inter',
                  fontSize: SizeConfig.blockSizeHorizontal * 3.5,
                  fontWeight: FontWeight.normal,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                decoration: ThemeHelper().textInputDecoration(
                  'Confirm Password',
                  'Enter your password',
                ),
                obscureText: true,
                controller: controller,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Your Password is required';
                  }
                  return null;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            ElevatedButton(
              onPressed: () {
                final password = controller.text.trim();
                if (password.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please enter your password to confirm your payment.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.of(dialogContext).pop(password);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  PassengerBookingConfirmationRequest? _buildConfirmationRequest({
    required String currentPassword,
  }) {
    final terminalSeatsProvider = Provider.of<TerminalSeatsProvider>(
      context,
      listen: false,
    );
    final seatSelectionProvider = Provider.of<SeatSelectionProvider>(
      context,
      listen: false,
    );
    final selectedSeatProvider = Provider.of<SelectedSeatProvider>(
      context,
      listen: false,
    );
    final busProvider = Provider.of<BusProvider>(context, listen: false);
    final bus = busProvider.currentBus;
    final bookingDate = terminalSeatsProvider.date;
    final origin = terminalSeatsProvider.originBusStop?.title;
    final destination = terminalSeatsProvider.destinationBusStop?.title;
    final receiptId = terminalSeatsProvider.receiptId;
    final route = busProvider.selectedRoute;
    final selectedDate = busProvider.selectedDate;
    final selectedTime = busProvider.selectedTime;
    final fare = double.tryParse(terminalSeatsProvider.fare ?? '0') ?? 0;

    if (bookingDate == null ||
        origin == null ||
        destination == null ||
        receiptId == null ||
        route == null ||
        bus == null ||
        selectedDate == null ||
        selectedTime == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Booking details are incomplete. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      return null;
    }

    final travelDateLabel = DateFormat('MMM d, yyyy h:mm a').format(
      selectedDate.add(
        Duration(hours: selectedTime.hour, minutes: selectedTime.minute),
      ),
    );

    return PassengerBookingConfirmationRequest(
      receiptId: receiptId,
      bookingDate: bookingDate,
      origin: origin,
      destination: destination,
      fareAmount: fare,
      busNumber: bus.busNumber,
      plateNumber: bus.busPlateNumber,
      seatNumbers: List<String>.from(selectedSeatProvider.selectedSeats),
      seatKeys: List<String>.from(seatSelectionProvider.selectedSeats),
      travelDateTime: busProvider.dateTime,
      travelDateLabel: travelDateLabel,
      terminal: route,
      currentPassword: currentPassword,
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
    Color labelColor = Colors.black,
  }) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: TextFormField(
        controller: TextEditingController(text: value),
        readOnly: true,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(15),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            gapPadding: 4,
          ),
          label: Text(
            label,
            style: TextStyle(fontWeight: FontWeight.bold, color: labelColor),
          ),
          suffixIcon: Icon(icon, color: Colors.orange),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    final userProvider = Provider.of<UserProvider>(context);
    final terminalSeatsProvider = Provider.of<TerminalSeatsProvider>(context);
    final busProvider = Provider.of<BusProvider>(context, listen: false);
    final isOnTerminal = Provider.of<OnTerminalProvider>(
      context,
      listen: false,
    ).isOnTerminal;
    final bookingDate = terminalSeatsProvider.date;
    final bookingDateDisplay = bookingDate != null
        ? DateFormat('MMM d, yyyy hh:mm a').format(bookingDate)
        : 'Date not available';
    final travelDateDisplay =
        isOnTerminal &&
            busProvider.selectedDate != null &&
            busProvider.selectedTime != null
        ? DateFormat('MMM d, yyyy h:mm a').format(
            busProvider.selectedDate!.add(
              Duration(
                hours: busProvider.selectedTime!.hour,
                minutes: busProvider.selectedTime!.minute,
              ),
            ),
          )
        : bookingDateDisplay;
    final isVerified = userProvider.userData?['isVerified'] == true;

    return BlocConsumer<PassengerPaymentBloc, PassengerPaymentState>(
      listener: (context, state) {
        if (state.status == PassengerPaymentStatus.failure &&
            state.message.isNotEmpty) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          context.read<PassengerPaymentBloc>().add(
            const PassengerPaymentStatusReset(),
          );
        }

        if (state.status == PassengerPaymentStatus.success &&
            state.booking != null) {
          final booking = state.booking!;
          final receiptProvider = Provider.of<ReceiptProvider>(
            context,
            listen: false,
          );
          final seatSelectionProvider = Provider.of<SeatSelectionProvider>(
            context,
            listen: false,
          );

          _transactionTimer?.cancel();
          receiptProvider.createReceipt(
            id: booking.receiptId,
            date: booking.date,
            origin: booking.origin,
            destination: booking.destination,
            fare: booking.fare,
            busNum: booking.busNumber,
            plateNum: booking.plateNumber,
            seatNum: booking.seatNumbers,
            terminal: booking.terminal,
            travelDate: booking.travelDate,
          );
          seatSelectionProvider.clearSeats();

          Navigator.pushNamedAndRemoveUntil(
            context,
            ReceiptScreen.routeName,
            (route) => false,
          );
        }
      },
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            _startTransactionTimer(seconds: 30);
            FocusScope.of(context).unfocus();
          },
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              title: const Text(
                'Payment Details',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            body: SingleChildScrollView(
              child: Stack(
                children: [
                  Container(
                    height: SizeConfig.screenHeight,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.orange.shade500, Colors.orange.shade50],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          SizedBox(height: SizeConfig.screenHeight * 0.11),
                          Container(
                            margin: const EdgeInsets.all(7),
                            padding: const EdgeInsets.fromLTRB(25, 5, 25, 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  spreadRadius: 0.9,
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: SizeConfig.screenHeight * 0.01,
                                ),
                                _buildReadOnlyField(
                                  label: 'Receipt ID',
                                  value:
                                      terminalSeatsProvider.receiptId
                                          ?.toUpperCase() ??
                                      '',
                                  icon: Icons.receipt,
                                ),
                                _buildReadOnlyField(
                                  label: 'Booking Date',
                                  value: bookingDateDisplay,
                                  icon: Icons.date_range,
                                ),
                                _buildReadOnlyField(
                                  label: 'Origin',
                                  value:
                                      terminalSeatsProvider
                                          .originBusStop
                                          ?.title ??
                                      '',
                                  icon: Icons.pin_drop_outlined,
                                ),
                                _buildReadOnlyField(
                                  label: 'Destination',
                                  value:
                                      terminalSeatsProvider
                                          .destinationBusStop
                                          ?.title ??
                                      '',
                                  icon: Icons.pin_drop_outlined,
                                ),
                                _buildReadOnlyField(
                                  label: 'Travel Date',
                                  value: travelDateDisplay,
                                  icon: Icons.calendar_month,
                                ),
                                _buildReadOnlyField(
                                  label: 'Terminal Route',
                                  value: busProvider.selectedRoute ?? '',
                                  icon: Icons.fork_right_outlined,
                                ),
                                _buildReadOnlyField(
                                  label: 'Fare',
                                  value:
                                      '₱ ${terminalSeatsProvider.notDiscountedFare ?? terminalSeatsProvider.fare ?? '0.00'}',
                                  icon: Icons.attach_money_rounded,
                                ),
                                if (isVerified)
                                  _buildReadOnlyField(
                                    label: 'Discounted Fare',
                                    value:
                                        '₱ ${terminalSeatsProvider.fare ?? '0.00'}',
                                    icon: Icons.monetization_on,
                                    labelColor: Colors.green,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      margin: const EdgeInsets.all(10),
                      child: SizedBox(
                        height: 50,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: state.isSubmitting
                              ? null
                              : _handlePayNowPressed,
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(60, 15, 60, 15),
                            child: state.isSubmitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.black,
                                    ),
                                  )
                                : Text(
                                    'Pay Now',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Inter',
                                      fontSize:
                                          SizeConfig.blockSizeHorizontal * 4.5,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
