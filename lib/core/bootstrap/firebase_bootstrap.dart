import 'package:firebase_core/firebase_core.dart';
import 'package:gabus_build/firebase_options.dart';

/// Initializes Firebase for the target feature-first architecture.
///
/// Legacy entrypoints still initialize Firebase inline. New entrypoints should
/// use this helper so startup configuration lives in one place.
Future<FirebaseApp> initializeFirebase() {
  return Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}
