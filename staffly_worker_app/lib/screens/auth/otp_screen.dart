import 'dart:async';
import 'package:flutter/material.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';
import 'package:staffly_worker_app/routes/app_routes.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:staffly_worker_app/providers/auth_provider.dart';

class OTPScreen extends StatefulWidget {
  const OTPScreen({Key? key}) : super(key: key);

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final List<TextEditingController> _otpControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  bool _canResend = false;
  int _resendCountdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _timer?.cancel();
    _canResend = false;
    _resendCountdown = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_resendCountdown > 1) {
          _resendCountdown--;
        } else {
          _canResend = true;
          _resendCountdown = 0;
          timer.cancel();
        }
      });
    });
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
                  onTap: () => Navigator.pop(context),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(Icons.arrow_back, color: AppColors.secondary),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Verify Code',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(height: 4),
                Consumer<AuthProvider>(
                  builder: (context, auth, _) => Row(
                    children: [
                      const Text(
                        'Sent to ',
                        style: TextStyle(fontSize: 14, color: AppColors.subtle),
                      ),
                      Text(
                        auth.pendingPhone ?? 'your number',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    6,
                    (index) => Flexible(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        height: 52,
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: TextField(
                            controller: _otpControllers[index],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            maxLength: 1,
                            decoration: InputDecoration(
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: index == 0
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: index == 0 ? 2 : 1,
                                ),
                              ),
                              filled: true,
                              fillColor: index == 0
                                  ? AppColors.primaryLight.withOpacity(0.2)
                                  : Colors.white,
                            ),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondary,
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty && index < 5) {
                                FocusScope.of(context).nextFocus();
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: _canResend
                              ? 'Resend code? '
                              : 'Resend code in ',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.subtle,
                            fontFamily: 'Inter',
                          ),
                        ),
                        WidgetSpan(
                          child: GestureDetector(
                            onTap: _canResend
                                ? () {
                                    setState(() {
                                      for (var c in _otpControllers) {
                                        c.clear();
                                      }
                                    });
                                    _startResendTimer();
                                  }
                                : null,
                            child: Text(
                              _canResend
                                  ? 'Resend now'
                                  : '00:${_resendCountdown.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _canResend
                                    ? AppColors.primary
                                    : AppColors.secondary,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final otp = _otpControllers.map((c) => c.text).join();
                      // Ensure Firebase initialized before attempting verification
                      if (Firebase.apps.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Firebase not initialized'),
                          ),
                        );
                        return;
                      }

                      // Trigger verification only on user action
                      try {
                        await Provider.of<AuthProvider>(
                          context,
                          listen: false,
                        ).verifyOTP(otp);
                        if (!mounted) return;

                        // Check whether the profile is already completed
                        final user = fb_auth.FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          final doc = await FirebaseFirestore.instance
                              .collection('workers')
                              .doc(user.uid)
                              .get();
                          if (!mounted) return;
                          final profileDone =
                              doc.exists &&
                              doc.data()?['profileCompleted'] == true;
                          if (profileDone) {
                            // Profile done — clear entire stack, go home
                            Navigator.of(context).pushNamedAndRemoveUntil(
                              AppRoutes.home,
                              (route) => false,
                            );
                          } else {
                            // New user — go to profile setup (keep login in stack)
                            Navigator.of(
                              context,
                            ).pushReplacementNamed(AppRoutes.profileSetup);
                          }
                        } else {
                          Navigator.of(
                            context,
                          ).pushReplacementNamed(AppRoutes.profileSetup);
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(e.toString())));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Verify',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
