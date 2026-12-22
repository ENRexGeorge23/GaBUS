import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/1_domain/repositories/auth_repository.dart';

class SendPasswordResetEmailUseCase {
  const SendPasswordResetEmailUseCase({
    required this.repository,
  });

  final AuthRepository repository;

  Future<Either<Failure, Unit>> call({
    required String email,
  }) {
    return repository.sendPasswordResetEmail(email: email);
  }
}
