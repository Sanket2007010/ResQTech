import 'package:firebase_core/firebase_core.dart';

// Supply settings for YOUR Firebase project via --dart-define, never service-account secrets.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_APP_ID');
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
    const sender = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
    const authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
    if ([apiKey, appId, projectId, sender].any((s) => s.isEmpty)) {
      throw StateError('Configure your own Firebase project before using connected mode.');
    }
    return FirebaseOptions(apiKey: apiKey, appId: appId, messagingSenderId: sender,
      projectId: projectId, authDomain: authDomain.isEmpty ? null : authDomain);
  }
}
