# Restaurant Staffing App - Flutter UI Quick Start Guide

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0 or higher
- Android SDK or Xcode (for iOS)
- A device or emulator

### Installation

```bash
# Navigate to project
cd d:\STAFFLY-APP\Restaurant_app

# Get dependencies
flutter pub get

# Run on connected device/emulator
flutter run
```

## 📱 Screen Navigation

### Entry Point
The app starts with **SplashScreen** that auto-navigates to **OnboardingScreen** after 3 seconds.

### Screen Map
```
Splash (3s) → Onboarding → Permissions → Login → OTP → Home (Dashboard)
                                                        ↓
                                                   Bottom Nav:
                                                   - Home (available jobs)
                                                   - Map (location view)
                                                   - Favorites (saved restaurants)
                                                   - Messages (chat)
                                                   - Profile (user info)
```

### Access All Screens
Edit `lib/screens/navigation_handler.dart` and change the initial screen:
```dart
String _currentScreen = 'splash';  // Change this to any screen name
```

Available screen names:
- Authentication: `splash`, `onboarding`, `permissions`, `login`, `otp`
- Dashboard: `home`, `notifications`, `favorites`, `profile`, `settings`
- Jobs: `post-shifts`, `applications`, `active-shifts`
- Other: `worker-profile`, `chat`, `map`, `payment-release`, `payment-history`, `analytics`, `kyc`

## 🎨 Design System

### Colors
All colors are defined in `lib/core/theme/app_theme.dart`:
```dart
const Color primary = Color(0xFFBF5700);        // Orange
const Color darkText = Color(0xFF2D2D2D);       // Dark gray
const Color lightGray = Color(0xFFF3F3F3);      // Light background
const Color borderColor = Color(0xFFE5E5E5);    // Borders
const Color textGray = Color(0xFF6B7280);       // Secondary text
const Color successGreen = Color(0xFF10B981);   // Success
const Color warningRed = Color(0xFFEF4444);     // Warning/Error
```

### Fonts
- Font Family: **Outfit** (Google Fonts)
- Weights: 400 (Regular), 600 (SemiBold), 700 (Bold)
- Applied globally via `RestaurantApp` MaterialApp

### Common Styling
- **Border Radius**: 16px (cards), 12px (inputs), 8px (tags)
- **Shadows**: 8px blur for elevated elements
- **Padding**: 16px (screens), 12px (cards)
- **Gap Between Elements**: 12-16px

## 🔧 Common Tasks

### Add a New Screen

1. Create file: `lib/screens/category/new_screen.dart`
2. Create StatefulWidget:
```dart
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class NewScreen extends StatefulWidget {
  final Function(String) onNavigate;
  const NewScreen({Key? key, required this.onNavigate}) : super(key: key);

  @override
  State<NewScreen> createState() => _NewScreenState();
}

class _NewScreenState extends State<NewScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen Name'),
        leading: IconButton(
          icon: const Icon(ArrowLeft, color: AppTheme.darkText),
          onPressed: () => widget.onNavigate('home'),  // Navigate back
        ),
      ),
      body: // Your content here
    );
  }
}
```

3. Add to `navigation_handler.dart`:
   - Import the screen
   - Add case in `_buildCurrentScreen()`

### Navigate Between Screens
Every screen receives `onNavigate` callback:
```dart
// Navigate to new screen
widget.onNavigate('screen-name');

// Example:
widget.onNavigate('profile');  // Go to profile
widget.onNavigate('home');     // Go to home
```

### Change Theme Colors
Edit `lib/core/theme/app_theme.dart` and update color constants.
All screens automatically update due to `Theme.of(context)`.

### Add Form Validation
Use `TextEditingController` and `String? _errorMessage`:
```dart
late TextEditingController _controller;

void _validate() {
  if (_controller.text.isEmpty) {
    setState(() => _errorMessage = 'This field is required');
  } else {
    setState(() => _errorMessage = null);
    // Proceed with form submission
  }
}
```

### Display Errors
```dart
if (_errorMessage != null)
  Text(
    _errorMessage!,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: AppTheme.warningRed,
    ),
  ),
```

## 📊 Sample Data

All screens use hardcoded sample data. Examples:

**Jobs List** (HomeScreen):
```dart
final List<Map<String, dynamic>> _jobs = [
  {
    'title': 'Line Cook',
    'restaurant': 'The Italian Place',
    'time': 'Today 5:00 PM - 11:00 PM',
    'pay': '\$18/hr',
    'location': '2.5 km away',
  },
  // ...
];
```

To use real data:
1. Replace `_jobs` list with API response
2. Update list.map() to populate UI from real data

## 🐛 Common Issues & Fixes

### Icons not showing?
Icons in lucide_flutter may have different names. Check available icons:
```bash
flutter pub search lucide_flutter
```

Or consult: https://lucide.dev

### Text overflow?
Wrap text with `Expanded` or set `overflow: TextOverflow.ellipsis`:
```dart
Text(
  'Long text',
  overflow: TextOverflow.ellipsis,
  maxLines: 1,
)
```

### Build fails?
Run:
```bash
flutter clean
flutter pub get
flutter run
```

### Keyboard doesn't dismiss?
Add to button/action:
```dart
FocusScope.of(context).unfocus();
```

## 📈 Performance Tips

1. **Use `const` constructors** when possible
2. **Use `RepaintBoundary`** for complex widgets
3. **Avoid rebuilding entire screen** - use `StatefulWidget` locally
4. **Use `.toList()`** carefully in `List.generate()`
5. **Preload fonts** in `pubspec.yaml` (already done)

## 🔐 Security Notes

⚠️ **Current State**: This is UI-only with static data
⚠️ **Before Production**:
- Add backend API validation
- Implement real authentication
- Secure sensitive data
- Use HTTPS for all API calls
- Never hardcode credentials

## 📦 Dependencies

Current dependencies in `pubspec.yaml`:
- `flutter` - Flutter SDK
- `cupertino_icons` - iOS-style icons
- `google_fonts` - Outfit font (Outfit-Regular, Outfit-SemiBold, Outfit-Bold)
- `lucide_flutter` - 460+ icons

To add more:
```bash
flutter pub add package_name
```

## 🧪 Testing

Build for different platforms:

```bash
# Android
flutter run

# iOS
flutter run -d ios

# Web
flutter run -d web

# Android Release
flutter build apk --release

# iOS Release
flutter build ios --release

# Web Release
flutter build web --release
```

## 📚 Learning Resources

- **Flutter Docs**: https://flutter.dev/docs
- **Dart Docs**: https://dart.dev/docs
- **Material Design 3**: https://m3.material.io
- **Lucide Icons**: https://lucide.dev

## 🤝 Support

For issues or questions:
1. Check Flutter documentation
2. Review screen implementation examples in the app
3. Check `FLUTTER_APP_IMPLEMENTATION.md` for architecture details

## ✅ Checklist Before Production

- [ ] Backend API integrated
- [ ] Authentication implemented
- [ ] Error handling added
- [ ] Loading states shown
- [ ] Offline capability added (if needed)
- [ ] Localization implemented
- [ ] Analytics integrated
- [ ] Crash reporting enabled
- [ ] Performance tested
- [ ] Accessibility reviewed
- [ ] Unit tests written
- [ ] Integration tests written
- [ ] App signed for release
- [ ] Store listings prepared

---

**Last Updated**: [Date]
**Version**: 1.0.0
**Status**: Ready for Development & Backend Integration
