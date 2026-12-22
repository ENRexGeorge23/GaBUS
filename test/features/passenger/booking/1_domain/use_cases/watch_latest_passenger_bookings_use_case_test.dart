import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/watch_latest_passenger_bookings_use_case.dart';

import '../../support/fake_passenger_booking_repository.dart';

void main() {
  test('forwards the limit to the repository stream', () async {
    final repository = FakePassengerBookingRepository();
    final useCase = WatchLatestPassengerBookingsUseCase(repository: repository);

    final bookings = await useCase(limit: 2).first;

    expect(bookings, repository.latestBookings);
    expect(repository.lastLimit, 2);
  });
}
