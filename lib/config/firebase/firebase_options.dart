import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform. '
          'Run "flutterfire configure" to generate a new firebase_options.dart file.',
        );
    }
  }

  // TODO: Replace with your actual Firebase project credentials.
  // Run "flutterfire configure" to auto-generate these values.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDw9T0BrX6Cp88Of1BAvrkPM1uhsJ76_30',
    appId: '1:938773174092:android:c2f4d1bce01fdc5eeba1e9',
    messagingSenderId: '938773174092',
    projectId: 'e-ranger-909bd',
    storageBucket: 'e-ranger-909bd.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBxFe9cWi30HK7E9X4JzMsUtqWucwRZF_A',
    appId: '1:938773174092:ios:72937d737ff0ee89eba1e9',
    messagingSenderId: '938773174092',
    projectId: 'e-ranger-909bd',
    storageBucket: 'e-ranger-909bd.firebasestorage.app',
    iosBundleId: 'com.live.auction.liveauction',
  );
}
