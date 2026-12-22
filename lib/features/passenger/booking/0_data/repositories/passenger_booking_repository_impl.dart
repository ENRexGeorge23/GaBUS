import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gabus_build/features/passenger/booking/0_data/data_sources/passenger_booking_remote_data_source.dart';
import 'package:gabus_build/features/passenger/booking/0_data/models/cancelled_passenger_booking_model.dart';
import 'package:gabus_build/features/passenger/booking/0_data/models/passenger_booking_record_model.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/cancelled_passenger_booking.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_confirmation_request.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/repositories/passenger_booking_repository.dart';
import 'package:gabus_build/core/error/failure.dart';

class PassengerBookingRepositoryImpl implements PassengerBookingRepository {
  const PassengerBookingRepositoryImpl({required this.remoteDataSource});

  final PassengerBookingRemoteDataSource remoteDataSource;

  @override
  Stream<List<PassengerBookingRecord>> watchLatestBookings({int limit = 1}) {
    return remoteDataSource.watchLatestBookings(limit: limit);
  }

  @override
  Future<Either<Failure, PassengerBookingRecord>> confirmBooking({
    required PassengerBookingConfirmationRequest request,
  }) async {
    if (request.currentPassword.trim().isEmpty) {
      return const Left(
        ValidationFailure(message: 'Current password is required.'),
      );
    }

    if (request.seatKeys.isEmpty || request.seatNumbers.isEmpty) {
      return const Left(
        ValidationFailure(message: 'Please select at least one seat.'),
      );
    }

    try {
      final booking = await remoteDataSource.confirmBooking(request: request);
      return Right(booking);
    } on FirebaseAuthException catch (error) {
      return Left(_mapAuthFailure(error));
    } on FirebaseException catch (error) {
      return Left(_mapFirebaseFailure(error));
    } on PassengerBookingRemoteDataSourceException catch (error) {
      return Left(_mapRemoteFailure(error));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to confirm the booking right now.'),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> rollbackConfirmedBooking({
    required PassengerBookingConfirmationRequest request,
  }) async {
    try {
      await remoteDataSource.rollbackConfirmedBooking(request: request);
      return const Right(unit);
    } on FirebaseAuthException catch (error) {
      return Left(_mapAuthFailure(error));
    } on FirebaseException catch (error) {
      return Left(_mapFirebaseFailure(error));
    } on PassengerBookingRemoteDataSourceException catch (error) {
      return Left(_mapRemoteFailure(error));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to roll back the booking right now.'),
      );
    }
  }

  @override
  Future<Either<Failure, CancelledPassengerBooking>> cancelLatestBooking({
    required String currentPassword,
  }) async {
    if (currentPassword.trim().isEmpty) {
      return const Left(
        ValidationFailure(message: 'Current password is required.'),
      );
    }

    try {
      final booking = await remoteDataSource.cancelLatestBooking(
        currentPassword: currentPassword,
      );
      return Right(booking);
    } on FirebaseAuthException catch (error) {
      return Left(_mapAuthFailure(error));
    } on FirebaseException catch (error) {
      return Left(_mapFirebaseFailure(error));
    } on PassengerBookingRemoteDataSourceException catch (error) {
      return Left(_mapRemoteFailure(error));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to cancel the booking right now.'),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> restoreCancelledBooking({
    required CancelledPassengerBooking cancellation,
  }) async {
    try {
      await remoteDataSource.restoreCancelledBooking(
        cancellation: _toCancelledBookingModel(cancellation),
      );
      return const Right(unit);
    } on FirebaseAuthException catch (error) {
      return Left(_mapAuthFailure(error));
    } on FirebaseException catch (error) {
      return Left(_mapFirebaseFailure(error));
    } on PassengerBookingRemoteDataSourceException catch (error) {
      return Left(_mapRemoteFailure(error));
    } catch (_) {
      return const Left(
        UnknownFailure(
          message: 'Unable to restore the cancelled booking right now.',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> releaseSeatSelection({
    required String busNumber,
    required DateTime travelDateTime,
    required List<String> seatKeys,
  }) async {
    if (busNumber.trim().isEmpty || seatKeys.isEmpty) {
      return const Right(unit);
    }

    try {
      await remoteDataSource.releaseSeatSelection(
        busNumber: busNumber,
        travelDateTime: travelDateTime,
        seatKeys: seatKeys,
      );
      return const Right(unit);
    } on FirebaseException catch (error) {
      return Left(_mapFirebaseFailure(error));
    } on PassengerBookingRemoteDataSourceException catch (error) {
      return Left(_mapRemoteFailure(error));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to release the selected seats.'),
      );
    }
  }

  Failure _mapAuthFailure(FirebaseAuthException error) {
    switch (error.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthFailure(message: 'Incorrect password.');
      case 'network-request-failed':
        return const NetworkFailure(
          message: 'Network error. Please check your connection.',
        );
      case 'too-many-requests':
        return const AuthFailure(
          message: 'Too many attempts. Please try again later.',
        );
      case 'user-not-found':
        return const AuthFailure(message: 'No authenticated user found.');
      default:
        return AuthFailure(
          message: error.message ?? 'Unable to verify your account.',
        );
    }
  }

  Failure _mapFirebaseFailure(FirebaseException error) {
    switch (error.code) {
      case 'network-request-failed':
      case 'unavailable':
        return const NetworkFailure(
          message: 'Network error. Please check your connection.',
        );
      default:
        return ServerFailure(
          message: error.message ?? 'Unable to update booking data right now.',
        );
    }
  }

  Failure _mapRemoteFailure(PassengerBookingRemoteDataSourceException error) {
    switch (error.code) {
      case 'seat-unavailable':
        return const ValidationFailure(
          message: 'One or more selected seats are no longer available.',
        );
      case 'booking-not-found':
        return const ValidationFailure(
          message: 'No active booking found to cancel.',
        );
      case 'invalid-travel-date':
        return const ServerFailure(
          message: 'The booking travel date could not be processed.',
        );
      default:
        return ServerFailure(message: error.message);
    }
  }

  CancelledPassengerBookingModel _toCancelledBookingModel(
    CancelledPassengerBooking cancellation,
  ) {
    if (cancellation is CancelledPassengerBookingModel) {
      return cancellation;
    }

    return CancelledPassengerBookingModel(
      booking: _toBookingModel(cancellation.booking),
      originalBooking: _toBookingModel(cancellation.originalBooking),
      refundAmount: cancellation.refundAmount,
    );
  }

  PassengerBookingRecordModel _toBookingModel(PassengerBookingRecord booking) {
    if (booking is PassengerBookingRecordModel) {
      return booking;
    }

    return PassengerBookingRecordModel(
      receiptId: booking.receiptId,
      date: booking.date,
      fare: booking.fare,
      origin: booking.origin,
      destination: booking.destination,
      seatNumbers: booking.seatNumbers,
      travelDate: booking.travelDate,
      terminal: booking.terminal,
      plateNumber: booking.plateNumber,
      busNumber: booking.busNumber,
      description: booking.description,
    );
  }
}
