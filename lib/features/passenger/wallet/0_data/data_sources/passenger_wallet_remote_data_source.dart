import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gabus_build/features/passenger/wallet/0_data/models/booking_charge_transaction_model.dart';
import 'package:gabus_build/features/passenger/wallet/0_data/models/wallet_credit_transaction_model.dart';

abstract class PassengerWalletRemoteDataSource {
  Future<double> getWalletBalance();

  Future<WalletCreditTransactionModel> topUpWallet({
    required double amount,
    required String currentPassword,
  });

  Future<void> deductWalletBalance({required double amount});

  Future<WalletCreditTransactionModel> applyRefundCredit({
    required double amount,
  });

  Stream<List<WalletCreditTransactionModel>> watchWalletCreditTransactions();

  Stream<List<BookingChargeTransactionModel>> watchBookingChargeTransactions();
}

class FirebasePassengerWalletRemoteDataSource
    implements PassengerWalletRemoteDataSource {
  const FirebasePassengerWalletRemoteDataSource({
    required this.firebaseAuth,
    required this.firestore,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  @override
  Future<double> getWalletBalance() async {
    final userId = _requireUserId();
    final snapshot = await firestore
        .collection('users')
        .doc(userId)
        .collection('wallet')
        .doc('wallet')
        .get();

    if (!snapshot.exists) {
      return 0;
    }

    final data = snapshot.data();
    final balance = data?['balance'];
    if (balance is num) {
      return balance.toDouble();
    }

    return 0;
  }

  @override
  Future<WalletCreditTransactionModel> topUpWallet({
    required double amount,
    required String currentPassword,
  }) async {
    await _reauthenticateCurrentUser(currentPassword: currentPassword);
    return _writeWalletCredit(amount: amount);
  }

  @override
  Future<void> deductWalletBalance({required double amount}) async {
    final userId = _requireUserId();

    await firestore
        .collection('users')
        .doc(userId)
        .collection('wallet')
        .doc('wallet')
        .set({
          'balance': FieldValue.increment(-amount),
        }, SetOptions(merge: true));
  }

  @override
  Future<WalletCreditTransactionModel> applyRefundCredit({
    required double amount,
  }) {
    return _writeWalletCredit(amount: amount);
  }

  @override
  Stream<List<WalletCreditTransactionModel>> watchWalletCreditTransactions() {
    final userId = firebaseAuth.currentUser?.uid;
    if (userId == null) {
      return Stream.value(const []);
    }

    return firestore
        .collection('users')
        .doc(userId)
        .collection('wallet')
        .doc('wallet')
        .snapshots()
        .map((snapshot) {
          final transactions = snapshot.data()?['transactions'];
          if (transactions is! List) {
            return const <WalletCreditTransactionModel>[];
          }

          return transactions
              .map(
                (transaction) => WalletCreditTransactionModel(
                  amount: _parseAmount(
                    (transaction as Map<String, dynamic>)['amount'],
                  ),
                  timestamp: _parseDateTime(transaction['timestamp']),
                ),
              )
              .toList();
        });
  }

  @override
  Stream<List<BookingChargeTransactionModel>> watchBookingChargeTransactions() {
    final userId = firebaseAuth.currentUser?.uid;
    if (userId == null) {
      return Stream.value(const []);
    }

    return firestore
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return BookingChargeTransactionModel(
              date: _parseDateTime(data['date']),
              fare: (data['fare'] ?? '').toString(),
            );
          }).toList();
        });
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

  Future<WalletCreditTransactionModel> _writeWalletCredit({
    required double amount,
  }) async {
    final userId = _requireUserId();
    final now = DateTime.now();

    await firestore
        .collection('users')
        .doc(userId)
        .collection('wallet')
        .doc('wallet')
        .set({
          'balance': FieldValue.increment(amount),
          'transactions': FieldValue.arrayUnion([
            {
              'amount': amount,
              'timestamp': now,
            },
          ]),
        }, SetOptions(merge: true));

    return WalletCreditTransactionModel(
      amount: amount,
      timestamp: now,
    );
  }

  double _parseAmount(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    throw const FormatException('Unsupported date value');
  }
}
