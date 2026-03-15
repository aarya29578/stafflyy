import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_theme.dart';
import '../../services/restaurant_service.dart';

class OTPScreen extends StatefulWidget {
  final Function(String, {Map<String, dynamic>? data}) onNavigate;
  final String? verificationId;
  final String? phoneNumber;

  const OTPScreen({
    Key? key,
    required this.onNavigate,
    this.verificationId,
    this.phoneNumber,
  }) : super(key: key);

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  late List<TextEditingController> _controllers;
  String? _errorMessage;
  bool _canResend = false;
  int _resendCountdown = 60;
  Timer? _timer;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(6, (_) => TextEditingController());
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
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

  void _verifyOTP() async {
    final otp = _controllers.map((c) => c.text).join();

    if (otp.length != 6) {
      setState(() {
        _errorMessage = 'Please enter all 6 digits';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
    });

    // Mock mode: no real verificationId — accept any 6-digit OTP,
    // sign in anonymously so Firebase currentUser is set, then save phone.
    if (widget.verificationId == null) {
      setState(() => _isLoading = true);
      try {
        // Sign in anonymously so RestaurantService can use currentUser.uid
        await FirebaseAuth.instance.signInAnonymously();

        final status = await RestaurantService.checkRestaurantStatus();

        if (!mounted) return;
        setState(() => _isLoading = false);

        switch (status) {
          case 'not_registered':
            widget.onNavigate('registration', data: {
              'phone': widget.phoneNumber ?? '',
            });
            break;
          case 'pending':
            widget.onNavigate('waiting');
            break;
          case 'approved':
            widget.onNavigate('home');
            break;
          default:
            widget.onNavigate('home');
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'An error occurred: ${e.toString()}';
          });
        }
      }
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Create credential with OTP
      final credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId!,
        smsCode: otp,
      );

      // Sign in with credential
      await FirebaseAuth.instance.signInWithCredential(credential);

      // Check restaurant registration status
      final status = await RestaurantService.checkRestaurantStatus();

      if (!mounted) return;
      setState(() => _isLoading = false);

      switch (status) {
        case 'not_registered':
          widget.onNavigate('registration', data: {
            'phone': widget.phoneNumber ?? '',
          });
          break;
        case 'pending':
          widget.onNavigate('waiting');
          break;
        case 'approved':
          widget.onNavigate('home');
          break;
        default:
          widget.onNavigate('home');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (e.code == 'invalid-verification-code') {
            _errorMessage = 'Invalid OTP code. Please try again.';
          } else {
            _errorMessage = 'Verification failed: ${e.message}';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'An error occurred: ${e.toString()}';
        });
      }
    }
  }

  void _resendOTP() {
    if (_canResend) {
      setState(() {
        for (var controller in _controllers) {
          controller.clear();
        }
      });
      _startResendTimer();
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
                // Back arrow
                InkWell(
                  onTap: () => widget.onNavigate('login'),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.arrow_back, color: Color(0xFF1A1A2E)),
                  ),
                ),
                const SizedBox(height: 16),
                // Title
                const Text(
                  'Verify Code',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 4),
                // Subtitle — show phone number if available
                Row(
                  children: [
                    const Text(
                      'Sent to ',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.gray500,
                        fontFamily: 'Inter',
                      ),
                    ),
                    Text(
                      widget.phoneNumber ?? 'your phone',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                // OTP input boxes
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
                            controller: _controllers[index],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            maxLength: 1,
                            decoration: InputDecoration(
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: _errorMessage != null
                                      ? AppTheme.warningRed
                                      : AppTheme.borderColor,
                                  width: 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppTheme.primary,
                                  width: 2,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: _errorMessage != null
                                      ? AppTheme.warningRed
                                      : AppTheme.borderColor,
                                  width: 1,
                                ),
                              ),
                              filled: true,
                              fillColor: AppTheme.gray50,
                            ),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty && index < 5) {
                                FocusScope.of(context).nextFocus();
                              }
                              if (_errorMessage != null) {
                                setState(() {
                                  _errorMessage = null;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.warningRed,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                // Resend row
                Center(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Resend code in ',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.gray500,
                            fontFamily: 'Inter',
                          ),
                        ),
                        TextSpan(
                          text: _canResend
                              ? 'Resend now'
                              : '00:${_resendCountdown.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _canResend
                                ? AppTheme.primary
                                : const Color(0xFF1A1A2E),
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Verify button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _verifyOTP,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A2E),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Verify',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'Inter',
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
