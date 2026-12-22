import 'package:equatable/equatable.dart';

class PassengerBookingRecord extends Equatable {
  const PassengerBookingRecord({
    required this.receiptId,
    required this.date,
    required this.fare,
    required this.origin,
    required this.destination,
    required this.seatNumbers,
    required this.travelDate,
    required this.terminal,
    required this.plateNumber,
    required this.busNumber,
    this.description,
  });

  final String receiptId;
  final DateTime date;
  final String fare;
  final String origin;
  final String destination;
  final List<String> seatNumbers;
  final String travelDate;
  final String terminal;
  final String plateNumber;
  final String busNumber;
  final String? description;

  @override
  List<Object?> get props => [
    receiptId,
    date,
    fare,
    origin,
    destination,
    seatNumbers,
    travelDate,
    terminal,
    plateNumber,
    busNumber,
    description,
  ];
}
