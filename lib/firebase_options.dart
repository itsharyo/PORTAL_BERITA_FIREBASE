// lib/firebase_options.dart

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

// Nilai-nilai ini bersifat global atau dijadikan fallback
const FirebaseOptions _kDefaultFirebaseOptions = FirebaseOptions(
  apiKey: '', // Ganti dengan nilai API Key Anda
  appId: '', // Ganti dengan APP ID default Anda
  messagingSenderId: '', // Ganti dengan Messaging Sender ID Anda
  projectId: 'fluttermyapp-94f9f',
  storageBucket: 'fluttermyapp-94f9f.appspot.com',
);

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      default:
        // Memberikan fallback untuk platform yang tidak didefinisikan secara spesifik
        return _kDefaultFirebaseOptions;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAcYzPV5j9V8UaZ-qO5R_TK3z6yF5ByHaY',
    appId: '1:214079616490:android:81f002dd0842eca02b2e93',
    messagingSenderId: '214079616490',
    projectId: 'portal-news-ac1eb',
    storageBucket: 'portal-news-ac1eb.firebasestorage.app',
  );

  // --- OPSI SPESIFIK ANDROID ---

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB-Dk9w-sgP7_cpV6McTWHOqjoeUa1OJ6k',
    appId: '1:214079616490:ios:709522c94850a78d2b2e93',
    messagingSenderId: '214079616490',
    projectId: 'portal-news-ac1eb',
    storageBucket: 'portal-news-ac1eb.firebasestorage.app',
    iosBundleId: 'com.example.portalBeritaApp',
  );

  // --- OPSI SPESIFIK IOS ---

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyB-Dk9w-sgP7_cpV6McTWHOqjoeUa1OJ6k',
    appId: '1:214079616490:ios:709522c94850a78d2b2e93',
    messagingSenderId: '214079616490',
    projectId: 'portal-news-ac1eb',
    storageBucket: 'portal-news-ac1eb.firebasestorage.app',
    iosBundleId: 'com.example.portalBeritaApp',
  );

  // --- OPSI SPESIFIK MACOS ---

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDMz8xGyCWLx2MFxukdh5LBcWT7hr_DJeM',
    appId: '1:214079616490:web:6ffc431f1818d2f42b2e93',
    messagingSenderId: '214079616490',
    projectId: 'portal-news-ac1eb',
    authDomain: 'portal-news-ac1eb.firebaseapp.com',
    storageBucket: 'portal-news-ac1eb.firebasestorage.app',
    measurementId: 'G-Y7Z4QXKD21',
  );

  // --- OPSI SPESIFIK WEB ---

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDMz8xGyCWLx2MFxukdh5LBcWT7hr_DJeM',
    appId: '1:214079616490:web:24e0b7c3acaeea5d2b2e93',
    messagingSenderId: '214079616490',
    projectId: 'portal-news-ac1eb',
    authDomain: 'portal-news-ac1eb.firebaseapp.com',
    storageBucket: 'portal-news-ac1eb.firebasestorage.app',
    measurementId: 'G-VRP1RXLMCX',
  );
}
