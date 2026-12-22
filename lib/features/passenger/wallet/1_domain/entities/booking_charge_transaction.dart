import 'package:equatable/equatable.dart';

class BookingChargeTransaction extends Equatable {
  const BookingChargeTransaction({required this.date, required this.fare});

  final DateTime date;
  final String fare;

  @override
  List<Object> get props => [date, fare];
}
