import 'package:flutter/material.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_state.dart';
import 'package:intl/intl.dart';

/// Feature-owned ticket summary card for the passenger home screen.
class PassengerLatestBookingCard extends StatelessWidget {
  const PassengerLatestBookingCard({
    required this.booking,
    required this.bookingCardType,
    required this.isCancellationRestricted,
    required this.onTap,
    super.key,
  });

  final PassengerBookingRecord booking;
  final PassengerBookingCardType bookingCardType;
  final bool isCancellationRestricted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final travelDate = _parseTravelDate(booking.travelDate);
    final headline = _buildHeadline();
    final supportingText = _buildSupportingText(travelDate);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.12),
                  blurRadius: 18,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 244, 144, 45),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              booking.origin.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const _TicketDivider(),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Icon(
                              Icons.directions_bus_filled_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const _TicketDivider(),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              booking.destination.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Origin',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            '₱ ${booking.fare}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              'Destination',
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  color: Colors.orange.shade300,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: const Row(
                    children: [
                      SizedBox(width: 8),
                      Expanded(child: _PerforatedDivider()),
                      SizedBox(width: 8),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.orange.shade300,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _TicketInfoColumn(
                        value: _formatDateLabel(travelDate),
                        label: 'Date',
                        alignment: CrossAxisAlignment.start,
                      ),
                      _TicketInfoColumn(
                        value: headline,
                        label: supportingText,
                        alignment: CrossAxisAlignment.center,
                      ),
                      _TicketInfoColumn(
                        value: _seatSummary(),
                        label: _seatLabel(),
                        alignment: CrossAxisAlignment.end,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _buildHeadline() {
    switch (bookingCardType) {
      case PassengerBookingCardType.cancelled:
        return 'Cancelled';
      case PassengerBookingCardType.past:
        return 'Past Trip';
      case PassengerBookingCardType.active:
        return _formatDepartureTime();
    }
  }

  String _buildSupportingText(DateTime? travelDate) {
    switch (bookingCardType) {
      case PassengerBookingCardType.cancelled:
        return '50% refund issued';
      case PassengerBookingCardType.past:
        return 'Trip already completed';
      case PassengerBookingCardType.active:
        if (isCancellationRestricted) {
          return 'Travel day, no cancellation';
        }
        return 'Departure Time';
    }
  }

  String _formatDateLabel(DateTime? travelDate) {
    if (travelDate == null) {
      return booking.travelDate.split(' ').take(2).join(' ');
    }

    return DateFormat('MMM d').format(travelDate);
  }

  String _formatDepartureTime() {
    final travelDate = _parseTravelDate(booking.travelDate);
    if (travelDate == null) {
      return booking.travelDate;
    }

    return DateFormat('h:mm a').format(travelDate);
  }

  String _seatSummary() {
    final seats = booking.seatNumbers.join(', ');
    if (seats.length <= 10) {
      return seats;
    }

    return '${seats.substring(0, 10)}...';
  }

  String _seatLabel() {
    return booking.seatNumbers.length > 1 ? 'Seats' : 'Seat';
  }

  DateTime? _parseTravelDate(String rawValue) {
    const patterns = <String>[
      'MMM d, yyyy h:mm a',
      'MMM d, yyyy hh:mm a',
      'MMM d, yyyy',
    ];

    for (final pattern in patterns) {
      try {
        return DateFormat(pattern).parseLoose(rawValue);
      } catch (_) {
        continue;
      }
    }

    return null;
  }
}

class _TicketDivider extends StatelessWidget {
  const _TicketDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white, width: 2),
      ),
    );
  }
}

class _PerforatedDivider extends StatelessWidget {
  const _PerforatedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 8).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => const SizedBox(
              width: 4,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TicketInfoColumn extends StatelessWidget {
  const _TicketInfoColumn({
    required this.value,
    required this.label,
    required this.alignment,
  });

  final String value;
  final String label;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: _textAlignFor(alignment),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: _textAlignFor(alignment),
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  TextAlign _textAlignFor(CrossAxisAlignment alignment) {
    switch (alignment) {
      case CrossAxisAlignment.start:
        return TextAlign.start;
      case CrossAxisAlignment.end:
        return TextAlign.end;
      default:
        return TextAlign.center;
    }
  }
}
