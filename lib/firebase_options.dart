import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyC1sIuu4ULlG6bbroub2eGFXfCD_FH51nc",
    appId: '1:199174606621:web:a718cb8422cc8e3aec9bf4',
    messagingSenderId: '199174606621',
    projectId: 'focus-mechanic-516013-q6',
    authDomain: 'focus-mechanic-516013-q6.firebaseapp.com',
    storageBucket: 'focus-mechanic-516013-q6.firebasestorage.app',
    measurementId: 'G-7Z1M8T3VGX',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyC1sIuu4ULlG6bbroub2eGFXfCD_FH51nc",
    appId: '1:199174606621:android:YOUR_ANDROID_APP_ID',
    messagingSenderId: '199174606621',
    projectId: 'focus-mechanic-516013-q6',
    storageBucket: 'focus-mechanic-516013-q6.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC1sIuu4ULLG6bbroub2eGFxFCD_FH51nc',
    appId: '1:199174606621:ios:YOUR_IOS_APP_ID',
    messagingSenderId: '199174606621',
    projectId: 'focus-mechanic-516013-q6',
    storageBucket: 'focus-mechanic-516013-q6.firebasestorage.app',
    iosBundleId: 'com.example.bloodDonation',
  );
}