import 'package:equatable/equatable.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';

enum PassengerSignInStatus {
  initial,
  submitting,
  success,
  failure,
}

class PassengerSignInState extends Equatable {
  const PassengerSignInState({
    this.status = PassengerSignInStatus.initial,
    this.message = '',
    this.session,
  });

  final PassengerSignInStatus status;
  final String message;
  final AuthSession? session;

  bool get isSubmitting => status == PassengerSignInStatus.submitting;

  PassengerSignInState copyWith({
    PassengerSignInStatus? status,
    String? message,
    AuthSession? session,
    bool resetSession = false,
  }) {
    return PassengerSignInState(
      status: status ?? this.status,
      message: message ?? this.message,
      session: resetSession ? null : session ?? this.session,
    );
  }

  @override
  List<Object?> get props => [
        status,
        message,
        session,
      ];
}
