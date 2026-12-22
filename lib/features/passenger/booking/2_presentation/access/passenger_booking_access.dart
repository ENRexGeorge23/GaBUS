import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/dependencies_injection.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/cancelled_passenger_booking.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_confirmation_request.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/cancel_latest_passenger_booking_use_case.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/confirm_passenger_booking_use_case.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/release_passenger_seat_selection_use_case.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/watch_latest_passenger_bookings_use_case.dart';

Stream<List<PassengerBookingRecord>> watchLatestPassengerBookings({
  int limit = 1,
}) {
  return sl<WatchLatestPassengerBookingsUseCase>()(limit: limit);
}

Future<Either<Failure, PassengerBookingRecord>> confirmPassengerBooking({
  required PassengerBookingConfirmationRequest request,
}) {
  return sl<ConfirmPassengerBookingUseCase>()(request: request);
}

Future<Either<Failure, CancelledPassengerBooking>>
cancelLatestPassengerBooking({
  required String currentPassword,
}) {
  return sl<CancelLatestPassengerBookingUseCase>()(
    currentPassword: currentPassword,
  );
}

Future<Either<Failure, Unit>> releasePassengerSeatSelection({
  required String busNumber,
  required DateTime travelDateTime,
  required List<String> seatKeys,
}) {
  return sl<ReleasePassengerSeatSelectionUseCase>()(
    busNumber: busNumber,
    travelDateTime: travelDateTime,
    seatKeys: seatKeys,
  );
}
