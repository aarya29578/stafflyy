import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'core/theme/app_theme.dart';
import 'screens/navigation_handler.dart';
import 'providers/restaurant_state_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase - reads from google-services.json
  bool firebaseOk = false;
  dynamic initError;
  try {
    await Firebase.initializeApp();
    print('🟢 Firebase initialized successfully');

    // Configure Firestore settings
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    print('🟢 Firestore settings configured');

    firebaseOk = true;
  } catch (e) {
    initError = e;
    print('🔴 Firebase initialization error: $e');
  }

  if (!firebaseOk) {
    runApp(ErrorApp(
        message: initError?.toString() ?? 'Unknown Firebase init error'));
    return;
  }

  runApp(const RestaurantApp());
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

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RestaurantStateProvider(),
      child: MaterialApp(
        title: 'Staffly Restaurant',
        theme: AppTheme.lightTheme,
        home: const NavigationHandler(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
