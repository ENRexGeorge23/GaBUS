import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gabus_build/features/auth/1_domain/entities/passenger_registration_request.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/check_username_availability_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/register_passenger_use_case.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_event.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_state.dart';

class PassengerRegisterBloc
    extends Bloc<PassengerRegisterEvent, PassengerRegisterState> {
  PassengerRegisterBloc({
    required this.checkUsernameAvailabilityUseCase,
    required this.registerPassengerUseCase,
  }) : super(const PassengerRegisterState()) {
    on<PassengerRegisterSelectedGenderChanged>(_onSelectedGenderChanged);
    on<PassengerRegisterSubmitted>(_onSubmitted);
    on<PassengerRegisterStatusReset>(_onStatusReset);
  }

  final CheckUsernameAvailabilityUseCase checkUsernameAvailabilityUseCase;
  final RegisterPassengerUseCase registerPassengerUseCase;

  void _onSelectedGenderChanged(
    PassengerRegisterSelectedGenderChanged event,
    Emitter<PassengerRegisterState> emit,
  ) {
    emit(state.copyWith(selectedGender: event.gender));
  }

  Future<void> _onSubmitted(
    PassengerRegisterSubmitted event,
    Emitter<PassengerRegisterState> emit,
  ) async {
    emit(
      state.copyWith(
        status: PassengerRegisterStatus.submitting,
        message: '',
        resetSession: true,
      ),
    );

    final availabilityResult = await checkUsernameAvailabilityUseCase(
      username: event.username,
    );

    final isAvailable = availabilityResult.fold<bool?>((failure) {
      emit(
        state.copyWith(
          status: PassengerRegisterStatus.failure,
          message: failure.message,
          resetSession: true,
        ),
      );
      return null;
    }, (available) => available);

    if (isAvailable == null) {
      return;
    }

    if (!isAvailable) {
      emit(
        state.copyWith(
          status: PassengerRegisterStatus.failure,
          message: 'The username is already in use',
          resetSession: true,
        ),
      );
      return;
    }

    final result = await registerPassengerUseCase(
      request: PassengerRegistrationRequest(
        email: event.email,
        password: event.password,
        username: event.username,
        displayName: event.displayName,
        phoneNumber: event.phoneNumber,
        birthdate: event.birthdate,
        sex: state.selectedGender ?? 'Gender',
        address: event.address,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PassengerRegisterStatus.failure,
          message: failure.message,
          resetSession: true,
        ),
      ),
      (session) => emit(
        state.copyWith(
          status: PassengerRegisterStatus.success,
          message:
              'Please check your email and verify your account before logging in.',
          session: session,
        ),
      ),
    );
  }

  void _onStatusReset(
    PassengerRegisterStatusReset event,
    Emitter<PassengerRegisterState> emit,
  ) {
    emit(state.copyWith(status: PassengerRegisterStatus.initial, message: ''));
  }
}
