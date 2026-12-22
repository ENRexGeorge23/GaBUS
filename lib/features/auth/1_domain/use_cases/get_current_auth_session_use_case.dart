import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';
import 'package:gabus_build/features/auth/1_domain/repositories/auth_repository.dart';

class GetCurrentAuthSessionUseCase {
  const GetCurrentAuthSessionUseCase({
    required this.repository,
  });

  final AuthRepository repository;

  AuthSession? call() {
    return repository.getCurrentAuthSession();
  }
}
