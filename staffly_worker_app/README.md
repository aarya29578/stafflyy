# Staffly Worker Mobile App

A production-ready Flutter application for restaurant workers to find shifts, manage their availability, and track earnings.

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── app.dart                     # Root widget with providers
├── firebase_options.dart        # Firebase configuration
├── theme/
│   └── app_theme.dart          # Colors, typography, theme
├── routes/
│   └── app_routes.dart         # Navigation routes
├── services/
│   ├── auth_service.dart       # Firebase Auth integration
│   ├── firestore_service.dart  # Firestore data management
│   ├── storage_service.dart    # Firebase Storage
│   ├── notification_service.dart # FCM push notifications
│   └── shift_service.dart      # Shift-specific operations
├── providers/
│   ├── auth_provider.dart      # Authentication state
│   ├── job_provider.dart       # Jobs feed state
│   ├── shift_provider.dart     # Shift management state
│   └── wallet_provider.dart    # Wallet/earnings state
├── screens/
│   ├── splash/
│   ├── onboarding/
│   ├── auth/
│   ├── home/
│   ├── jobs/
│   ├── job_detail/
│   ├── shift_running/
│   ├── availability/
│   ├── profile/
│   ├── kyc/
│   ├── training/
│   ├── wallet/
│   ├── settings/
│   └── notifications/
├── widgets/
│   └── (Custom reusable widgets)
├── models/
│   ├── worker.dart
│   ├── job.dart
│   ├── job_application.dart
│   ├── shift.dart
│   └── wallet.dart
└── constants/
    └── app_constants.dart
```

## Tech Stack

- **Flutter**: Cross-platform mobile UI framework
- **Firebase**: Backend services (Auth, Firestore, Storage, FCM)
- **Provider**: State management
- **Pinput**: OTP input widget
- **Image Picker**: Photo selection
- **Intl**: Internationalization

## Features Implemented

### Authentication
- ✅ Phone OTP login
- ✅ Google Sign-In
- ✅ Session persistence
- ✅ Profile creation

### Core Features
- ✅ Home dashboard with earnings display
- ✅ Jobs feed (from Firestore)
- ✅ Job detail view
- ✅ Availability planner
- ✅ Profile management
- ✅ Wallet/payout management
- ✅ KYC verification
- ✅ Training/learning modules
- ✅ Push notifications (FCM)
- ✅ Settings

### Backend Integration
- ✅ Firestore Collections (workers, jobs, applications, shifts, wallet, availability)
- ✅ Firebase Storage (profile pictures, KYC documents, selfies)
- ✅ Real-time data streaming
- ✅ Cloud Functions (optional for complex logic)

## Setup Instructions

### Prerequisites
- Flutter SDK (latest stable)
- Dart SDK
- Firebase project account
- Google Sign-In credentials

### 1. Firebase Setup

1. **Create Firebase Project**
   - Go to [Firebase Console](https://console.firebase.google.com)
   - Create a new project named "Staffly"

2. **Enable Authentication**
   - Enable Phone Number authentication
   - Enable Google authentication
   - Add SHA-1 certificate fingerprint for Android

3. **Create Firestore Database**
   - Start in production mode
   - Create collections: workers, jobs, applications, shifts, availability, wallet, notifications

4. **Setup Firebase Storage**
   - Enable Firebase Storage
   - Set appropriate security rules

5. **Setup Cloud Messaging**
   - Enable Firebase Cloud Messaging
   - Get server key for push notifications

### 2. Install Dependencies

```bash
cd staffly_worker_app
flutter pub get
```

### 3. Configure Firebase

Update firebase_options.dart with your Firebase project credentials.

### 4. Run the App

```bash
flutter run
```

## Color Palette

- Primary: #BF5700
- Primary Light: #FFF0E3
- Secondary: #111111
- Subtle: #6B7280
- Border: #E5E7EB
- Success: #16A34A
- Warning: #F59E0B
- Error: #DC2626

## Development Status

- ✅ Project structure set up
- ✅ Firebase services implemented
- ✅ Provider state management
- ✅ Theme and styling
- ✅ Authentication screens
- ✅ Routing system
- 🔄 Remaining screens (to be implemented)
- 🔄 Full UI implementation
- 🔄 Integration testing
