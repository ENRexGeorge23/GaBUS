import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_bloc.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_event.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_state.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/widgets/passenger_latest_booking_card.dart';

class PassengerBookingSummaryScreenLoaded extends StatelessWidget {
  const PassengerBookingSummaryScreenLoaded({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<
      PassengerBookingSummaryBloc,
      PassengerBookingSummaryState
    >(
      listenWhen: (previous, current) =>
          previous.actionStatus != current.actionStatus &&
          current.actionStatus != PassengerBookingSummaryActionStatus.idle,
      listener: (context, state) {
        final isSuccess =
            state.actionStatus ==
            PassengerBookingSummaryActionStatus.cancellationSuccess;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: isSuccess ? Colors.green : Colors.red,
            ),
          );
        context.read<PassengerBookingSummaryBloc>().add(
          const PassengerBookingSummaryFeedbackCleared(),
        );
      },
      builder: (context, state) {
        switch (state.status) {
          case PassengerBookingSummaryStatus.initial:
          case PassengerBookingSummaryStatus.loading:
            return const _BookingMessageCard(
              message: 'Loading reservations...',
            );
          case PassengerBookingSummaryStatus.empty:
            return const _BookingMessageCard(
              message:
                  "Haven't found the perfect trip yet?\nKeep looking! Your next adventure is waiting.",
            );
          case PassengerBookingSummaryStatus.failure:
            return _BookingMessageCard(
              message: state.message.isEmpty
                  ? 'Could not load your latest reservation.'
                  : state.message,
              isError: true,
            );
          case PassengerBookingSummaryStatus.loaded:
            final booking = state.booking;
            final bookingCardType = state.bookingCardType;
            if (booking == null || bookingCardType == null) {
              return const _BookingMessageCard(
                message: 'Loading reservations...',
              );
            }

            return Stack(
              children: [
                IgnorePointer(
                  ignoring: state.isCancelling,
                  child: PassengerLatestBookingCard(
                    booking: booking,
                    bookingCardType: bookingCardType,
                    isCancellationRestricted: state.isCancellationRestricted,
                    onTap: () => _showBookingDetails(
                      context: context,
                      booking: booking,
                      bookingCardType: bookingCardType,
                      isCancellationRestricted: state.isCancellationRestricted,
                    ),
                  ),
                ),
                if (state.isCancelling)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color.fromRGBO(255, 255, 255, 0.55),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            );
        }
      },
    );
  }

  Future<void> _showBookingDetails({
    required BuildContext context,
    required PassengerBookingRecord booking,
    required PassengerBookingCardType bookingCardType,
    required bool isCancellationRestricted,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            'Ticket Details',
            style: TextStyle(
              color: Color.fromARGB(255, 245, 147, 0),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Payment to GaBus',
                  style: TextStyle(
                    color: Color.fromARGB(255, 245, 147, 0),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _BookingDetailRow(
                  label: 'Travel Date',
                  value: booking.travelDate,
                ),
                _BookingDetailRow(label: 'Bus Route', value: booking.terminal),
                _BookingDetailRow(label: 'Origin', value: booking.origin),
                _BookingDetailRow(
                  label: 'Destination',
                  value: booking.destination,
                ),
                _BookingDetailRow(
                  label: 'Bus Number',
                  value: booking.busNumber,
                ),
                _BookingDetailRow(
                  label: 'Bus Plate Number',
                  value: booking.plateNumber,
                ),
                _BookingDetailRow(
                  label: 'Seats',
                  value: booking.seatNumbers.join(', '),
                ),
                _BookingDetailRow(
                  label: 'Amount',
                  value: '₱ ${booking.fare}',
                  isEmphasized: true,
                ),
                const Divider(height: 32),
                _BookingDetailRow(
                  label: 'Receipt ID',
                  value: booking.receiptId.toUpperCase(),
                ),
                if (booking.description != null &&
                    booking.description!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    booking.description!,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (bookingCardType == PassengerBookingCardType.active &&
                    isCancellationRestricted) ...[
                  const SizedBox(height: 20),
                  const Text(
                    'Today is your travel day and cancellation is restricted.',
                    style: TextStyle(
                      color: Color.fromARGB(255, 245, 147, 0),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                if (bookingCardType == PassengerBookingCardType.cancelled) ...[
                  const SizedBox(height: 20),
                  const Text(
                    'This reservation was already cancelled.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (bookingCardType == PassengerBookingCardType.past) ...[
                  const SizedBox(height: 20),
                  const Text(
                    'This reservation is already in the past.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Close'),
            ),
            if (bookingCardType == PassengerBookingCardType.active &&
                !isCancellationRestricted)
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  final password = await _showCancellationPasswordPrompt(
                    context,
                  );
                  if (password == null || !context.mounted) {
                    return;
                  }

                  Navigator.of(dialogContext).pop();
                  context.read<PassengerBookingSummaryBloc>().add(
                    PassengerBookingSummaryCancellationRequested(
                      currentPassword: password,
                    ),
                  );
                },
                child: const Text('Cancel Reservation'),
              ),
          ],
        );
      },
    );
  }

  Future<String?> _showCancellationPasswordPrompt(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text(
            'Cancel Reservation',
            style: TextStyle(
              color: Color.fromARGB(255, 245, 147, 0),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Are you sure you want to cancel the reservation? Only 50% of the reservation fee will be refunded.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                  hintText: 'Enter your password',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () {
                final password = controller.text.trim();
                if (password.isEmpty) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please enter your password to cancel your reservation.',
                        ),
                      ),
                    );
                  return;
                }

                Navigator.of(dialogContext).pop(password);
              },
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );
  }
}

class _BookingMessageCard extends StatelessWidget {
  const _BookingMessageCard({required this.message, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 253, 210, 146),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: isError ? FontWeight.bold : FontWeight.normal,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingDetailRow extends StatelessWidget {
  const _BookingDetailRow({
    required this.label,
    required this.value,
    this.isEmphasized = false,
  });

  final String label;
  final String value;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: isEmphasized ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
