import 'package:gabus_build/features/auth/0_data/data_sources/auth_remote_data_source.dart';
import 'package:gabus_build/features/auth/0_data/models/auth_session_model.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';
import 'package:gabus_build/features/auth/1_domain/entities/passenger_registration_request.dart';

class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  AuthSessionModel signInSession = const AuthSessionModel(
    userId: 'user-1',
    email: 'passenger@example.com',
    isEmailVerified: true,
    role: AuthRole.passenger,
  );
  AuthSessionModel registerSession = const AuthSessionModel(
    userId: 'user-1',
    email: 'passenger@example.com',
    isEmailVerified: true,
    role: AuthRole.passenger,
  );
  AuthSessionModel? currentSession = const AuthSessionModel(
    userId: 'user-1',
    email: 'passenger@example.com',
    isEmailVerified: true,
    role: AuthRole.passenger,
  );
  Object? signInError;
  Object? registerError;
  Object? usernameAvailabilityError;
  Object? passwordResetError;
  Object? refreshVerificationError;
  Object? signOutError;
  bool usernameAvailability = true;
  bool refreshedVerification = true;
  int signOutCallCount = 0;

  @override
  Future<bool> checkUsernameAvailability({required String username}) async {
    if (usernameAvailabilityError != null) {
      throw usernameAvailabilityError!;
    }

    return usernameAvailability;
  }

  @override
  AuthSessionModel? getCurrentAuthSession() {
    return currentSession;
  }

  @override
  Future<AuthSessionModel> registerPassenger({
    required PassengerRegistrationRequest request,
  }) async {
    if (registerError != null) {
      throw registerError!;
    }

    return registerSession;
  }

  @override
  Future<bool> refreshCurrentUserVerification() async {
    if (refreshVerificationError != null) {
      throw refreshVerificationError!;
    }

    return refreshedVerification;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    if (passwordResetError != null) {
      throw passwordResetError!;
    }
  }

  @override
  Future<AuthSessionModel> signInPassenger({
    required String emailOrUsername,
    required String password,
  }) async {
    if (signInError != null) {
      throw signInError!;
    }

    return signInSession;
  }

  @override
  Future<void> signOutCurrentUser() async {
    if (signOutError != null) {
      throw signOutError!;
    }

    signOutCallCount++;
  }
}
