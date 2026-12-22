import 'package:equatable/equatable.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';

class CancelledPassengerBooking extends Equatable {
  const CancelledPassengerBooking({
    required this.booking,
    required this.originalBooking,
    required this.refundAmount,
  });

  /// Post-cancellation snapshot shown to the current UI.
  final PassengerBookingRecord booking;

  /// Preserves the original booking so the cancellation can be restored if
  /// wallet crediting fails after the booking has already been cancelled.
  final PassengerBookingRecord originalBooking;
  final double refundAmount;

  @override
  List<Object?> get props => [booking, originalBooking, refundAmount];
}
