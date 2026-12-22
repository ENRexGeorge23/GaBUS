import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/entities/passenger_booking_record.dart';

class PassengerBookingRecordModel extends PassengerBookingRecord {
  const PassengerBookingRecordModel({
    required super.receiptId,
    required super.date,
    required super.fare,
    required super.origin,
    required super.destination,
    required super.seatNumbers,
    required super.travelDate,
    required super.terminal,
    required super.plateNumber,
    required super.busNumber,
    super.description,
  });

  factory PassengerBookingRecordModel.fromFirestore(Map<String, dynamic> data) {
    return PassengerBookingRecordModel(
      receiptId: (data['receiptId'] ?? '').toString(),
      date: _parseDateTime(data['date']),
      fare: (data['fare'] ?? '').toString(),
      origin: (data['origin'] ?? '').toString(),
      destination: (data['destination'] ?? '').toString(),
      seatNumbers: List<String>.from(data['seatNum'] ?? const []),
      travelDate: (data['travelDate'] ?? '').toString(),
      terminal: (data['terminal'] ?? '').toString(),
      plateNumber: (data['plateNum'] ?? '').toString(),
      busNumber: (data['busNum'] ?? '').toString(),
      description: data['description']?.toString(),
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    throw const FormatException('Unsupported booking date value');
  }
}
