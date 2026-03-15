import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'auth/splash_screen.dart';
import 'auth/onboarding_screen.dart';
import 'auth/login_screen.dart';
import 'auth/otp_screen.dart';
import 'auth/logout_screen.dart';
import 'auth/restaurant_registration_screen.dart';
import 'auth/approval_waiting_screen.dart';
import 'dashboard/home_screen.dart';
import 'dashboard/notifications_screen.dart';
import 'dashboard/favorites_screen.dart';
import 'dashboard/profile_screen.dart';
import 'dashboard/settings_screen.dart';
import 'jobs/post_shifts_screen.dart';
import 'jobs/applications_screen.dart';
import 'shifts/active_shifts_screen.dart';
import 'workers/worker_profile_screen.dart';
import 'messaging/chat_screen.dart';
import 'messaging/messages_list_screen.dart';
import 'map/map_screen.dart';
import 'payments/payment_release_screen.dart';
import 'payments/payment_history_screen.dart';
import 'analytics/analytics_screen.dart';
import 'profile/kyc_screen.dart';
import 'profile/branch_management_screen.dart';
import 'profile/branch_edit_screen.dart';
import 'profile/edit_profile_screen.dart';
import 'workers/nearby_workers_screen.dart';

class NavigationHandler extends StatefulWidget {
  const NavigationHandler({Key? key}) : super(key: key);

  @override
  State<NavigationHandler> createState() => _NavigationHandlerState();
}

class _NavigationHandlerState extends State<NavigationHandler> {
  late String _currentScreen = 'splash';
  late List<String> _navigationStack = ['splash'];
  Map<String, dynamic>? _navigationData;

  void _navigateTo(String screenName, {Map<String, dynamic>? data}) {
    setState(() {
      _navigationStack.add(_currentScreen);
      _currentScreen = screenName;
      _navigationData = data;
    });
  }

  void _goBack() {
    if (_navigationStack.isNotEmpty) {
      setState(() {
        final previous = _navigationStack.removeLast();
        _currentScreen = previous;
      });
    } else {
      setState(() {
        _currentScreen = 'home';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_navigationStack.isNotEmpty) {
          _goBack();
          return false;
        }
        // No more history — close the app via SystemNavigator
        // so Flutter's Navigator never tries to pop its only route.
        SystemNavigator.pop();
        return false;
      },
      child: _buildCurrentScreen(),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_currentScreen) {
      case 'splash':
        return SplashScreen(onNavigate: _navigateTo);
      case 'onboarding':
        return OnboardingScreen(onNavigate: _navigateTo);
      case 'login':
        return LoginScreen(onNavigate: _navigateTo);
      case 'otp':
        return OTPScreen(
          onNavigate: _navigateTo,
          verificationId: _navigationData?['verificationId'],
          phoneNumber: _navigationData?['phone'],
        );
      case 'registration':
        return RestaurantRegistrationScreen(
          phoneNumber: _navigationData?['phone'] ?? '',
          onNavigate: _navigateTo,
        );
      case 'waiting':
        return ApprovalWaitingScreen(onNavigate: _navigateTo);
      case 'home':
        return HomeScreen(onNavigate: _navigateTo);
      case 'notifications':
        return NotificationsScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'favorites':
        return FavoritesScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'post-shift':
      case 'post-shifts':
        return PostShiftsScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'applications':
        return ApplicationsScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'worker-profile':
        return WorkerProfileScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'messages':
        return MessagesListScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'chat':
        return ChatScreen(
          onNavigate: _navigateTo,
          goBack: _goBack,
          conversationId: _navigationData?['conversationId'],
          workerName: _navigationData?['workerName'] ?? 'Worker',
          workerAvatar: _navigationData?['workerAvatar'] ?? 'W',
        );
      case 'active-shifts':
        return ActiveShiftsScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'map':
        // CHANGED: Use the real functional NearbyWorkersScreen instead of the old placeholder MapScreen
        return NearbyWorkersScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'nearby-workers':
        return NearbyWorkersScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'payment-release':
        return PaymentReleaseScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'payment-history':
        return PaymentHistoryScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'analytics':
        return AnalyticsScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'profile':
        return ProfileScreen(onNavigate: _navigateTo);
      case 'edit-profile':
        return EditProfileScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'kyc':
        return KYCScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'settings':
        return SettingsScreen(onNavigate: _navigateTo, goBack: _goBack);
      case 'branch-management':
        return BranchManagementScreen(onNavigate: _navigateTo, goBack: _goBack);
      case String s when s.startsWith('branch-edit'):
        // Extract branch ID from query string
        final branchId = s.contains('?id=') ? s.split('?id=')[1] : null;

        return BranchEditScreen(
          onNavigate: _navigateTo,
          goBack: _goBack,
          branchId: branchId,
        );
      case 'logout':
        return LogoutScreen(onNavigate: _navigateTo, goBack: _goBack);
      default:
        return SplashScreen(onNavigate: _navigateTo);
    }
  }
}
