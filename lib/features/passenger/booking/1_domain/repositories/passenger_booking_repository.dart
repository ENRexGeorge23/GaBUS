import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/cancelled_passenger_booking.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_confirmation_request.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';

abstract class PassengerBookingRepository {
  Stream<List<PassengerBookingRecord>> watchLatestBookings({int limit = 1});

  Future<Either<Failure, PassengerBookingRecord>> confirmBooking({
    required PassengerBookingConfirmationRequest request,
  });

  Future<Either<Failure, Unit>> rollbackConfirmedBooking({
    required PassengerBookingConfirmationRequest request,
  });

  Future<Either<Failure, CancelledPassengerBooking>> cancelLatestBooking({
    required String currentPassword,
  });

  Future<Either<Failure, Unit>> restoreCancelledBooking({
    required CancelledPassengerBooking cancellation,
  });

  Future<Either<Failure, Unit>> releaseSeatSelection({
    required String busNumber,
    required DateTime travelDateTime,
    required List<String> seatKeys,
  });
}
