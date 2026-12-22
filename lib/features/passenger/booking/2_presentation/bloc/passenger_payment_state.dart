import 'package:equatable/equatable.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';

enum PassengerPaymentStatus { initial, submitting, success, failure }

class PassengerPaymentState extends Equatable {
  const PassengerPaymentState({
    this.status = PassengerPaymentStatus.initial,
    this.message = '',
    this.booking,
  });

  final PassengerPaymentStatus status;
  final String message;
  final PassengerBookingRecord? booking;

  bool get isSubmitting => status == PassengerPaymentStatus.submitting;

  PassengerPaymentState copyWith({
    PassengerPaymentStatus? status,
    String? message,
    PassengerBookingRecord? booking,
    bool clearBooking = false,
  }) {
    return PassengerPaymentState(
      status: status ?? this.status,
      message: message ?? this.message,
      booking: clearBooking ? null : booking ?? this.booking,
    );
  }

  @override
  List<Object?> get props => [status, message, booking];
}
