import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gabus_build/features/auth/0_data/models/auth_session_model.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';
import 'package:gabus_build/features/auth/1_domain/entities/passenger_registration_request.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSessionModel> signInPassenger({
    required String emailOrUsername,
    required String password,
  });

  Future<bool> checkUsernameAvailability({
    required String username,
  });

  Future<AuthSessionModel> registerPassenger({
    required PassengerRegistrationRequest request,
  });

  Future<void> sendPasswordResetEmail({
    required String email,
  });

  AuthSessionModel? getCurrentAuthSession();

  Future<bool> refreshCurrentUserVerification();

  Future<void> signOutCurrentUser();
}

class FirebaseAuthRemoteDataSource implements AuthRemoteDataSource {
  FirebaseAuthRemoteDataSource({
    required this.firebaseAuth,
    required this.firestore,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  static final RegExp _emailPattern = RegExp(
    r'^\w+([\.-]?\w+)*@\w+([\.-]?\w+)*(\.\w{2,})+$',
  );

  @override
  Future<AuthSessionModel> signInPassenger({
    required String emailOrUsername,
    required String password,
  }) async {
    final resolvedEmail = await _resolvePassengerEmail(
      emailOrUsername.trim(),
    );

    final credential = await firebaseAuth.signInWithEmailAndPassword(
      email: resolvedEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw const AuthRemoteDataSourceException(
        code: 'missing-user',
        message: 'No authenticated user was returned by Firebase.',
      );
    }

    return AuthSessionModel.fromFirebaseUser(
      user,
      role: AuthRole.passenger,
    );
  }

  @override
  Future<bool> checkUsernameAvailability({
    required String username,
  }) async {
    final normalizedUsername = username.trim();
    final snapshot = await firestore
        .collection('users')
        .where('username', isEqualTo: normalizedUsername)
        .limit(1)
        .get();

    return snapshot.docs.isEmpty;
  }

  @override
  Future<AuthSessionModel> registerPassenger({
    required PassengerRegistrationRequest request,
  }) async {
    final isUsernameAvailable = await checkUsernameAvailability(
      username: request.username,
    );

    if (!isUsernameAvailable) {
      throw const AuthRemoteDataSourceException(
        code: 'username-already-in-use',
        message: 'The username is already in use',
      );
    }

    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: request.email.trim(),
      password: request.password,
    );

    final user = credential.user;
    if (user == null) {
      throw const AuthRemoteDataSourceException(
        code: 'missing-user',
        message: 'No authenticated user was returned by Firebase.',
      );
    }

    await user.sendEmailVerification();
    await user.updateDisplayName(request.displayName);

    await firestore.collection('users').doc(user.uid).set({
      'email': request.email.trim(),
      'username': request.username.trim(),
      'displayName': request.displayName.trim(),
      'phoneNumber': request.phoneNumber.trim(),
      'birthdate': request.birthdate.trim(),
      'sex': request.sex.trim(),
      'address': request.address.trim(),
    });

    return AuthSessionModel.fromFirebaseUser(
      user,
      role: AuthRole.passenger,
    );
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
  }) {
    return firebaseAuth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  AuthSessionModel? getCurrentAuthSession() {
    return AuthSessionModel.fromNullableFirebaseUser(
      firebaseAuth.currentUser,
    );
  }

  @override
  Future<bool> refreshCurrentUserVerification() async {
    final currentUser = firebaseAuth.currentUser;
    if (currentUser == null) {
      return false;
    }

    await currentUser.reload();
    return firebaseAuth.currentUser?.emailVerified ?? false;
  }

  @override
  Future<void> signOutCurrentUser() {
    return firebaseAuth.signOut();
  }

  Future<String> _resolvePassengerEmail(String emailOrUsername) async {
    if (_emailPattern.hasMatch(emailOrUsername)) {
      return emailOrUsername;
    }

    final snapshot = await firestore
        .collection('users')
        .where('username', isEqualTo: emailOrUsername)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      throw const AuthRemoteDataSourceException(
        code: 'username-not-found',
        message: 'No passenger account matches that username.',
      );
    }

    final data = snapshot.docs.first.data();
    final email = data['email'];

    if (email is! String || email.isEmpty) {
      throw const AuthRemoteDataSourceException(
        code: 'invalid-account-email',
        message: 'The passenger account does not have a valid email.',
      );
    }

    return email;
  }
}

class AuthRemoteDataSourceException implements Exception {
  const AuthRemoteDataSourceException({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;

  @override
  String toString() => message;
}
