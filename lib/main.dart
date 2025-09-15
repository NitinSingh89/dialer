
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:myapp/twilio_service.dart';
import 'package:twilio_voice/twilio_voice.dart';
import 'dart:developer' as developer;
import 'package:firebase_core/firebase_core.dart';
import 'package:myapp/auth_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Dialer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const AuthScreen(), // Changed to AuthScreen
    );
  }
}

// DialerScreen is now in its own file: lib/dialer_screen.dart
// We will create that file and move the code there.
