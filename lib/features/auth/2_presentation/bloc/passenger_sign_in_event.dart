import 'package:equatable/equatable.dart';

abstract class PassengerSignInEvent extends Equatable {
  const PassengerSignInEvent();

  @override
  List<Object?> get props => const [];
}

class PassengerSignInSubmitted extends PassengerSignInEvent {
  const PassengerSignInSubmitted({
    required this.emailOrUsername,
    required this.password,
  });

  final String emailOrUsername;
  final String password;

  @override
  List<Object?> get props => [emailOrUsername, password];
}

class PassengerSignInStatusReset extends PassengerSignInEvent {
  const PassengerSignInStatusReset();
}
