import 'package:equatable/equatable.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';

enum PassengerRegisterStatus {
  initial,
  submitting,
  success,
  failure,
}

class PassengerRegisterState extends Equatable {
  const PassengerRegisterState({
    this.status = PassengerRegisterStatus.initial,
    this.message = '',
    this.selectedGender,
    this.session,
  });

  final PassengerRegisterStatus status;
  final String message;
  final String? selectedGender;
  final AuthSession? session;

  bool get isSubmitting => status == PassengerRegisterStatus.submitting;

  PassengerRegisterState copyWith({
    PassengerRegisterStatus? status,
    String? message,
    String? selectedGender,
    AuthSession? session,
    bool resetSession = false,
  }) {
    return PassengerRegisterState(
      status: status ?? this.status,
      message: message ?? this.message,
      selectedGender: selectedGender ?? this.selectedGender,
      session: resetSession ? null : session ?? this.session,
    );
  }

  @override
  List<Object?> get props => [
        status,
        message,
        selectedGender,
        session,
      ];
}
