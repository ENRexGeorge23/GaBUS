import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/repositories/passenger_booking_repository.dart';

class ReleasePassengerSeatSelectionUseCase {
  const ReleasePassengerSeatSelectionUseCase({required this.repository});

  final PassengerBookingRepository repository;

  Future<Either<Failure, Unit>> call({
    required String busNumber,
    required DateTime travelDateTime,
    required List<String> seatKeys,
  }) {
    return repository.releaseSeatSelection(
      busNumber: busNumber,
      travelDateTime: travelDateTime,
      seatKeys: seatKeys,
    );
  }
}
