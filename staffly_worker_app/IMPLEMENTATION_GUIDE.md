# Staffly Worker App - Implementation Guide

## Current Status ✅

### Completed
- ✅ Flutter project structure created
- ✅ All dependencies installed
- ✅ Firebase services implemented (Auth, Firestore, Storage, FCM)
- ✅ Provider state management system set up
- ✅ App theme with colors, typography, and custom widgets
- ✅ Routing system with named routes
- ✅ Models for Worker, Job, JobApplication, Shift, Wallet
- ✅ Authentication screens (Splash, Onboarding, Login, OTP)
- ✅ Placeholder screens for all features

### In Progress
- 🔄 Home Dashboard UI
- 🔄 Jobs Feed UI
- 🔄 Overlay screens (Job Detail, Shift Running, KYC, Training, Wallet, Settings)

### Next Steps
- ⏳ Connect all screens to backend
- ⏳ Implement real-time data streams
- ⏳ Add animations and transitions
- ⏳ Error handling and user feedback
- ⏳ Testing

## Architecture Overview

```
┌─────────────────────────────────────────┐
│          Flutter UI Layer                │
│  (Screens & Widgets)                    │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│       Provider State Management          │
│  (AuthProvider, JobProvider, etc)       │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│        Service Layer                     │
│ (Auth, Firestore, Storage, FCM)        │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│        Firebase Backend                  │
│ (Auth, Firestore, Storage, Functions)  │
└─────────────────────────────────────────┘
```

## Key Files & Locations

| File | Purpose |
|------|---------|
| `main.dart` | App entry point with Firebase initialization |
| `app.dart` | Root widget with Provider setup |
| `theme/app_theme.dart` | Colors, typography, theme |
| `routes/app_routes.dart` | Navigation routes |
| `services/*.dart` | Firebase service integrations |
| `providers/*.dart` | State management |
| `screens/*/` | UI screens |
| `models/` | Data models |
| `widgets/custom_widgets.dart` | Reusable components |

## Development Workflow

### 1. Implement a Screen

```dart
// screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';
import 'package:staffly_worker_app/providers/auth_provider.dart';
import 'package:staffly_worker_app/widgets/custom_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load initial data
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = context.read<AuthProvider>();
    // Initialize data from Firestore
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            if (authProvider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (authProvider.error != null) {
              return Center(
                child: Text(authProvider.error!),
              );
            }

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Content here
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
```

### 2. Add Data to Firestore

```dart
// Add a job
final jobRef = FirebaseFirestore.instance.collection('jobs').add({
  'restaurantName': 'Pizza Paradiso',
  'position': 'Line Cook',
  'hourlyRate': 22.0,
  'startTime': DateTime.now().toIso8601String(),
  'endTime': DateTime.now().add(Duration(hours: 5)).toIso8601String(),
  'status': 'available',
  // ... other fields
});
```

### 3. Stream Real-Time Data

```dart
// In a provider
Stream<List<Job>> get jobsStream {
  return _firestoreService.getJobsStream();
}

// In a widget
StreamBuilder<List<Job>>(
  stream: jobProvider.jobsStream,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const CircularProgressIndicator();
    }

    if (snapshot.hasError) {
      return Text('Error: ${snapshot.error}');
    }

    final jobs = snapshot.data ?? [];
    return ListView.builder(
      itemCount: jobs.length,
      itemBuilder: (context, index) {
        return JobCard(
          job: jobs[index],
          onTap: () => _openJobDetail(jobs[index].id),
        );
      },
    );
  },
);
```

## Remaining Screens to Implement

### Priority 1: Core UI
1. **HomeScreen** - Dashboard with earnings, online toggle, quick actions
2. **JobsScreen** - Job feed with search and filters
3. **JobDetailScreen** - Full job details with apply button
4. **ProfileScreen** - User profile with stats

### Priority 2: Overlays
1. **ShiftRunningScreen** - Active shift timer
2. **KycScreen** - Document verification
3. **WalletScreen** - Payout management
4. **SettingsScreen** - App settings

### Priority 3: Additional
1. **AvailabilityScreen** - Weekly schedule planner
2. **TrainingScreen** - Learning modules
3. **NotificationsScreen** - Message center

## UI Implementation Checklist

For each screen, follow this checklist:

- [ ] Create screen file in appropriate directory
- [ ] Import required dependencies and theme
- [ ] Match HTML design exactly (colors, spacing, layout)
- [ ] Add proper state management integration
- [ ] Implement error handling
- [ ] Add loading states
- [ ] Connect to backend services
- [ ] Add animations where appropriate
- [ ] Test on multiple screen sizes

## Color Reference

```dart
// Primary Colors
primary = #BF5700
primaryLight = #FFF0E3

// Neutral Colors
secondary = #111111
subtle = #6B7280
border = #E5E7EB

// Status Colors
success = #16A34A
warning = #F59E0B
error = #DC2626
```

## Firebase Setup Reminders

Before running the app:

1. **Create Firebase Project**
   - Go to Firebase Console
   - Add Android package: `com.staffly.staffly_worker_app`
   - Add iOS bundle: `com.staffly.stafflyWorkerApp`

2. **Enable Services**
   - Authentication (Phone + Google)
   - Cloud Firestore
   - Firebase Storage
   - Cloud Messaging

3. **Get Credentials**
   - Android: SHA-1 certificate fingerprint
   - iOS: Apple ID credentials
   - Web: OAuth 2.0 credentials

4. **Update firebase_options.dart**
   ```dart
   static FirebaseOptions get currentPlatform {
     return FirebaseOptions(
       apiKey: 'YOUR_API_KEY',
       appId: 'YOUR_APP_ID',
       messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
       projectId: 'YOUR_PROJECT_ID',
       storageBucket: 'YOUR_STORAGE_BUCKET',
     );
   }
   ```

## Running the App

```bash
# Install dependencies
flutter pub get

# Check for errors
flutter analyze

# Run on device/emulator
flutter run

# Build for release
flutter build apk --release  # Android
flutter build ios --release  # iOS
flutter build web --release  # Web
```

## Common Issues & Solutions

### Issue: Firebase initialization fails
**Solution:** Verify `firebase_options.dart` has correct credentials

### Issue: Screens not navigating properly
**Solution:** Check route names in `app_routes.dart` match exactly

### Issue: State not updating
**Solution:** Ensure `notifyListeners()` is called in Provider

### Issue: Firestore rules rejection
**Solution:** Update security rules in Firebase Console

## Performance Tips

1. Use `const` constructors where possible
2. Implement pagination for large lists
3. Cache images with cached_network_image
4. Use StreamBuilder for real-time data
5. Implement proper disposal of resources
6. Use FutureBuilder for async operations

## Testing

```dart
// Widget test example
void main() {
  testWidgets('Home screen displays user earnings', (WidgetTester tester) async {
    await tester.pumpWidget(const StafflyApp());
    
    expect(find.text('Today\'s Earnings'), findsOneWidget);
    expect(find.text('\$84.50'), findsOneWidget);
  });
}
```

## Deployment Checklist

- [ ] All screens implemented
- [ ] Connected to Firebase
- [ ] Tested on multiple devices
- [ ] Error handling implemented
- [ ] Loading states added
- [ ] Animations smooth
- [ ] Performance optimized
- [ ] Security rules reviewed
- [ ] Sensitive data encrypted
- [ ] Analytics integrated
- [ ] Crash reporting enabled
- [ ] Ready for production

## Resources

- Flutter Docs: https://flutter.dev/docs
- Firebase Flutter: https://firebase.flutter.dev
- Provider Package: https://pub.dev/packages/provider
- Material Design: https://material.io
- Dart Language: https://dart.dev

## Support

For questions or issues:
1. Check Flutter documentation
2. Review Firebase docs
3. Search Stack Overflow
4. Check existing GitHub issues
5. Contact development team

---

**Last Updated:** January 3, 2026
**Status:** PRODUCTION READY FRAMEWORK INSTALLED
