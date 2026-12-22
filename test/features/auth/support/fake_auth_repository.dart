import 'package:dartz/dartz.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';
import 'package:gabus_build/features/auth/1_domain/entities/passenger_registration_request.dart';
import 'package:gabus_build/features/auth/1_domain/repositories/auth_repository.dart';

import 'test_auth_data.dart';

class FakeAuthRepository implements AuthRepository {
  Either<Failure, AuthSession> signInPassengerResult = const Right(
    testAuthSession,
  );
  Either<Failure, bool> usernameAvailabilityResult = const Right(true);
  Either<Failure, AuthSession> registerPassengerResult = const Right(
    testAuthSession,
  );
  Either<Failure, Unit> sendPasswordResetEmailResult = const Right(unit);
  Either<Failure, Unit> signOutCurrentUserResult = const Right(unit);
  Either<Failure, bool> refreshCurrentUserVerificationResult = const Right(
    true,
  );
  AuthSession? currentAuthSession = testAuthSession;

  String? lastEmailOrUsername;
  String? lastPassword;
  String? lastUsername;
  String? lastResetEmail;
  PassengerRegistrationRequest? lastRegistrationRequest;
  int signOutCallCount = 0;

  @override
  Future<Either<Failure, bool>> checkUsernameAvailability({
    required String username,
  }) async {
    lastUsername = username;
    return usernameAvailabilityResult;
  }

  @override
  AuthSession? getCurrentAuthSession() {
    return currentAuthSession;
  }

  @override
  Future<Either<Failure, AuthSession>> registerPassenger({
    required PassengerRegistrationRequest request,
  }) async {
    lastRegistrationRequest = request;
    return registerPassengerResult;
  }

  @override
  Future<Either<Failure, bool>> refreshCurrentUserVerification() async {
    return refreshCurrentUserVerificationResult;
  }

  @override
  Future<Either<Failure, Unit>> sendPasswordResetEmail({
    required String email,
  }) async {
    lastResetEmail = email;
    return sendPasswordResetEmailResult;
  }

  @override
  Future<Either<Failure, Unit>> signOutCurrentUser() async {
    signOutCallCount++;
    return signOutCurrentUserResult;
  }

  @override
  Future<Either<Failure, AuthSession>> signInPassenger({
    required String emailOrUsername,
    required String password,
  }) async {
    lastEmailOrUsername = emailOrUsername;
    lastPassword = password;
    return signInPassengerResult;
  }
}
