import 'package:equatable/equatable.dart';

class WalletCreditTransaction extends Equatable {
  const WalletCreditTransaction({
    required this.amount,
    required this.timestamp,
  });

  final double amount;
  final DateTime timestamp;

  @override
  List<Object> get props => [amount, timestamp];
}
