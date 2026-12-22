import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import 'package:gabus_build/common/theme_helper.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_event.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/passenger_register_state.dart';
import 'package:gabus_build/features/auth/2_presentation/validators/auth_form_validators.dart';
import 'package:gabus_build/screens/authentication/users/login_screen.dart';

class PassengerRegisterScreenLoaded extends StatefulWidget {
  const PassengerRegisterScreenLoaded({super.key});

  @override
  State<PassengerRegisterScreenLoaded> createState() =>
      _PassengerRegisterScreenLoadedState();
}

class _PassengerRegisterScreenLoadedState
    extends State<PassengerRegisterScreenLoaded> {
  static const List<String> _genderOptions = ['Male', 'Female'];

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _birthdateController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _displayNameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _birthdateController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.read<PassengerRegisterBloc>().add(
      PassengerRegisterSubmitted(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        username: _usernameController.text.trim(),
        displayName: _displayNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        birthdate: _birthdateController.text.trim(),
        address: _addressController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PassengerRegisterBloc, PassengerRegisterState>(
      listener: (context, state) {
        if (state.status == PassengerRegisterStatus.failure &&
            state.message.isNotEmpty) {
          final message = state.message;
          context.read<PassengerRegisterBloc>().add(
            const PassengerRegisterStatusReset(),
          );
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }

        if (state.status == PassengerRegisterStatus.success &&
            state.message.isNotEmpty) {
          final message = state.message;
          context.read<PassengerRegisterBloc>().add(
            const PassengerRegisterStatusReset(),
          );
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
          Navigator.pushReplacementNamed(context, LoginScreen.routeName);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFFEFFDB),
          body: SingleChildScrollView(
            child: Container(
              margin: const EdgeInsets.fromLTRB(0, 50, 0, 0),
              child: Column(
                children: [
                  Container(
                    alignment: Alignment.center,
                    child: const Text(
                      'Sign up',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.bold,
                        fontSize: 60,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Container(
                    alignment: Alignment.center,
                    child: const Text(
                      'Create an Account, its free',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.normal,
                        fontSize: 13,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(15, 5, 15, 10),
                    padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
                    alignment: Alignment.center,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Container(
                            decoration: ThemeHelper()
                                .inputBoxDecorationShaddow(),
                            child: TextFormField(
                              controller: _displayNameController,
                              decoration: ThemeHelper().textInputDecoration(
                                'Full Name*',
                                'Enter your full name',
                              ),
                              validator: validateDisplayName,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: ThemeHelper()
                                .inputBoxDecorationShaddow(),
                            child: TextFormField(
                              controller: _usernameController,
                              decoration: ThemeHelper().textInputDecoration(
                                'Username*',
                                'Enter your username',
                              ),
                              validator: validateUsername,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: ThemeHelper()
                                .inputBoxDecorationShaddow(),
                            child: TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: ThemeHelper().textInputDecoration(
                                'Email*',
                                'Enter your email',
                              ),
                              validator: validateEmail,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: ThemeHelper()
                                .inputBoxDecorationShaddow(),
                            child: TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: ThemeHelper().textInputDecoration(
                                'Mobile Number*',
                                'Enter your mobile number',
                              ),
                              validator: validatePhoneNumber,
                              inputFormatters: [
                                MaskTextInputFormatter(mask: '+63##########'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: ThemeHelper()
                                .inputBoxDecorationShaddow(),
                            child: TextFormField(
                              controller: _birthdateController,
                              decoration: ThemeHelper().textInputDecoration(
                                'Birthdate*',
                                'Select Your Birthdate',
                              ),
                              validator: validateBirthdate,
                              onTap: () async {
                                final pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime(2000),
                                  firstDate: DateTime(1940),
                                  lastDate: DateTime.now(),
                                );

                                if (pickedDate != null) {
                                  _birthdateController.text = DateFormat.yMMMd()
                                      .format(pickedDate);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: ThemeHelper()
                                .inputBoxDecorationShaddow(),
                            child: DropdownButtonFormField<String>(
                              initialValue:
                                  state.selectedGender != null &&
                                      _genderOptions.contains(
                                        state.selectedGender,
                                      )
                                  ? state.selectedGender
                                  : null,
                              decoration: ThemeHelper().textInputDecoration(
                                'Gender',
                                'Select Your Gender',
                              ),
                              items: _genderOptions
                                  .map(
                                    (item) => DropdownMenuItem<String>(
                                      value: item,
                                      child: Text(item),
                                    ),
                                  )
                                  .toList(),
                              onChanged: state.isSubmitting
                                  ? null
                                  : (newValue) {
                                      context.read<PassengerRegisterBloc>().add(
                                        PassengerRegisterSelectedGenderChanged(
                                          newValue,
                                        ),
                                      );
                                    },
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: ThemeHelper()
                                .inputBoxDecorationShaddow(),
                            child: TextFormField(
                              controller: _addressController,
                              decoration: ThemeHelper().textInputDecoration(
                                'Address*',
                                'Enter your current address',
                              ),
                              validator: validateAddress,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: ThemeHelper()
                                .inputBoxDecorationShaddow(),
                            child: TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: ThemeHelper().textInputDecoration(
                                'Password*',
                                'Enter your password',
                              ),
                              validator: validatePassword,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: ThemeHelper()
                                .inputBoxDecorationShaddow(),
                            child: TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: true,
                              decoration: ThemeHelper().textInputDecoration(
                                'Confirm Password*',
                                'Re-enter your password',
                              ),
                              validator: (value) => validateConfirmPassword(
                                value,
                                _passwordController.text,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            margin: const EdgeInsets.fromLTRB(15, 0, 15, 10),
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                backgroundColor: const Color(0xFFFF8B00),
                              ),
                              onPressed: state.isSubmitting ? null : _submit,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  60,
                                  10,
                                  60,
                                  10,
                                ),
                                child: state.isSubmitting
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.black,
                                        ),
                                      )
                                    : const Text(
                                        'Register',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.black,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.fromLTRB(20, 0, 10, 20),
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  const TextSpan(
                                    text: 'Already have an account? ',
                                  ),
                                  TextSpan(
                                    text: 'Log in',
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        Navigator.pushReplacementNamed(
                                          context,
                                          LoginScreen.routeName,
                                        );
                                      },
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
