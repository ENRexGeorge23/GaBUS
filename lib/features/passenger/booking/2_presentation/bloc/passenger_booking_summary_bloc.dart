import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/cancel_latest_passenger_booking_use_case.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/watch_latest_passenger_bookings_use_case.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_event.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_state.dart';
import 'package:intl/intl.dart';

/// Drives the latest-booking card on the passenger home screen while the
/// legacy home page is still being migrated into feature-owned presentation.
class PassengerBookingSummaryBloc
    extends Bloc<PassengerBookingSummaryEvent, PassengerBookingSummaryState> {
  PassengerBookingSummaryBloc({
    required this.watchLatestPassengerBookingsUseCase,
    required this.cancelLatestPassengerBookingUseCase,
  }) : super(const PassengerBookingSummaryState()) {
    on<PassengerBookingSummarySubscriptionRequested>(_onSubscriptionRequested);
    on<PassengerBookingSummaryStreamUpdated>(_onStreamUpdated);
    on<PassengerBookingSummaryStreamFailed>(_onStreamFailed);
    on<PassengerBookingSummaryCancellationRequested>(_onCancellationRequested);
    on<PassengerBookingSummaryFeedbackCleared>(_onFeedbackCleared);
  }

  final WatchLatestPassengerBookingsUseCase watchLatestPassengerBookingsUseCase;
  final CancelLatestPassengerBookingUseCase cancelLatestPassengerBookingUseCase;

  StreamSubscription<List<PassengerBookingRecord>>? _latestBookingsSubscription;

  Future<void> _onSubscriptionRequested(
    PassengerBookingSummarySubscriptionRequested event,
    Emitter<PassengerBookingSummaryState> emit,
  ) async {
    await _latestBookingsSubscription?.cancel();
    emit(
      state.copyWith(
        status: PassengerBookingSummaryStatus.loading,
        actionStatus: PassengerBookingSummaryActionStatus.idle,
        clearMessage: true,
        clearBooking: true,
        clearBookingCardType: true,
        isCancellationRestricted: false,
      ),
    );

    _latestBookingsSubscription =
        watchLatestPassengerBookingsUseCase(limit: event.limit).listen(
          (bookings) {
            add(PassengerBookingSummaryStreamUpdated(bookings: bookings));
          },
          onError: (Object error, StackTrace stackTrace) {
            add(
              const PassengerBookingSummaryStreamFailed(
                message: 'Could not load your latest reservation.',
              ),
            );
          },
        );
  }

  void _onStreamUpdated(
    PassengerBookingSummaryStreamUpdated event,
    Emitter<PassengerBookingSummaryState> emit,
  ) {
    if (event.bookings.isEmpty) {
      emit(
        state.copyWith(
          status: PassengerBookingSummaryStatus.empty,
          clearBooking: true,
          clearBookingCardType: true,
          isCancellationRestricted: false,
          message:
              state.actionStatus == PassengerBookingSummaryActionStatus.idle
              ? ''
              : state.message,
        ),
      );
      return;
    }

    final booking = event.bookings.first;
    final bookingCardType = _resolveBookingCardType(booking);
    emit(
      state.copyWith(
        status: PassengerBookingSummaryStatus.loaded,
        booking: booking,
        bookingCardType: bookingCardType,
        isCancellationRestricted:
            bookingCardType != PassengerBookingCardType.active ||
            _isTravelDay(booking),
        message: state.actionStatus == PassengerBookingSummaryActionStatus.idle
            ? ''
            : state.message,
      ),
    );
  }

  void _onStreamFailed(
    PassengerBookingSummaryStreamFailed event,
    Emitter<PassengerBookingSummaryState> emit,
  ) {
    emit(
      state.copyWith(
        status: PassengerBookingSummaryStatus.failure,
        actionStatus: PassengerBookingSummaryActionStatus.idle,
        message: event.message,
        clearBooking: true,
        clearBookingCardType: true,
        isCancellationRestricted: false,
      ),
    );
  }

  Future<void> _onCancellationRequested(
    PassengerBookingSummaryCancellationRequested event,
    Emitter<PassengerBookingSummaryState> emit,
  ) async {
    final booking = state.booking;
    final bookingCardType = state.bookingCardType;

    if (booking == null || state.isCancelling) {
      return;
    }

    if (bookingCardType != PassengerBookingCardType.active) {
      emit(
        state.copyWith(
          actionStatus: PassengerBookingSummaryActionStatus.cancellationFailure,
          message: 'This reservation can no longer be cancelled.',
        ),
      );
      return;
    }

    if (_isTravelDay(booking)) {
      emit(
        state.copyWith(
          actionStatus: PassengerBookingSummaryActionStatus.cancellationFailure,
          message: 'Today is your travel day and cancellation is restricted.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        actionStatus: PassengerBookingSummaryActionStatus.cancelling,
        clearMessage: true,
      ),
    );

    final result = await cancelLatestPassengerBookingUseCase(
      currentPassword: event.currentPassword,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          actionStatus: PassengerBookingSummaryActionStatus.cancellationFailure,
          message: failure.message,
        ),
      ),
      (cancellation) => emit(
        state.copyWith(
          status: PassengerBookingSummaryStatus.loaded,
          actionStatus: PassengerBookingSummaryActionStatus.cancellationSuccess,
          message: 'Reservation cancelled. Your refund has been applied.',
          booking: cancellation.booking,
          bookingCardType: PassengerBookingCardType.cancelled,
          isCancellationRestricted: true,
        ),
      ),
    );
  }

  void _onFeedbackCleared(
    PassengerBookingSummaryFeedbackCleared event,
    Emitter<PassengerBookingSummaryState> emit,
  ) {
    emit(
      state.copyWith(
        actionStatus: PassengerBookingSummaryActionStatus.idle,
        clearMessage: true,
      ),
    );
  }

  PassengerBookingCardType _resolveBookingCardType(
    PassengerBookingRecord booking,
  ) {
    final description = booking.description?.toLowerCase() ?? '';
    if (description.contains('cancelled')) {
      return PassengerBookingCardType.cancelled;
    }

    final travelDate = _parseTravelDate(booking.travelDate);
    if (travelDate == null) {
      return PassengerBookingCardType.active;
    }

    final travelDay = DateTime(
      travelDate.year,
      travelDate.month,
      travelDate.day,
    );
    final today = DateTime.now();
    final todayDateOnly = DateTime(today.year, today.month, today.day);

    if (travelDay.isBefore(todayDateOnly)) {
      return PassengerBookingCardType.past;
    }

    return PassengerBookingCardType.active;
  }

  bool _isTravelDay(PassengerBookingRecord booking) {
    final travelDate = _parseTravelDate(booking.travelDate);
    if (travelDate == null) {
      return false;
    }

    final today = DateTime.now();
    return travelDate.year == today.year &&
        travelDate.month == today.month &&
        travelDate.day == today.day;
  }

  DateTime? _parseTravelDate(String rawValue) {
    const patterns = <String>[
      'MMM d, yyyy h:mm a',
      'MMM d, yyyy hh:mm a',
      'MMM d, yyyy',
    ];

    for (final pattern in patterns) {
      try {
        return DateFormat(pattern).parseLoose(rawValue);
      } catch (_) {
        continue;
      }
    }

    return null;
  }

  @override
  Future<void> close() async {
    await _latestBookingsSubscription?.cancel();
    return super.close();
  }
}
