import 'package:equatable/equatable.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_confirmation_request.dart';

abstract class PassengerPaymentEvent extends Equatable {
  const PassengerPaymentEvent();

  @override
  List<Object?> get props => const [];
}

class PassengerPaymentSubmitted extends PassengerPaymentEvent {
  const PassengerPaymentSubmitted({required this.request});

  final PassengerBookingConfirmationRequest request;

  @override
  List<Object?> get props => [request];
}

class PassengerPaymentStatusReset extends PassengerPaymentEvent {
  const PassengerPaymentStatusReset();
}
