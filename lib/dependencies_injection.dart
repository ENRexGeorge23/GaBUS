import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get_it/get_it.dart';
import 'package:gabus_build/features/auth/0_data/data_sources/auth_remote_data_source.dart';
import 'package:gabus_build/features/auth/0_data/repositories/auth_repository_impl.dart';
import 'package:gabus_build/features/auth/1_domain/repositories/auth_repository.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/check_username_availability_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/get_current_auth_session_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/refresh_current_user_verification_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/register_passenger_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/send_password_reset_email_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/sign_in_passenger_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/sign_out_current_user_use_case.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_sign_in_bloc.dart';
import 'package:gabus_build/features/passenger/booking/0_data/data_sources/passenger_booking_remote_data_source.dart';
import 'package:gabus_build/features/passenger/booking/0_data/repositories/passenger_booking_repository_impl.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/repositories/passenger_booking_repository.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/cancel_latest_passenger_booking_use_case.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/confirm_passenger_booking_use_case.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/release_passenger_seat_selection_use_case.dart';
import 'package:gabus_build/features/passenger/booking/1_domain/use_cases/watch_latest_passenger_bookings_use_case.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_booking_summary_bloc.dart';
import 'package:gabus_build/features/passenger/booking/2_presentation/bloc/passenger_payment_bloc.dart';
import 'package:gabus_build/features/passenger/wallet/0_data/data_sources/passenger_wallet_remote_data_source.dart';
import 'package:gabus_build/features/passenger/wallet/0_data/repositories/passenger_wallet_repository_impl.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/repositories/passenger_wallet_repository.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/apply_passenger_wallet_refund_credit_use_case.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/deduct_passenger_wallet_balance_use_case.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/get_passenger_wallet_balance_use_case.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/top_up_passenger_wallet_use_case.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/watch_passenger_wallet_booking_charge_transactions_use_case.dart';
import 'package:gabus_build/features/passenger/wallet/1_domain/use_cases/watch_passenger_wallet_credit_transactions_use_case.dart';

final GetIt sl = GetIt.instance;

/// Registers dependencies for the feature-first migration target.
///
/// Legacy providers still coexist with this setup while features are moved
/// incrementally into the new architecture.
Future<void> initializeDependencies() async {
  if (!sl.isRegistered<FirebaseAuth>()) {
    sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  }

  if (!sl.isRegistered<FirebaseFirestore>()) {
    sl.registerLazySingleton<FirebaseFirestore>(
      () => FirebaseFirestore.instance,
    );
  }

  if (!sl.isRegistered<FirebaseDatabase>()) {
    sl.registerLazySingleton<FirebaseDatabase>(() => FirebaseDatabase.instance);
  }

  if (!sl.isRegistered<AuthRemoteDataSource>()) {
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => FirebaseAuthRemoteDataSource(firebaseAuth: sl(), firestore: sl()),
    );
  }

  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteDataSource: sl()),
    );
  }

  if (!sl.isRegistered<CheckUsernameAvailabilityUseCase>()) {
    sl.registerLazySingleton<CheckUsernameAvailabilityUseCase>(
      () => CheckUsernameAvailabilityUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<RegisterPassengerUseCase>()) {
    sl.registerLazySingleton<RegisterPassengerUseCase>(
      () => RegisterPassengerUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<SendPasswordResetEmailUseCase>()) {
    sl.registerLazySingleton<SendPasswordResetEmailUseCase>(
      () => SendPasswordResetEmailUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<SignOutCurrentUserUseCase>()) {
    sl.registerLazySingleton<SignOutCurrentUserUseCase>(
      () => SignOutCurrentUserUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<GetCurrentAuthSessionUseCase>()) {
    sl.registerLazySingleton<GetCurrentAuthSessionUseCase>(
      () => GetCurrentAuthSessionUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<RefreshCurrentUserVerificationUseCase>()) {
    sl.registerLazySingleton<RefreshCurrentUserVerificationUseCase>(
      () => RefreshCurrentUserVerificationUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<SignInPassengerUseCase>()) {
    sl.registerLazySingleton<SignInPassengerUseCase>(
      () => SignInPassengerUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<PassengerWalletRemoteDataSource>()) {
    sl.registerLazySingleton<PassengerWalletRemoteDataSource>(
      () => FirebasePassengerWalletRemoteDataSource(
        firebaseAuth: sl(),
        firestore: sl(),
      ),
    );
  }

  if (!sl.isRegistered<PassengerWalletRepository>()) {
    sl.registerLazySingleton<PassengerWalletRepository>(
      () => PassengerWalletRepositoryImpl(remoteDataSource: sl()),
    );
  }

  if (!sl.isRegistered<GetPassengerWalletBalanceUseCase>()) {
    sl.registerLazySingleton<GetPassengerWalletBalanceUseCase>(
      () => GetPassengerWalletBalanceUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<WatchPassengerWalletCreditTransactionsUseCase>()) {
    sl.registerLazySingleton<WatchPassengerWalletCreditTransactionsUseCase>(
      () => WatchPassengerWalletCreditTransactionsUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<TopUpPassengerWalletUseCase>()) {
    sl.registerLazySingleton<TopUpPassengerWalletUseCase>(
      () => TopUpPassengerWalletUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<DeductPassengerWalletBalanceUseCase>()) {
    sl.registerLazySingleton<DeductPassengerWalletBalanceUseCase>(
      () => DeductPassengerWalletBalanceUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<ApplyPassengerWalletRefundCreditUseCase>()) {
    sl.registerLazySingleton<ApplyPassengerWalletRefundCreditUseCase>(
      () => ApplyPassengerWalletRefundCreditUseCase(repository: sl()),
    );
  }

  if (!sl
      .isRegistered<WatchPassengerWalletBookingChargeTransactionsUseCase>()) {
    sl.registerLazySingleton<
      WatchPassengerWalletBookingChargeTransactionsUseCase
    >(
      () => WatchPassengerWalletBookingChargeTransactionsUseCase(
        repository: sl(),
      ),
    );
  }

  if (!sl.isRegistered<PassengerBookingRemoteDataSource>()) {
    sl.registerLazySingleton<PassengerBookingRemoteDataSource>(
      () => FirebasePassengerBookingRemoteDataSource(
        firebaseAuth: sl(),
        firestore: sl(),
        firebaseDatabase: sl(),
      ),
    );
  }

  if (!sl.isRegistered<PassengerBookingRepository>()) {
    sl.registerLazySingleton<PassengerBookingRepository>(
      () => PassengerBookingRepositoryImpl(remoteDataSource: sl()),
    );
  }

  if (!sl.isRegistered<WatchLatestPassengerBookingsUseCase>()) {
    sl.registerLazySingleton<WatchLatestPassengerBookingsUseCase>(
      () => WatchLatestPassengerBookingsUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<ConfirmPassengerBookingUseCase>()) {
    sl.registerLazySingleton<ConfirmPassengerBookingUseCase>(
      () => ConfirmPassengerBookingUseCase(
        bookingRepository: sl(),
        walletRepository: sl(),
      ),
    );
  }

  if (!sl.isRegistered<CancelLatestPassengerBookingUseCase>()) {
    sl.registerLazySingleton<CancelLatestPassengerBookingUseCase>(
      () => CancelLatestPassengerBookingUseCase(
        bookingRepository: sl(),
        walletRepository: sl(),
      ),
    );
  }

  if (!sl.isRegistered<ReleasePassengerSeatSelectionUseCase>()) {
    sl.registerLazySingleton<ReleasePassengerSeatSelectionUseCase>(
      () => ReleasePassengerSeatSelectionUseCase(repository: sl()),
    );
  }

  if (!sl.isRegistered<PassengerPaymentBloc>()) {
    sl.registerFactory<PassengerPaymentBloc>(
      () => PassengerPaymentBloc(
        getCurrentAuthSessionUseCase: sl(),
        getPassengerWalletBalanceUseCase: sl(),
        confirmPassengerBookingUseCase: sl(),
      ),
    );
  }

  if (!sl.isRegistered<PassengerBookingSummaryBloc>()) {
    sl.registerFactory<PassengerBookingSummaryBloc>(
      () => PassengerBookingSummaryBloc(
        watchLatestPassengerBookingsUseCase: sl(),
        cancelLatestPassengerBookingUseCase: sl(),
      ),
    );
  }

  if (!sl.isRegistered<PassengerSignInBloc>()) {
    sl.registerFactory<PassengerSignInBloc>(
      () => PassengerSignInBloc(signInPassengerUseCase: sl()),
    );
  }

  if (!sl.isRegistered<PassengerRegisterBloc>()) {
    sl.registerFactory<PassengerRegisterBloc>(
      () => PassengerRegisterBloc(
        checkUsernameAvailabilityUseCase: sl(),
        registerPassengerUseCase: sl(),
      ),
    );
  }

  if (!sl.isRegistered<ForgotPasswordBloc>()) {
    sl.registerFactory<ForgotPasswordBloc>(
      () => ForgotPasswordBloc(sendPasswordResetEmailUseCase: sl()),
    );
  }
}
