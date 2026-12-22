import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/release_passenger_seat_selection_use_case.dart';

import '../../support/fake_passenger_booking_repository.dart';

void main() {
  test('forwards the release request to the repository', () async {
    final repository = FakePassengerBookingRepository();
    final useCase = ReleasePassengerSeatSelectionUseCase(repository: repository);
    final travelDateTime = DateTime(2026, 3, 30, 8);

    final result = await useCase(
      busNumber: 'Bus-9',
      travelDateTime: travelDateTime,
      seatKeys: const ['1A', '1B'],
    );

    expect(result, repository.releaseSeatSelectionResult);
    expect(repository.releaseSeatSelectionCallCount, 1);
    expect(repository.lastReleaseBusNumber, 'Bus-9');
    expect(repository.lastReleaseTravelDateTime, travelDateTime);
    expect(repository.lastReleaseSeatKeys, const ['1A', '1B']);
  });
}
