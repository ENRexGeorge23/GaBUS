import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:gabus_build/features/passenger/booking/0_data/models/cancelled_passenger_booking_model.dart';
import 'package:gabus_build/features/passenger/booking/0_data/models/passenger_booking_record_model.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_confirmation_request.dart';
import 'package:intl/intl.dart';

abstract class PassengerBookingRemoteDataSource {
  Stream<List<PassengerBookingRecordModel>> watchLatestBookings({
    int limit = 1,
  });

  Future<PassengerBookingRecordModel> confirmBooking({
    required PassengerBookingConfirmationRequest request,
  });

  Future<void> rollbackConfirmedBooking({
    required PassengerBookingConfirmationRequest request,
  });

  Future<CancelledPassengerBookingModel> cancelLatestBooking({
    required String currentPassword,
  });

  Future<void> restoreCancelledBooking({
    required CancelledPassengerBookingModel cancellation,
  });

  Future<void> releaseSeatSelection({
    required String busNumber,
    required DateTime travelDateTime,
    required List<String> seatKeys,
  });
}

class FirebasePassengerBookingRemoteDataSource
    implements PassengerBookingRemoteDataSource {
  const FirebasePassengerBookingRemoteDataSource({
    required this.firebaseAuth,
    required this.firestore,
    required this.firebaseDatabase,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final FirebaseDatabase firebaseDatabase;

  @override
  Stream<List<PassengerBookingRecordModel>> watchLatestBookings({
    int limit = 1,
  }) {
    final userId = firebaseAuth.currentUser?.uid;
    if (userId == null) {
      return Stream.value(const []);
    }

    return firestore
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map(
                (doc) => PassengerBookingRecordModel.fromFirestore(doc.data()),
              )
              .toList();
        });
  }

  @override
  Future<PassengerBookingRecordModel> confirmBooking({
    required PassengerBookingConfirmationRequest request,
  }) async {
    final userId = _requireUserId();

    await _reauthenticateCurrentUser(currentPassword: request.currentPassword);
    await _ensureSeatsAreAvailable(
      busNumber: request.busNumber,
      travelDateTime: request.travelDateTime,
      seatKeys: request.seatKeys,
    );
    await _reserveSeats(
      busNumber: request.busNumber,
      travelDateTime: request.travelDateTime,
      seatKeys: request.seatKeys,
    );

    try {
      await _writeConfirmedBookingDocuments(userId: userId, request: request);
    } catch (_) {
      await _markSeatsAvailable(
        busNumber: request.busNumber,
        travelDateTime: request.travelDateTime,
        seatKeys: request.seatKeys,
      );
      rethrow;
    }

    return PassengerBookingRecordModel(
      receiptId: request.receiptId,
      date: request.bookingDate,
      fare: request.fareDisplay,
      origin: request.origin,
      destination: request.destination,
      seatNumbers: request.seatNumbers,
      travelDate: request.travelDateLabel,
      terminal: request.terminal,
      plateNumber: request.plateNumber,
      busNumber: request.busNumber,
    );
  }

  @override
  Future<void> rollbackConfirmedBooking({
    required PassengerBookingConfirmationRequest request,
  }) async {
    final userId = _requireUserId();
    final userTransactionsQuery = await _userTransactionsCollection(
      userId,
    ).where('receiptId', isEqualTo: request.receiptId).get();
    final allTransactionsQuery = await _allTransactionsCollection()
        .where('receiptId', isEqualTo: request.receiptId)
        .get();

    if (userTransactionsQuery.docs.isNotEmpty ||
        allTransactionsQuery.docs.isNotEmpty) {
      final batch = firestore.batch();

      for (final document in userTransactionsQuery.docs) {
        batch.delete(document.reference);
      }

      for (final document in allTransactionsQuery.docs) {
        batch.delete(document.reference);
      }

      await batch.commit();
    }

    await _markSeatsAvailable(
      busNumber: request.busNumber,
      travelDateTime: request.travelDateTime,
      seatKeys: request.seatKeys,
    );
  }

  @override
  Future<CancelledPassengerBookingModel> cancelLatestBooking({
    required String currentPassword,
  }) async {
    final userId = _requireUserId();
    await _reauthenticateCurrentUser(currentPassword: currentPassword);

    final transactionsCollection = firestore
        .collection('users')
        .doc(userId)
        .collection('transactions');
    final querySnapshot = await transactionsCollection
        .orderBy('date', descending: true)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      throw const PassengerBookingRemoteDataSourceException(
        code: 'booking-not-found',
        message: 'No active booking found to cancel.',
      );
    }

    final latestTransaction = querySnapshot.docs.first;
    final currentBooking = PassengerBookingRecordModel.fromFirestore(
      latestTransaction.data(),
    );
    final originalBooking = currentBooking;
    final refundAmount = _parseAmount(currentBooking.fare) / 2;
    final refundDisplay = refundAmount.toStringAsFixed(2);
    final cancelledAt = DateTime.now();
    final cancelledAtLabel = DateFormat(
      'MMM d, yyyy h:mm a',
    ).format(cancelledAt);

    await latestTransaction.reference.update({
      'fare': refundDisplay,
      'travelDate': cancelledAtLabel,
      'description': 'Cancelled - 50% refund issued',
    });

    final allTransactionsQuery = await firestore
        .collection('allTransactions')
        .where('receiptId', isEqualTo: currentBooking.receiptId)
        .get();

    if (allTransactionsQuery.docs.isNotEmpty) {
      // Preserve the current earnings behavior until admin earnings migrate:
      // cancelled passenger bookings are pushed out of the date-range queries
      // by writing a formatted string instead of a timestamp.
      await allTransactionsQuery.docs.first.reference.update({
        'transactionDate': cancelledAtLabel,
        'fare': refundDisplay,
        'description': '50% of cancellation',
      });
    }

    await _markSeatsAvailable(
      busNumber: currentBooking.busNumber,
      travelDateTime: _parseTravelDate(currentBooking.travelDate),
      seatKeys: currentBooking.seatNumbers,
    );

    return CancelledPassengerBookingModel(
      booking: PassengerBookingRecordModel(
        receiptId: currentBooking.receiptId,
        date: currentBooking.date,
        fare: refundDisplay,
        origin: currentBooking.origin,
        destination: currentBooking.destination,
        seatNumbers: currentBooking.seatNumbers,
        travelDate: cancelledAtLabel,
        terminal: currentBooking.terminal,
        plateNumber: currentBooking.plateNumber,
        busNumber: currentBooking.busNumber,
        description: 'Cancelled - 50% refund issued',
      ),
      originalBooking: originalBooking,
      refundAmount: refundAmount,
    );
  }

  @override
  Future<void> restoreCancelledBooking({
    required CancelledPassengerBookingModel cancellation,
  }) async {
    final userId = _requireUserId();
    final originalBooking = cancellation.originalBooking;
    final originalTravelDateTime = _parseTravelDate(originalBooking.travelDate);

    await _ensureSeatsAreAvailable(
      busNumber: originalBooking.busNumber,
      travelDateTime: originalTravelDateTime,
      seatKeys: originalBooking.seatNumbers,
    );
    await _reserveSeats(
      busNumber: originalBooking.busNumber,
      travelDateTime: originalTravelDateTime,
      seatKeys: originalBooking.seatNumbers,
    );

    try {
      await _restoreConfirmedBookingDocuments(
        userId: userId,
        booking: originalBooking,
        travelDateTime: originalTravelDateTime,
      );
    } catch (_) {
      await _markSeatsAvailable(
        busNumber: originalBooking.busNumber,
        travelDateTime: originalTravelDateTime,
        seatKeys: originalBooking.seatNumbers,
      );
      rethrow;
    }
  }

  @override
  Future<void> releaseSeatSelection({
    required String busNumber,
    required DateTime travelDateTime,
    required List<String> seatKeys,
  }) async {
    for (final seatKey in seatKeys) {
      await _seatReference(
        busNumber: busNumber,
        travelDateTime: travelDateTime,
        seatKey: seatKey,
      ).update({'selectedBy': '', 'selectedSeat': false});
    }
  }

  Future<void> _writeConfirmedBookingDocuments({
    required String userId,
    required PassengerBookingConfirmationRequest request,
  }) async {
    final userTransactionRef = _userTransactionsCollection(userId).doc();
    final allTransactionsRef = _allTransactionsCollection().doc();
    final batch = firestore.batch();

    batch.set(
      userTransactionRef,
      _buildUserTransactionData(
        booking: PassengerBookingRecordModel(
          receiptId: request.receiptId,
          date: request.bookingDate,
          fare: request.fareDisplay,
          origin: request.origin,
          destination: request.destination,
          seatNumbers: request.seatNumbers,
          travelDate: request.travelDateLabel,
          terminal: request.terminal,
          plateNumber: request.plateNumber,
          busNumber: request.busNumber,
        ),
      ),
    );
    batch.set(
      allTransactionsRef,
      _buildAllTransactionsData(
        busNumber: request.busNumber,
        receiptId: request.receiptId,
        fare: request.fareDisplay,
        route: request.terminal,
        transactionDate: request.travelDateTime,
      ),
    );

    await batch.commit();
  }

  Future<void> _restoreConfirmedBookingDocuments({
    required String userId,
    required PassengerBookingRecordModel booking,
    required DateTime travelDateTime,
  }) async {
    final userTransactionsQuery = await _userTransactionsCollection(
      userId,
    ).where('receiptId', isEqualTo: booking.receiptId).limit(1).get();
    final allTransactionsQuery = await _allTransactionsCollection()
        .where('receiptId', isEqualTo: booking.receiptId)
        .get();
    final batch = firestore.batch();

    if (userTransactionsQuery.docs.isNotEmpty) {
      batch.set(
        userTransactionsQuery.docs.first.reference,
        _buildUserTransactionData(booking: booking),
      );
    } else {
      batch.set(
        _userTransactionsCollection(userId).doc(),
        _buildUserTransactionData(booking: booking),
      );
    }

    if (allTransactionsQuery.docs.isEmpty) {
      batch.set(
        _allTransactionsCollection().doc(),
        _buildAllTransactionsData(
          busNumber: booking.busNumber,
          receiptId: booking.receiptId,
          fare: booking.fare,
          route: booking.terminal,
          transactionDate: travelDateTime,
          description: booking.description,
        ),
      );
    } else {
      for (final document in allTransactionsQuery.docs) {
        batch.set(
          document.reference,
          _buildAllTransactionsData(
            busNumber: booking.busNumber,
            receiptId: booking.receiptId,
            fare: booking.fare,
            route: booking.terminal,
            transactionDate: travelDateTime,
            description: booking.description,
          ),
        );
      }
    }

    await batch.commit();
  }

  Future<void> _ensureSeatsAreAvailable({
    required String busNumber,
    required DateTime travelDateTime,
    required List<String> seatKeys,
  }) async {
    for (final seatKey in seatKeys) {
      final snapshot = await _seatReference(
        busNumber: busNumber,
        travelDateTime: travelDateTime,
        seatKey: seatKey,
      ).get();

      if (!snapshot.exists || snapshot.value is! Map) {
        throw PassengerBookingRemoteDataSourceException(
          code: 'seat-not-found',
          message: 'Seat $seatKey could not be found.',
        );
      }

      final seatState = Map<String, dynamic>.from(snapshot.value! as Map);
      final isBooked = seatState['isBooked'] == true;
      final status = (seatState['status'] ?? 'available').toString();
      if (isBooked || status != 'available') {
        throw PassengerBookingRemoteDataSourceException(
          code: 'seat-unavailable',
          message: 'Seat $seatKey is no longer available.',
        );
      }
    }
  }

  Future<void> _reserveSeats({
    required String busNumber,
    required DateTime travelDateTime,
    required List<String> seatKeys,
  }) async {
    for (final seatKey in seatKeys) {
      await _seatReference(
        busNumber: busNumber,
        travelDateTime: travelDateTime,
        seatKey: seatKey,
      ).update({
        'isBooked': true,
        'status': 'reserved',
        'selectedBy': '',
        'selectedSeat': false,
      });
    }
  }

  Future<void> _markSeatsAvailable({
    required String busNumber,
    required DateTime travelDateTime,
    required List<String> seatKeys,
  }) async {
    for (final seatKey in seatKeys) {
      await _seatReference(
        busNumber: busNumber,
        travelDateTime: travelDateTime,
        seatKey: seatKey,
      ).update({'isBooked': false, 'status': 'available'});
    }
  }

  CollectionReference<Map<String, dynamic>> _userTransactionsCollection(
    String userId,
  ) {
    return firestore.collection('users').doc(userId).collection('transactions');
  }

  CollectionReference<Map<String, dynamic>> _allTransactionsCollection() {
    return firestore.collection('allTransactions');
  }

  Map<String, dynamic> _buildUserTransactionData({
    required PassengerBookingRecordModel booking,
  }) {
    return {
      'receiptId': booking.receiptId,
      'date': booking.date,
      'origin': booking.origin,
      'destination': booking.destination,
      'fare': booking.fare,
      'busNum': booking.busNumber,
      'plateNum': booking.plateNumber,
      'seatNum': booking.seatNumbers,
      'travelDate': booking.travelDate,
      'terminal': booking.terminal,
      if (booking.description != null) 'description': booking.description,
    };
  }

  Map<String, dynamic> _buildAllTransactionsData({
    required String busNumber,
    required String receiptId,
    required String fare,
    required String route,
    required dynamic transactionDate,
    String? description,
  }) {
    return {
      'busNumber': busNumber,
      'transactionDate': transactionDate,
      'receiptId': receiptId,
      'fare': fare,
      'route': route,
      'isOnline': true,
      if (description != null) 'description': description,
    };
  }

  DatabaseReference _seatReference({
    required String busNumber,
    required DateTime travelDateTime,
    required String seatKey,
  }) {
    final formattedDate = DateFormat('yyyy-MM-dd').format(travelDateTime);
    final formattedTime = DateFormat('HH:mm').format(travelDateTime);

    return firebaseDatabase.ref().child(
      'buses/$busNumber/$formattedDate/$formattedTime/seats/$seatKey',
    );
  }

  Future<void> _reauthenticateCurrentUser({
    required String currentPassword,
  }) async {
    final currentUser = firebaseAuth.currentUser;
    if (currentUser == null || currentUser.email == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No authenticated user found.',
      );
    }

    final credential = EmailAuthProvider.credential(
      email: currentUser.email!,
      password: currentPassword,
    );

    await currentUser.reauthenticateWithCredential(credential);
  }

  String _requireUserId() {
    final userId = firebaseAuth.currentUser?.uid;
    if (userId == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No authenticated user found.',
      );
    }

    return userId;
  }

  DateTime _parseTravelDate(String rawValue) {
    final formats = [
      DateFormat('MMM d, yyyy h:mm a'),
      DateFormat('MMM dd, yyyy h:mm a'),
    ];

    for (final format in formats) {
      try {
        return format.parse(rawValue);
      } catch (_) {
        continue;
      }
    }

    throw PassengerBookingRemoteDataSourceException(
      code: 'invalid-travel-date',
      message: 'Unsupported travel date value: $rawValue',
    );
  }

  double _parseAmount(String value) {
    return double.tryParse(value) ?? 0;
  }
}

class PassengerBookingRemoteDataSourceException implements Exception {
  const PassengerBookingRemoteDataSourceException({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;

  @override
  String toString() => 'PassengerBookingRemoteDataSourceException($code)';
}
