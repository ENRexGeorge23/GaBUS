import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class UserProvider with ChangeNotifier {
  Map<String, dynamic>? userData;
  StreamSubscription<DocumentSnapshot>? _subscription;
  String? _activeUserId;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void fetchUserDataRealTime(String userId) {
    if (_activeUserId == userId) {
      return;
    }

    _activeUserId = userId;
    _subscription?.cancel();
    _subscription = _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .listen((doc) {
          if (doc.exists) {
            userData = doc.data();
            notifyListeners();
          }
        });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
