import 'dart:async';

import 'package:flutter/material.dart';
import 'package:connectivity/connectivity.dart';
import 'package:gabus_build/dependencies_injection.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/get_current_auth_session_use_case.dart';
import 'package:gabus_build/features/auth/1_domain/use_cases/refresh_current_user_verification_use_case.dart';

import 'authentication/users/login_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);
  static const routeName = '/splash';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isVisible = false;
  late ConnectivityResult _connectivityResult;

  @override
  void initState() {
    super.initState();
    Connectivity().checkConnectivity().then((result) {
      if (!mounted) {
        return;
      }

      setState(() {
        _connectivityResult = result;
        if (_connectivityResult == ConnectivityResult.none) {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text("No Internet Connection"),
                content: const Text(
                  "Please check your internet connection and try again.",
                ),
                actions: <Widget>[
                  TextButton(
                    child: const Text("OK"),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  )
                ],
              );
            },
          );
        }
      });
    });
    final getCurrentAuthSessionUseCase = sl<GetCurrentAuthSessionUseCase>();
    final refreshCurrentUserVerificationUseCase =
        sl<RefreshCurrentUserVerificationUseCase>();

    refreshCurrentUserVerificationUseCase().then((verificationResult) {
      if (!mounted) {
        return;
      }

      final isEmailVerified = verificationResult.getOrElse(() => false);
      final currentSession = getCurrentAuthSessionUseCase();
      final isAuthenticated = currentSession != null;

      if (isEmailVerified && isAuthenticated) {
        Timer(const Duration(milliseconds: 1800), () {
          if (!mounted) {
            return;
          }

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => HomePageScreen()),
            (route) => false,
          );
        });
      } else {
        Timer(
          const Duration(milliseconds: 3000),
          () {
            if (!mounted) {
              return;
            }

            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          },
        );
      }
      Timer(const Duration(milliseconds: 10), () {
        if (!mounted) {
          return;
        }

        setState(() {
          _isVisible =
              true; // Now it is showing fade effect and navigating to Login/Home page
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 255, 139, 0),
            Color.fromARGB(255, 243, 170, 60),
          ],
          begin: FractionalOffset(0, 0),
          end: FractionalOffset(1.0, 0.0),
          stops: [0.0, 1.0],
          tileMode: TileMode.clamp,
        ),
      ),
      child: AnimatedOpacity(
        opacity: _isVisible ? 1.0 : 0,
        duration: const Duration(milliseconds: 2000),
        child: Center(
          child: Container(
            height: 250.0,
            width: 250.0,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 2.0,
                    offset: const Offset(5.0, 3.0),
                    spreadRadius: 2.0,
                  )
                ]),
            child: Center(
              child: Image.asset(
                'assets/images/Gabus-Logo.png',
                fit: BoxFit.cover,
                //put your logo here
              ),
            ),
          ),
        ),
      ),
    );
  }
}
