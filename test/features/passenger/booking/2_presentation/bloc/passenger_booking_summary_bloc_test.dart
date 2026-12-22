import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/cancel_latest_passenger_booking_use_case.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/watch_latest_passenger_bookings_use_case.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_bloc.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_event.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_state.dart';

import '../../support/fake_passenger_booking_repository.dart';
import '../../../wallet/support/fake_passenger_wallet_repository.dart';

void main() {
  group('PassengerBookingSummaryBloc', () {
    test(
      'emits a loaded active booking when the latest booking stream updates',
      () async {
        final controller = StreamController<List<PassengerBookingRecord>>();
        final bookingRepository = FakePassengerBookingRepository()
          ..watchLatestBookingsStream = controller.stream
          ..latestBookings = [_futureActiveBooking()];
        final bloc = PassengerBookingSummaryBloc(
          watchLatestPassengerBookingsUseCase:
              WatchLatestPassengerBookingsUseCase(
                repository: bookingRepository,
              ),
          cancelLatestPassengerBookingUseCase:
              CancelLatestPassengerBookingUseCase(
                bookingRepository: bookingRepository,
                walletRepository: FakePassengerWalletRepository(),
              ),
        );

        final expectation = expectLater(
          bloc.stream,
          emitsInOrder([
            const PassengerBookingSummaryState(
              status: PassengerBookingSummaryStatus.loading,
            ),
            PassengerBookingSummaryState(
              status: PassengerBookingSummaryStatus.loaded,
              booking: bookingRepository.latestBookings.first,
              bookingCardType: PassengerBookingCardType.active,
              isCancellationRestricted: false,
            ),
          ]),
        );

        bloc.add(const PassengerBookingSummarySubscriptionRequested());
        controller.add(bookingRepository.latestBookings);

        await expectation;
        expect(bookingRepository.lastLimit, 1);
        await controller.close();
        await bloc.close();
      },
    );

    test('emits an empty state when there are no bookings', () async {
      final controller = StreamController<List<PassengerBookingRecord>>();
      final bookingRepository = FakePassengerBookingRepository()
        ..watchLatestBookingsStream = controller.stream;
      final bloc = PassengerBookingSummaryBloc(
        watchLatestPassengerBookingsUseCase:
            WatchLatestPassengerBookingsUseCase(repository: bookingRepository),
        cancelLatestPassengerBookingUseCase:
            CancelLatestPassengerBookingUseCase(
              bookingRepository: bookingRepository,
              walletRepository: FakePassengerWalletRepository(),
            ),
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const PassengerBookingSummaryState(
            status: PassengerBookingSummaryStatus.loading,
          ),
          const PassengerBookingSummaryState(
            status: PassengerBookingSummaryStatus.empty,
          ),
        ]),
      );

      bloc.add(const PassengerBookingSummarySubscriptionRequested());
      controller.add(const []);

      await expectation;
      await controller.close();
      await bloc.close();
    });

    test(
      'emits a cancelled booking snapshot after cancellation succeeds',
      () async {
        final controller = StreamController<List<PassengerBookingRecord>>();
        final bookingRepository = FakePassengerBookingRepository()
          ..watchLatestBookingsStream = controller.stream
          ..latestBookings = [_futureActiveBooking()];
        final bloc = PassengerBookingSummaryBloc(
          watchLatestPassengerBookingsUseCase:
              WatchLatestPassengerBookingsUseCase(
                repository: bookingRepository,
              ),
          cancelLatestPassengerBookingUseCase:
              CancelLatestPassengerBookingUseCase(
                bookingRepository: bookingRepository,
                walletRepository: FakePassengerWalletRepository(),
              ),
        );

        final expectation = expectLater(
          bloc.stream,
          emitsInOrder([
            const PassengerBookingSummaryState(
              status: PassengerBookingSummaryStatus.loading,
            ),
            PassengerBookingSummaryState(
              status: PassengerBookingSummaryStatus.loaded,
              booking: bookingRepository.latestBookings.first,
              bookingCardType: PassengerBookingCardType.active,
              isCancellationRestricted: false,
            ),
            PassengerBookingSummaryState(
              status: PassengerBookingSummaryStatus.loaded,
              actionStatus: PassengerBookingSummaryActionStatus.cancelling,
              booking: bookingRepository.latestBookings.first,
              bookingCardType: PassengerBookingCardType.active,
              isCancellationRestricted: false,
            ),
            PassengerBookingSummaryState(
              status: PassengerBookingSummaryStatus.loaded,
              actionStatus:
                  PassengerBookingSummaryActionStatus.cancellationSuccess,
              message: 'Reservation cancelled. Your refund has been applied.',
              booking: bookingRepository.cancelLatestBookingResult
                  .getOrElse(
                    () => throw StateError('Expected a cancelled booking.'),
                  )
                  .booking,
              bookingCardType: PassengerBookingCardType.cancelled,
              isCancellationRestricted: true,
            ),
          ]),
        );

        bloc.add(const PassengerBookingSummarySubscriptionRequested());
        controller.add(bookingRepository.latestBookings);
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const PassengerBookingSummaryCancellationRequested(
            currentPassword: 'secret',
          ),
        );

        await expectation;
        expect(bookingRepository.cancelLatestBookingCallCount, 1);
        expect(bookingRepository.lastCancellationPassword, 'secret');
        await controller.close();
        await bloc.close();
      },
    );

    test(
      'blocks cancellation on the travel day before reaching the use case',
      () async {
        final controller = StreamController<List<PassengerBookingRecord>>();
        final bookingRepository = FakePassengerBookingRepository()
          ..watchLatestBookingsStream = controller.stream
          ..latestBookings = [
            PassengerBookingRecord(
              receiptId: 'receipt-2',
              date: DateTime(2026, 3, 30, 8),
              fare: '75',
              origin: 'Terminal A',
              destination: 'Terminal B',
              seatNumbers: const ['2A'],
              travelDate: _todayTravelDateLabel(),
              terminal: 'Route 1',
              plateNumber: 'ABC123',
              busNumber: 'Bus-9',
            ),
          ]
          ..cancelLatestBookingResult = const Left(
            ServerFailure(message: 'Should not be called.'),
          );
        final bloc = PassengerBookingSummaryBloc(
          watchLatestPassengerBookingsUseCase:
              WatchLatestPassengerBookingsUseCase(
                repository: bookingRepository,
              ),
          cancelLatestPassengerBookingUseCase:
              CancelLatestPassengerBookingUseCase(
                bookingRepository: bookingRepository,
                walletRepository: FakePassengerWalletRepository(),
              ),
        );

        final expectation = expectLater(
          bloc.stream,
          emitsInOrder([
            const PassengerBookingSummaryState(
              status: PassengerBookingSummaryStatus.loading,
            ),
            PassengerBookingSummaryState(
              status: PassengerBookingSummaryStatus.loaded,
              booking: bookingRepository.latestBookings.first,
              bookingCardType: PassengerBookingCardType.active,
              isCancellationRestricted: true,
            ),
            PassengerBookingSummaryState(
              status: PassengerBookingSummaryStatus.loaded,
              actionStatus:
                  PassengerBookingSummaryActionStatus.cancellationFailure,
              message:
                  'Today is your travel day and cancellation is restricted.',
              booking: bookingRepository.latestBookings.first,
              bookingCardType: PassengerBookingCardType.active,
              isCancellationRestricted: true,
            ),
          ]),
        );

        bloc.add(const PassengerBookingSummarySubscriptionRequested());
        controller.add(bookingRepository.latestBookings);
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const PassengerBookingSummaryCancellationRequested(
            currentPassword: 'secret',
          ),
        );

        await expectation;
        expect(bookingRepository.cancelLatestBookingCallCount, 0);
        await controller.close();
        await bloc.close();
      },
    );
  });
}

String _todayTravelDateLabel() {
  final now = DateTime.now();
  final travelDate = DateTime(now.year, now.month, now.day, 8);
  return '${_month(travelDate.month)} ${travelDate.day}, ${travelDate.year} 8:00 AM';
}

PassengerBookingRecord _futureActiveBooking() {
  final now = DateTime.now();
  final travelDate = DateTime(now.year, now.month, now.day + 2, 8);
  return PassengerBookingRecord(
    receiptId: 'receipt-future',
    date: DateTime(now.year, now.month, now.day, 8),
    fare: '75',
    origin: 'Terminal A',
    destination: 'Terminal B',
    seatNumbers: const ['1A'],
    travelDate:
        '${_month(travelDate.month)} ${travelDate.day}, ${travelDate.year} 8:00 AM',
    terminal: 'Route 1',
    plateNumber: 'ABC123',
    busNumber: 'Bus-9',
  );
}

String _month(int month) {
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return months[month - 1];
}
