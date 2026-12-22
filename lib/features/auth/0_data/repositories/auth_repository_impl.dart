import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gabus_build/core/error/failure.dart';
import 'package:gabus_build/features/auth/0_data/data_sources/auth_remote_data_source.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';
import 'package:gabus_build/features/auth/1_domain/entities/passenger_registration_request.dart';
import 'package:gabus_build/features/auth/1_domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({required this.remoteDataSource});

  final AuthRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, AuthSession>> signInPassenger({
    required String emailOrUsername,
    required String password,
  }) async {
    try {
      final session = await remoteDataSource.signInPassenger(
        emailOrUsername: emailOrUsername,
        password: password,
      );

      if (!session.isEmailVerified) {
        await remoteDataSource.signOutCurrentUser();
        return const Left(
          AuthFailure(message: 'Please verify your email before logging in.'),
        );
      }

      return Right(session);
    } on FirebaseAuthException catch (error) {
      return Left(AuthFailure(message: _mapFirebaseError(error)));
    } on AuthRemoteDataSourceException catch (error) {
      return Left(AuthFailure(message: error.message));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to sign in right now.'),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> checkUsernameAvailability({
    required String username,
  }) async {
    try {
      final isAvailable = await remoteDataSource.checkUsernameAvailability(
        username: username,
      );

      return Right(isAvailable);
    } on FirebaseAuthException catch (error) {
      return Left(AuthFailure(message: _mapFirebaseError(error)));
    } on AuthRemoteDataSourceException catch (error) {
      return Left(AuthFailure(message: _mapRemoteError(error)));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to check username availability.'),
      );
    }
  }

  @override
  Future<Either<Failure, AuthSession>> registerPassenger({
    required PassengerRegistrationRequest request,
  }) async {
    try {
      final session = await remoteDataSource.registerPassenger(
        request: request,
      );

      return Right(session);
    } on FirebaseAuthException catch (error) {
      return Left(AuthFailure(message: _mapFirebaseError(error)));
    } on AuthRemoteDataSourceException catch (error) {
      return Left(AuthFailure(message: _mapRemoteError(error)));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to register right now.'),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> sendPasswordResetEmail({
    required String email,
  }) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email: email);
      return const Right(unit);
    } on FirebaseAuthException catch (error) {
      return Left(AuthFailure(message: _mapFirebaseError(error)));
    } on AuthRemoteDataSourceException catch (error) {
      return Left(AuthFailure(message: _mapRemoteError(error)));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Error sending password reset email'),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> signOutCurrentUser() async {
    try {
      await remoteDataSource.signOutCurrentUser();
      return const Right(unit);
    } on FirebaseAuthException catch (error) {
      return Left(AuthFailure(message: _mapFirebaseError(error)));
    } on AuthRemoteDataSourceException catch (error) {
      return Left(AuthFailure(message: _mapRemoteError(error)));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to sign out right now.'),
      );
    }
  }

  @override
  AuthSession? getCurrentAuthSession() {
    return remoteDataSource.getCurrentAuthSession();
  }

  @override
  Future<Either<Failure, bool>> refreshCurrentUserVerification() async {
    try {
      final isVerified = await remoteDataSource
          .refreshCurrentUserVerification();
      return Right(isVerified);
    } on FirebaseAuthException catch (error) {
      return Left(AuthFailure(message: _mapFirebaseError(error)));
    } on AuthRemoteDataSourceException catch (error) {
      return Left(AuthFailure(message: _mapRemoteError(error)));
    } catch (_) {
      return const Left(
        UnknownFailure(message: 'Unable to refresh verification status.'),
      );
    }
  }

  String _mapFirebaseError(FirebaseAuthException error) {
    switch (error.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email/username or password.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'email-already-in-use':
        return 'Email provided is already in use';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return error.message ?? 'Unable to sign in right now.';
    }
  }

  String _mapRemoteError(AuthRemoteDataSourceException error) {
    switch (error.code) {
      case 'username-already-in-use':
        return 'The username is already in use';
      default:
        return error.message;
    }
  }
}
