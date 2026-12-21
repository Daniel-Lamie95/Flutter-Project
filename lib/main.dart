import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:launchpathprojectfinal/core/config/firebase_config.example.dart';
import 'app/app.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const LaunchPathApp());
}
