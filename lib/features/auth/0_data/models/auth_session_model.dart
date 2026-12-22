import 'package:firebase_auth/firebase_auth.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.userId,
    required super.email,
    required super.isEmailVerified,
    super.displayName,
    super.role,
  });

  factory AuthSessionModel.fromFirebaseUser(
    User user, {
    required AuthRole role,
  }) {
    return AuthSessionModel(
      userId: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      isEmailVerified: user.emailVerified,
      role: role,
    );
  }

  static AuthSessionModel? fromNullableFirebaseUser(
    User? user, {
    AuthRole role = AuthRole.unknown,
  }) {
    if (user == null) {
      return null;
    }

    return AuthSessionModel.fromFirebaseUser(user, role: role);
  }
}
