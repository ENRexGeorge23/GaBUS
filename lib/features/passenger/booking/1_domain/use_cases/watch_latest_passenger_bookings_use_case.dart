import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/repositories/passenger_booking_repository.dart';

class WatchLatestPassengerBookingsUseCase {
  const WatchLatestPassengerBookingsUseCase({required this.repository});

  final PassengerBookingRepository repository;

  Stream<List<PassengerBookingRecord>> call({int limit = 1}) {
    return repository.watchLatestBookings(limit: limit);
  }
}
