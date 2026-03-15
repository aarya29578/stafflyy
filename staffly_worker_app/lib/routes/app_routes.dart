import 'package:flutter/material.dart';
import 'package:staffly_worker_app/screens/splash/splash_screen.dart';
import 'package:staffly_worker_app/screens/onboarding/onboarding_screen.dart';
import 'package:staffly_worker_app/screens/auth/login_screen.dart';
import 'package:staffly_worker_app/screens/auth/otp_screen.dart';
import 'package:staffly_worker_app/screens/auth/user_profile_setup_screen.dart'
    show WorkerSetupScreen;
import 'package:staffly_worker_app/screens/main_app/main_app_screen.dart';
import 'package:staffly_worker_app/screens/job_detail/job_detail_screen.dart';
import 'package:staffly_worker_app/screens/shift_running/shift_running_screen.dart';
import 'package:staffly_worker_app/screens/kyc/kyc_screen.dart';
import 'package:staffly_worker_app/screens/training/training_screen.dart';
import 'package:staffly_worker_app/screens/wallet/wallet_screen.dart';
import 'package:staffly_worker_app/screens/settings/settings_screen.dart';
import 'package:staffly_worker_app/screens/notifications/notifications_screen.dart';
import 'package:staffly_worker_app/screens/job_history/job_history_screen.dart';
import 'package:staffly_worker_app/screens/earnings/earnings_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const otp = '/otp';
  static const profileSetup = '/profile-setup';
  static const home = '/home';
  static const jobs = '/jobs';
  static const jobDetail = '/job-detail';
  static const shiftRunning = '/shift-running';
  static const kyc = '/kyc';
  static const training = '/training';
  static const wallet = '/wallet';
  static const settings = '/settings';
  static const profile = '/profile';
  static const notifications = '/notifications';
  static const availability = '/availability';
  static const jobHistory = '/job-history';
  static const earnings = '/earnings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case otp:
        return MaterialPageRoute(builder: (_) => const OTPScreen());
      case profileSetup:
        return MaterialPageRoute(builder: (_) => const WorkerSetupScreen());
      case home:
        return MaterialPageRoute(
          builder: (_) => const MainAppScreen(initialTabIndex: 0),
        );
      case jobs:
        return MaterialPageRoute(
          builder: (_) => const MainAppScreen(initialTabIndex: 1),
        );
      case jobDetail:
        final job = (settings.arguments as Map<String, dynamic>?) ?? {};
        return MaterialPageRoute(builder: (_) => JobDetailScreen(job: job));
      case shiftRunning:
        return MaterialPageRoute(
          builder: (_) =>
              ShiftRunningScreen(shiftId: settings.arguments as String? ?? ''),
        );
      case kyc:
        return MaterialPageRoute(builder: (_) => const KycScreen());
      case AppRoutes.training:
        return MaterialPageRoute(builder: (_) => const TrainingScreen());
      case AppRoutes.wallet:
        return MaterialPageRoute(builder: (_) => const WalletScreen());
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case AppRoutes.profile:
        return MaterialPageRoute(
          builder: (_) => const MainAppScreen(initialTabIndex: 3),
        );
      case AppRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case availability:
        return MaterialPageRoute(
          builder: (_) => const MainAppScreen(initialTabIndex: 2),
        );
      case AppRoutes.jobHistory:
        return MaterialPageRoute(builder: (_) => const JobHistoryScreen());
      case AppRoutes.earnings:
        return MaterialPageRoute(builder: (_) => const EarningsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(body: Center(child: Placeholder())),
        );
    }
  }
}
