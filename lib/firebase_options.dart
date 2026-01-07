import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
            'DefaultFirebaseOptions have not been configured for linux.');
      default:
        throw UnsupportedError(
            'DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDnYFBssYwejvdCUPdBDMnD0mqZxWr2GB8',
    appId: '1:457281344796:web:7cfc502624cc99fb7556d9',
    messagingSenderId: '457281344796',
    projectId: 'sakooo-cafe',
    authDomain: 'sakooo-cafe.firebaseapp.com',
    storageBucket: 'sakooo-cafe.firebasestorage.app',
    measurementId: 'G-565H5ZYQK4',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCcgpf-y7hCDHmmTzqoClPP8x5PtyQeNig',
    appId: '1:457281344796:android:9570cccaed5ab4f27556d9',
    messagingSenderId: '457281344796',
    projectId: 'sakooo-cafe',
    storageBucket: 'sakooo-cafe.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAR7KQnBNFJWhZWBHrZ_Ig4OuU1N2S7I_o',
    appId: '1:457281344796:ios:29cfa361f79001d67556d9',
    messagingSenderId: '457281344796',
    projectId: 'sakooo-cafe',
    storageBucket: 'sakooo-cafe.firebasestorage.app',
    iosBundleId: 'com.example.sakoCafe',
  );

  static const FirebaseOptions macos = ios;

  static const FirebaseOptions windows = web;
}
