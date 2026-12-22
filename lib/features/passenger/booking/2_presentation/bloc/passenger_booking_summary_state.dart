import 'package:equatable/equatable.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';

enum PassengerBookingSummaryStatus { initial, loading, loaded, empty, failure }

enum PassengerBookingSummaryActionStatus {
  idle,
  cancelling,
  cancellationSuccess,
  cancellationFailure,
}

enum PassengerBookingCardType { active, past, cancelled }

class PassengerBookingSummaryState extends Equatable {
  const PassengerBookingSummaryState({
    this.status = PassengerBookingSummaryStatus.initial,
    this.actionStatus = PassengerBookingSummaryActionStatus.idle,
    this.message = '',
    this.booking,
    this.bookingCardType,
    this.isCancellationRestricted = false,
  });

  final PassengerBookingSummaryStatus status;
  final PassengerBookingSummaryActionStatus actionStatus;
  final String message;
  final PassengerBookingRecord? booking;
  final PassengerBookingCardType? bookingCardType;
  final bool isCancellationRestricted;

  bool get isLoading => status == PassengerBookingSummaryStatus.loading;
  bool get isCancelling =>
      actionStatus == PassengerBookingSummaryActionStatus.cancelling;

  PassengerBookingSummaryState copyWith({
    PassengerBookingSummaryStatus? status,
    PassengerBookingSummaryActionStatus? actionStatus,
    String? message,
    PassengerBookingRecord? booking,
    PassengerBookingCardType? bookingCardType,
    bool? isCancellationRestricted,
    bool clearMessage = false,
    bool clearBooking = false,
    bool clearBookingCardType = false,
  }) {
    return PassengerBookingSummaryState(
      status: status ?? this.status,
      actionStatus: actionStatus ?? this.actionStatus,
      message: clearMessage ? '' : message ?? this.message,
      booking: clearBooking ? null : booking ?? this.booking,
      bookingCardType: clearBookingCardType
          ? null
          : bookingCardType ?? this.bookingCardType,
      isCancellationRestricted:
          isCancellationRestricted ?? this.isCancellationRestricted,
    );
  }

  @override
  List<Object?> get props => [
    status,
    actionStatus,
    message,
    booking,
    bookingCardType,
    isCancellationRestricted,
  ];
}
