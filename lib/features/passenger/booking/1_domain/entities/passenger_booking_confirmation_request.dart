import 'package:equatable/equatable.dart';

/// Captures the full booking payload that the legacy payment flow currently
/// assembles across several providers.
class PassengerBookingConfirmationRequest extends Equatable {
  const PassengerBookingConfirmationRequest({
    required this.receiptId,
    required this.bookingDate,
    required this.origin,
    required this.destination,
    required this.fareAmount,
    required this.busNumber,
    required this.plateNumber,
    required this.seatNumbers,
    required this.seatKeys,
    required this.travelDateTime,
    required this.travelDateLabel,
    required this.terminal,
    required this.currentPassword,
  });

  final String receiptId;
  final DateTime bookingDate;
  final String origin;
  final String destination;
  final double fareAmount;
  final String busNumber;
  final String plateNumber;
  final List<String> seatNumbers;
  final List<String> seatKeys;
  final DateTime travelDateTime;
  final String travelDateLabel;
  final String terminal;
  final String currentPassword;

  String get fareDisplay => fareAmount.toStringAsFixed(2);

  @override
  List<Object?> get props => [
    receiptId,
    bookingDate,
    origin,
    destination,
    fareAmount,
    busNumber,
    plateNumber,
    seatNumbers,
    seatKeys,
    travelDateTime,
    travelDateLabel,
    terminal,
    currentPassword,
  ];
}
