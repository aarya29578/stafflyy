import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:intl_phone_field/intl_phone_field.dart';

import '../../core/theme/app_theme.dart';
import '../../services/restaurant_service.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/google_button.dart';

class LoginScreen extends StatefulWidget {
  final Function(String, {Map<String, dynamic>? data}) onNavigate;

  const LoginScreen({Key? key, required this.onNavigate}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _phoneController;
  String? _completePhone;
  String? _errorMessage;
  bool _isLoading = false;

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

  void _validateAndProceed() async {
    if (_completePhone == null || _completePhone!.isEmpty) {
      setState(() {
        _errorMessage = 'Phone number is required';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    // Full phone with country code from IntlPhoneField (e.g. +91XXXXXXXXXX)
    final fullPhone = _completePhone!;

    // Bypass Firebase phone verification (no billing required).
    // Navigate directly to OTP screen; OTP will be accepted without real SMS.
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      widget.onNavigate('otp', data: {
        'verificationId': null,
        'phone': fullPhone,
      });
    }
  }

  Future<void> _signInWithGoogle() async {
    print('🔵 Google Sign-In button pressed');
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('🔵 Starting Google Sign-In flow...');
      // Initialize GoogleSignIn
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );

      // Disconnect completely to ensure account picker is shown every time
      print('🔵 Disconnecting from Google to force account picker...');
      try {
        await googleSignIn.disconnect();
      } catch (e) {
        print('🔵 No account to disconnect (expected on first run): $e');
      }

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        print('🔴 User canceled Google Sign-In');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      print('🟢 Google user signed in: ${googleUser.email}');

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      print('🟢 Got Google auth tokens');

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('🟢 Created Firebase credential, signing in...');

      // Sign in with Firebase
      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final userId = userCredential.user?.uid;
      print('🟢 Firebase sign-in successful: $userId');

      // Check restaurant registration status
      print('🔵 Checking restaurant registration status...');
      final restaurantStatus = await RestaurantService.checkRestaurantStatus();
      print('🟢 Restaurant status: $restaurantStatus');

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // Navigate based on status
        switch (restaurantStatus) {
          case 'not_registered':
            print('➡️ Navigating to registration');
            widget.onNavigate('registration', data: {
              'phone': '',
            });
            break;
          case 'pending':
            print('➡️ Navigating to waiting screen');
            widget.onNavigate('waiting');
            break;
          case 'approved':
            print('➡️ Navigating to home');
            widget.onNavigate('home');
            break;
          default:
            print('➡️ Default navigation to home');
            widget.onNavigate('home');
        }
      }
    } catch (e, stackTrace) {
      print('🔴 Google Sign-In Error: $e');
      print('🔴 Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Google sign-in failed: ${e.toString()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Back arrow ──
              InkWell(
                onTap: () => widget.onNavigate('onboarding'),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.arrow_back, color: Color(0xFF1A1A2E)),
                ),
              ),
              const SizedBox(height: 16),

              // ── Title ──
              const Text(
                'Welcome Back',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 8),

              // ── Subtitle ──
              Text(
                'Enter your details to continue',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.gray500,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 32),

              // ── Field label ──
              const Text(
                'PHONE NUMBER',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                  letterSpacing: 1.1,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 8),

              // ── Phone input ──
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _errorMessage != null
                        ? AppTheme.warningRed
                        : AppTheme.gray200,
                  ),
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
                    setState(() {
                      if (_errorMessage != null) _errorMessage = null;
                      _completePhone = phone.completeNumber;
                    });
                  },
                  onCountryChanged: (country) {},
                ),
              ),

              // ── Inline error ──
              if (_errorMessage != null) ...[
                const SizedBox(height: 6),
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.warningRed,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // ── Helper text ──
              Text(
                "We'll send you a verification code to confirm your number",
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.gray500,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 24),

              // ── Continue button ──
              PrimaryButton(
                text: 'Continue',
                isLoading: _isLoading,
                onPressed: _validateAndProceed,
              ),
              const SizedBox(height: 20),

              // ── Divider ──
              const OrDivider(),
              const SizedBox(height: 20),

              // ── Google button ──
              GoogleSignInButton(
                isLoading: _isLoading,
                onPressed: _signInWithGoogle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
