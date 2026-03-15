import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:staffly_worker_app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Android-safe Firebase initialization: use google-services.json at runtime
  bool firebaseOk = false;
  dynamic initError;
  try {
    await Firebase.initializeApp();
    firebaseOk = true;
    print('Firebase initialized successfully');
  } catch (e) {
    initError = e;
    print('Firebase initialization error: $e');
  }

  if (!firebaseOk) {
    runApp(ErrorApp(message: initError?.toString() ?? 'Unknown Firebase init error'));
    return;
  }

  runApp(const StafflyApp());
}

class ErrorApp extends StatelessWidget {
  final String message;
  const ErrorApp({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Initialization Error')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              'Firebase failed to initialize:\n\n$message',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}
