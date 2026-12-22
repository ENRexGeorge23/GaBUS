import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gabus_build/common/theme_helper.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_bloc.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_event.dart';
import 'package:gabus_build/features/auth/2_presentation/bloc/forgot_password_state.dart';
import 'package:gabus_build/features/auth/2_presentation/validators/auth_form_validators.dart';
import 'package:gabus_build/screens/authentication/users/login_screen.dart';

class PassengerForgotPasswordScreenLoaded extends StatefulWidget {
  const PassengerForgotPasswordScreenLoaded({super.key});

  @override
  State<PassengerForgotPasswordScreenLoaded> createState() =>
      _PassengerForgotPasswordScreenLoadedState();
}

class _PassengerForgotPasswordScreenLoadedState
    extends State<PassengerForgotPasswordScreenLoaded> {
  final _emailKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_emailKey.currentState!.validate()) {
      return;
    }

    context.read<ForgotPasswordBloc>().add(
      ForgotPasswordSubmitted(email: _emailController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordBloc, ForgotPasswordState>(
      listener: (context, state) {
        if (state.status == ForgotPasswordStatus.initial ||
            state.message.isEmpty) {
          return;
        }

        final message = state.message;
        context.read<ForgotPasswordBloc>().add(
          const ForgotPasswordStatusReset(),
        );
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFFEFFDB),
          body: SingleChildScrollView(
            child: Column(
              children: [
                SafeArea(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(25, 150, 25, 10),
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                    child: Column(
                      children: [
                        Container(
                          alignment: Alignment.topLeft,
                          margin: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Forgot Password?',
                                style: TextStyle(
                                  fontSize: 35,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Enter the email address associated with your account.',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'We will email you a link to reset the password of your account.',
                                style: TextStyle(color: Colors.black38),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        Form(
                          key: _emailKey,
                          child: Column(
                            children: <Widget>[
                              Container(
                                decoration: ThemeHelper()
                                    .inputBoxDecorationShaddow(),
                                child: TextFormField(
                                  controller: _emailController,
                                  decoration: ThemeHelper().textInputDecoration(
                                    'Email',
                                    'Enter your email',
                                  ),
                                  validator: validateEmail,
                                ),
                              ),
                              const SizedBox(height: 40),
                              Container(
                                decoration: ThemeHelper().buttonBoxDecoration(
                                  context,
                                ),
                                child: ElevatedButton(
                                  style: ThemeHelper().buttonStyle(),
                                  onPressed: state.isSubmitting
                                      ? null
                                      : _submit,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      40,
                                      10,
                                      40,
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
                                            'Send',
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 30),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(
                                      text: 'Remember your password? ',
                                    ),
                                    TextSpan(
                                      text: 'Login',
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          Navigator.pushReplacementNamed(
                                            context,
                                            LoginScreen.routeName,
                                          );
                                        },
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
