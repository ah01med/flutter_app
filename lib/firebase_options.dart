import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('FirebaseOptions for web not configured.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        // Desktop builds reuse the Android configuration until platform-specific
        // Firebase apps are provisioned. Configure dedicated apps via
        // `flutterfire configure` when ready.
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        throw UnsupportedError(
            'FirebaseOptions not configured for this platform.');
      default:
        throw UnsupportedError(
            'DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDAr07FRYKENuuwelnq8dJOyw-NhvoQJ0Q',
    appId: '1:496675410623:android:ea981fbdf28fefb79dac0a',
    messagingSenderId: '496675410623',
    projectId: 'belajarhub-app',
    storageBucket: 'belajarhub-app.firebasestorage.app',
  );
}
