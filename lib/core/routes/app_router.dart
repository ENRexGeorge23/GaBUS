import 'package:flutter/material.dart';

/// Central router for the target feature-first architecture.
///
/// The legacy app still uses the large route table in `main.dart`. New feature
/// routes should be added here as flows are migrated.
class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      builder: (_) => UnknownRouteScreen(routeName: settings.name ?? 'unknown'),
      settings: settings,
    );
  }
}

class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({
    super.key,
    required this.routeName,
  });

  final String routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unknown Route'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No route has been registered yet for "$routeName".',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
