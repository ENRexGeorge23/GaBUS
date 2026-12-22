import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';
import 'package:gabus_build/features/auth/1_domain/repositories/auth_repository.dart';

class SignInPassengerUseCase {
  const SignInPassengerUseCase({
    required this.repository,
  });

  final AuthRepository repository;

  Future<Either<Failure, AuthSession>> call({
    required String emailOrUsername,
    required String password,
  }) {
    return repository.signInPassenger(
      emailOrUsername: emailOrUsername,
      password: password,
    );
  }
}
