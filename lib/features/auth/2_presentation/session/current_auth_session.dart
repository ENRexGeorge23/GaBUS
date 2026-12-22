import 'package:gabus_build/dependencies_injection.dart';
import 'package:gabus_build/features/auth/1_domain/entities/auth_session.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/get_current_auth_session_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/sign_out_current_user_use_case.dart';

AuthSession? getCurrentAuthSession() {
  return sl<GetCurrentAuthSessionUseCase>()();
}

String? getCurrentAuthUserId() {
  return getCurrentAuthSession()?.userId;
}

Future<bool> signOutCurrentAuthSession() async {
  final result = await sl<SignOutCurrentUserUseCase>()();
  return result.isRight();
}
