// File generated manually based on android/app/google-services.json configuration.
// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBYydWW9eDGQ5KjVJmLadtGF6OVWsrkBpY',
    appId: '1:227126376566:android:f5dcbfd958a9587f600757',
    messagingSenderId: '227126376566',
    projectId: 'contact-s-361e1',
    storageBucket: 'contact-s-361e1.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBYydWW9eDGQ5KjVJmLadtGF6OVWsrkBpY',
    appId: '1:227126376566:ios:f5dcbfd958a9587f600757',
    messagingSenderId: '227126376566',
    projectId: 'contact-s-361e1',
    iosBundleId: 'com.app.contact_scanne',
    storageBucket: 'contact-s-361e1.firebasestorage.app',
  );
}
