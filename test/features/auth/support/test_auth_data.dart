import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';
import 'package:gabus_build/features/auth/1_domain/entities/passenger_registration_request.dart';

const testAuthSession = AuthSession(
  userId: 'user-1',
  email: 'passenger@example.com',
  isEmailVerified: true,
  role: AuthRole.passenger,
);

const testUnverifiedAuthSession = AuthSession(
  userId: 'user-2',
  email: 'pending@example.com',
  isEmailVerified: false,
  role: AuthRole.passenger,
);

const testRegistrationRequest = PassengerRegistrationRequest(
  email: 'passenger@example.com',
  password: 'secret123',
  username: 'passenger_1',
  displayName: 'Passenger One',
  phoneNumber: '+639123456789',
  birthdate: 'Jan 1, 2000',
  sex: 'Male',
  address: 'Cebu City',
);
