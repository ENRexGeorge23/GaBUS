import 'package:equatable/equatable.dart';

abstract class PassengerRegisterEvent extends Equatable {
  const PassengerRegisterEvent();

  @override
  List<Object?> get props => const [];
}

class PassengerRegisterSelectedGenderChanged extends PassengerRegisterEvent {
  const PassengerRegisterSelectedGenderChanged(this.gender);

  final String? gender;

  @override
  List<Object?> get props => [gender];
}

class PassengerRegisterSubmitted extends PassengerRegisterEvent {
  const PassengerRegisterSubmitted({
    required this.email,
    required this.password,
    required this.username,
    required this.displayName,
    required this.phoneNumber,
    required this.birthdate,
    required this.address,
  });

  final String email;
  final String password;
  final String username;
  final String displayName;
  final String phoneNumber;
  final String birthdate;
  final String address;

  @override
  List<Object?> get props => [
    email,
    password,
    username,
    displayName,
    phoneNumber,
    birthdate,
    address,
  ];
}

class PassengerRegisterStatusReset extends PassengerRegisterEvent {
  const PassengerRegisterStatusReset();
}
