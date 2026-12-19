
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/login_screen.dart';

// Main entry point of the application.
void main() async {
  // Prepare Flutter before running asynchronous initialization.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase using the platform-specific configuration.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Start the application.
  runApp(const MyApp());
}

// Main widget that sets up the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}
