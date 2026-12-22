import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gabus_build/features/auth/0_data/data_sources/auth_remote_data_source.dart';
import 'package:gabus_build/features/auth/0_data/models/auth_session_model.dart';
import 'package:gabus_build/features/auth/0_data/repositories/auth_repository_impl.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';

import '../../support/fake_auth_remote_data_source.dart';
import '../../support/test_auth_data.dart';

void main() {
  group('AuthRepositoryImpl', () {
    test('returns failure when username is already in use', () async {
      final remoteDataSource = FakeAuthRemoteDataSource()
        ..registerError = const AuthRemoteDataSourceException(
          code: 'username-already-in-use',
          message: 'The username is already in use',
        );
      final repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource);

      final result = await repository.registerPassenger(
        request: testRegistrationRequest,
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.fold((failure) => failure.message, (_) => ''),
        'The username is already in use',
      );
    });

    test('maps duplicate email during registration', () async {
      final remoteDataSource = FakeAuthRemoteDataSource()
        ..registerError = FirebaseAuthException(code: 'email-already-in-use');
      final repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource);

      final result = await repository.registerPassenger(
        request: testRegistrationRequest,
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.fold((failure) => failure.message, (_) => ''),
        'Email provided is already in use',
      );
    });

    test('maps weak password during registration', () async {
      final remoteDataSource = FakeAuthRemoteDataSource()
        ..registerError = FirebaseAuthException(code: 'weak-password');
      final repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource);

      final result = await repository.registerPassenger(
        request: testRegistrationRequest,
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.fold((failure) => failure.message, (_) => ''),
        'Password must be at least 6 characters.',
      );
    });

    test('signs out when sign-in returns an unverified user', () async {
      final remoteDataSource = FakeAuthRemoteDataSource()
        ..signInSession = const AuthSessionModel(
          userId: 'user-2',
          email: 'pending@example.com',
          isEmailVerified: false,
          role: AuthRole.passenger,
        );
      final repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource);

      final result = await repository.signInPassenger(
        emailOrUsername: 'pending@example.com',
        password: 'secret123',
      );

      expect(result.isLeft(), isTrue);
      expect(remoteDataSource.signOutCallCount, 1);
      expect(
        result.fold((failure) => failure.message, (_) => ''),
        'Please verify your email before logging in.',
      );
    });

    test('returns success when password reset email is sent', () async {
      final remoteDataSource = FakeAuthRemoteDataSource();
      final repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource);

      final result = await repository.sendPasswordResetEmail(
        email: 'passenger@example.com',
      );

      expect(result, const Right(unit));
    });

    test('maps password reset failure correctly', () async {
      final remoteDataSource = FakeAuthRemoteDataSource()
        ..passwordResetError = FirebaseAuthException(code: 'invalid-email');
      final repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource);

      final result = await repository.sendPasswordResetEmail(
        email: 'bad-email',
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.fold((failure) => failure.message, (_) => ''),
        'Invalid email address.',
      );
    });

    test('returns success when sign out completes', () async {
      final remoteDataSource = FakeAuthRemoteDataSource();
      final repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource);

      final result = await repository.signOutCurrentUser();

      expect(result, const Right(unit));
      expect(remoteDataSource.signOutCallCount, 1);
    });
  });
}
