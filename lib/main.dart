import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyAnTMMYkhY0CgLR2Zl36UxY0YJ8ruA8-O4',
      appId: '1:383972757981:android:955d424de44b524a142634',
      messagingSenderId: '383972757981',
      projectId: 'launchpath-ae9c4',
      storageBucket: 'launchpath-ae9c4.firebasestorage.app',
    ),
  );
  runApp(const LaunchPathApp());
}
