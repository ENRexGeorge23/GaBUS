import 'package:equatable/equatable.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';

abstract class PassengerBookingSummaryEvent extends Equatable {
  const PassengerBookingSummaryEvent();

  @override
  List<Object?> get props => const [];
}

class PassengerBookingSummarySubscriptionRequested
    extends PassengerBookingSummaryEvent {
  const PassengerBookingSummarySubscriptionRequested({this.limit = 1});

  final int limit;

  @override
  List<Object?> get props => [limit];
}

class PassengerBookingSummaryStreamUpdated
    extends PassengerBookingSummaryEvent {
  const PassengerBookingSummaryStreamUpdated({required this.bookings});

  final List<PassengerBookingRecord> bookings;

  @override
  List<Object?> get props => [bookings];
}

class PassengerBookingSummaryStreamFailed extends PassengerBookingSummaryEvent {
  const PassengerBookingSummaryStreamFailed({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

class PassengerBookingSummaryCancellationRequested
    extends PassengerBookingSummaryEvent {
  const PassengerBookingSummaryCancellationRequested({
    required this.currentPassword,
  });

  final String currentPassword;

  @override
  List<Object?> get props => [currentPassword];
}

class PassengerBookingSummaryFeedbackCleared
    extends PassengerBookingSummaryEvent {
  const PassengerBookingSummaryFeedbackCleared();
}
