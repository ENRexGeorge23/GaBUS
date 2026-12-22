import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/cancelled_passenger_booking.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_confirmation_request.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/repositories/passenger_booking_repository.dart';

class FakePassengerBookingRepository implements PassengerBookingRepository {
  Stream<List<PassengerBookingRecord>>? watchLatestBookingsStream;
  List<PassengerBookingRecord> latestBookings = [
    PassengerBookingRecord(
      receiptId: 'receipt-1',
      date: DateTime(2026, 3, 28, 8),
      fare: '75',
      origin: 'Terminal A',
      destination: 'Terminal B',
      seatNumbers: const ['1A'],
      travelDate: 'Mar 28, 2026 8:00 AM',
      terminal: 'Route 1',
      plateNumber: 'ABC123',
      busNumber: 'Bus-9',
    ),
  ];
  Either<Failure, PassengerBookingRecord> confirmBookingResult = Right(
    PassengerBookingRecord(
      receiptId: 'receipt-1',
      date: DateTime(2026, 3, 28, 8),
      fare: '75.00',
      origin: 'Terminal A',
      destination: 'Terminal B',
      seatNumbers: const ['1A'],
      travelDate: 'Mar 28, 2026 8:00 AM',
      terminal: 'Route 1',
      plateNumber: 'ABC123',
      busNumber: 'Bus-9',
    ),
  );
  Either<Failure, CancelledPassengerBooking> cancelLatestBookingResult = Right(
    CancelledPassengerBooking(
      booking: PassengerBookingRecord(
        receiptId: 'receipt-1',
        date: DateTime(2026, 3, 28, 8),
        fare: '37.50',
        origin: 'Terminal A',
        destination: 'Terminal B',
        seatNumbers: const ['1A'],
        travelDate: 'Mar 29, 2026 9:00 AM',
        terminal: 'Route 1',
        plateNumber: 'ABC123',
        busNumber: 'Bus-9',
        description: 'Cancelled - 50% refund issued',
      ),
      originalBooking: PassengerBookingRecord(
        receiptId: 'receipt-1',
        date: DateTime(2026, 3, 28, 8),
        fare: '75.00',
        origin: 'Terminal A',
        destination: 'Terminal B',
        seatNumbers: const ['1A'],
        travelDate: 'Mar 30, 2026 8:00 AM',
        terminal: 'Route 1',
        plateNumber: 'ABC123',
        busNumber: 'Bus-9',
      ),
      refundAmount: 37.5,
    ),
  );
  Either<Failure, Unit> rollbackConfirmedBookingResult = const Right(unit);
  Either<Failure, Unit> restoreCancelledBookingResult = const Right(unit);
  Either<Failure, Unit> releaseSeatSelectionResult = const Right(unit);

  int? lastLimit;
  PassengerBookingConfirmationRequest? lastConfirmationRequest;
  PassengerBookingConfirmationRequest? lastRollbackRequest;
  String? lastCancellationPassword;
  CancelledPassengerBooking? lastRestoreCancellation;
  String? lastReleaseBusNumber;
  DateTime? lastReleaseTravelDateTime;
  List<String>? lastReleaseSeatKeys;
  int confirmBookingCallCount = 0;
  int rollbackConfirmedBookingCallCount = 0;
  int cancelLatestBookingCallCount = 0;
  int restoreCancelledBookingCallCount = 0;
  int releaseSeatSelectionCallCount = 0;

  @override
  Stream<List<PassengerBookingRecord>> watchLatestBookings({int limit = 1}) {
    lastLimit = limit;
    return watchLatestBookingsStream ?? Stream.value(latestBookings);
  }

  @override
  Future<Either<Failure, PassengerBookingRecord>> confirmBooking({
    required PassengerBookingConfirmationRequest request,
  }) async {
    confirmBookingCallCount++;
    lastConfirmationRequest = request;
    return confirmBookingResult;
  }

  @override
  Future<Either<Failure, Unit>> rollbackConfirmedBooking({
    required PassengerBookingConfirmationRequest request,
  }) async {
    rollbackConfirmedBookingCallCount++;
    lastRollbackRequest = request;
    return rollbackConfirmedBookingResult;
  }

  @override
  Future<Either<Failure, CancelledPassengerBooking>> cancelLatestBooking({
    required String currentPassword,
  }) async {
    cancelLatestBookingCallCount++;
    lastCancellationPassword = currentPassword;
    return cancelLatestBookingResult;
  }

  @override
  Future<Either<Failure, Unit>> restoreCancelledBooking({
    required CancelledPassengerBooking cancellation,
  }) async {
    restoreCancelledBookingCallCount++;
    lastRestoreCancellation = cancellation;
    return restoreCancelledBookingResult;
  }

  @override
  Future<Either<Failure, Unit>> releaseSeatSelection({
    required String busNumber,
    required DateTime travelDateTime,
    required List<String> seatKeys,
  }) async {
    releaseSeatSelectionCallCount++;
    lastReleaseBusNumber = busNumber;
    lastReleaseTravelDateTime = travelDateTime;
    lastReleaseSeatKeys = seatKeys;
    return releaseSeatSelectionResult;
  }
}
