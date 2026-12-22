import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/1_domain/repositories/auth_repository.dart';

class CheckUsernameAvailabilityUseCase {
  const CheckUsernameAvailabilityUseCase({
    required this.repository,
  });

  final AuthRepository repository;

  Future<Either<Failure, bool>> call({
    required String username,
  }) {
    return repository.checkUsernameAvailability(username: username);
  }
}
