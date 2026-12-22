import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';
import 'package:gabus_build/features/auth/1_domain/entities/passenger_registration_request.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthSession>> signInPassenger({
    required String emailOrUsername,
    required String password,
  });

  Future<Either<Failure, bool>> checkUsernameAvailability({
    required String username,
  });

  Future<Either<Failure, AuthSession>> registerPassenger({
    required PassengerRegistrationRequest request,
  });

  Future<Either<Failure, Unit>> sendPasswordResetEmail({required String email});

  Future<Either<Failure, Unit>> signOutCurrentUser();

  AuthSession? getCurrentAuthSession();

  Future<Either<Failure, bool>> refreshCurrentUserVerification();
}
