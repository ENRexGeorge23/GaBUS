import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';
import 'package:gabus_build/features/auth/1_domain/entities/passenger_registration_request.dart';
import 'package:gabus_build/features/auth/1_domain/repositories/auth_repository.dart';

class RegisterPassengerUseCase {
  const RegisterPassengerUseCase({
    required this.repository,
  });

  final AuthRepository repository;

  Future<Either<Failure, AuthSession>> call({
    required PassengerRegistrationRequest request,
  }) {
    return repository.registerPassenger(request: request);
  }
}
