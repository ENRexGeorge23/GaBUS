import 'package:equatable/equatable.dart';

class PassengerRegistrationRequest extends Equatable {
  const PassengerRegistrationRequest({
    required this.email,
    required this.password,
    required this.username,
    required this.displayName,
    required this.phoneNumber,
    required this.birthdate,
    required this.sex,
    required this.address,
  });

  final String email;
  final String password;
  final String username;
  final String displayName;
  final String phoneNumber;
  final String birthdate;
  final String sex;
  final String address;

  @override
  List<Object?> get props => [
        email,
        password,
        username,
        displayName,
        phoneNumber,
        birthdate,
        sex,
        address,
      ];
}
