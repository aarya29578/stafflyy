import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';
import 'package:staffly_worker_app/routes/app_routes.dart';
import 'package:staffly_worker_app/providers/auth_provider.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:staffly_worker_app/theme/app_text_styles.dart';
import 'package:staffly_worker_app/widgets/primary_button.dart';
import 'package:staffly_worker_app/widgets/google_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _phoneController;
  String? _completePhone;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  /// Returns true only when workers/{uid} exists AND profileCompleted == true.
  Future<bool> _hasCompletedProfile() async {
    try {
      final user = fb_auth.FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('workers')
            .doc(user.uid)
            .get();
        return doc.exists && doc.data()?['profileCompleted'] == true;
      }
      return false;
    } catch (e) {
      print('Error checking profile: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      SystemNavigator.pop();
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(Icons.arrow_back, color: AppColors.secondary),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Welcome Back', style: AppTextStyles.heading),
                const SizedBox(height: 8),
                const Text(
                  'Enter your details to continue',
                  style: AppTextStyles.subtitle,
                ),
                const SizedBox(height: 32),
                const Text('PHONE NUMBER', style: AppTextStyles.fieldLabel),
                const SizedBox(height: 8),
                // Use IntlPhoneField with default country IN (+91)
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IntlPhoneField(
                    initialCountryCode: 'IN',
                    showCountryFlag: true,
                    showDropdownIcon: true,
                    disableLengthCheck: true,
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                    onChanged: (phone) {
                      // Store complete number in E.164 format
                      _completePhone =
                          phone.completeNumber; // e.g. +919876543210
                    },
                    onCountryChanged: (country) {
                      // Ensure we keep the latest full number when country changes
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "We'll send you a verification code to confirm your number",
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.subtle,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 24),
                Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    return PrimaryButton(
                      text: 'Continue',
                      isLoading: authProvider.isLoading,
                      onPressed: () async {
                        final phoneToSend = _completePhone ?? '';

                        if (phoneToSend.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter a phone number'),
                            ),
                          );
                          return;
                        }

                        print('LoginScreen: sending OTP to $phoneToSend');

                        try {
                          await authProvider.sendPhoneOTP(phoneToSend);
                          if (mounted) {
                            Navigator.of(context).pushNamed(AppRoutes.otp);
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to send OTP: $e')),
                          );
                        }
                      },
                    );
                  },
                ),
                const SizedBox(height: 20),
                const OrDivider(),
                const SizedBox(height: 20),
                Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    return GoogleSignInButton(
                      isLoading: authProvider.isLoading,
                      onPressed: () async {
                        await authProvider.signInWithGoogle();
                        if (authProvider.isAuthenticated && mounted) {
                          // Check if user has already completed their profile
                          final hasProfile = await _hasCompletedProfile();

                          if (mounted) {
                            if (hasProfile) {
                              // User already has a profile, go to home
                              // Clear entire stack so back never returns to onboarding
                              Navigator.of(context).pushNamedAndRemoveUntil(
                                AppRoutes.home,
                                (route) => false,
                              );
                            } else {
                              // First-time user, go to profile setup
                              // Keep stack so back from setup returns to login
                              Navigator.of(
                                context,
                              ).pushReplacementNamed(AppRoutes.profileSetup);
                            }
                          }
                        }
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
