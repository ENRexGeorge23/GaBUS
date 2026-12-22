import 'package:equatable/equatable.dart';

enum AuthRole {
  passenger,
  driver,
  admin,
  unknown,
}

class AuthSession extends Equatable {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.isEmailVerified,
    this.displayName,
    this.role = AuthRole.unknown,
  });

  final String userId;
  final String email;
  final String? displayName;
  final bool isEmailVerified;
  final AuthRole role;

  @override
  List<Object?> get props => [
        userId,
        email,
        displayName,
        isEmailVerified,
        role,
      ];
}
