import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_theme.dart';
import '../../services/restaurant_service.dart';
import 'dart:async';

class ApprovalWaitingScreen extends StatefulWidget {
  final Function(String) onNavigate;

  const ApprovalWaitingScreen({
    Key? key,
    required this.onNavigate,
  }) : super(key: key);

  @override
  State<ApprovalWaitingScreen> createState() => _ApprovalWaitingScreenState();
}

class _ApprovalWaitingScreenState extends State<ApprovalWaitingScreen> {
  StreamSubscription<String>? _statusSubscription;

  @override
  void initState() {
    super.initState();
    _listenForApproval();
  }

  void _listenForApproval() {
    _statusSubscription = RestaurantService.streamRestaurantStatus().listen(
      (status) {
        print('🔔 Restaurant status changed: $status');
        if (status == 'approved' && mounted) {
          print('✅ Restaurant approved! Navigating to home...');
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🎉 Your restaurant has been approved!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          // Navigate to home after a brief delay
          Future.delayed(const Duration(milliseconds: 1500), () {
            if (mounted) {
              widget.onNavigate('home');
            }
          });
        }
      },
      onError: (error) {
        print('❌ Error listening for approval: $error');
      },
    );
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    super.dispose();
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      widget.onNavigate('login');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to logout: ${e.toString()}'),
            backgroundColor: AppTheme.warningRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing_xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Clock Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.access_time,
                  size: 64,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: AppTheme.spacing_3xl),

              // Title
              Text(
                'Waiting for Approval',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacing_lg),

              // Description
              Text(
                'Your restaurant registration has been submitted successfully.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.gray600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacing_md),
              Text(
                'Our team is reviewing your details and will approve your account shortly.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.gray500,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacing_3xl),

              // Info Box
              Container(
                padding: const EdgeInsets.all(AppTheme.spacing_lg),
                decoration: BoxDecoration(
                  color: AppTheme.gray50,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  border: Border.all(color: AppTheme.gray200),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppTheme.primary,
                      size: 24,
                    ),
                    const SizedBox(width: AppTheme.spacing_md),
                    Expanded(
                      child: Text(
                        'You will receive a notification once your account is approved',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.gray600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacing_4xl),

              // Logout Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _handleLogout(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTheme.spacing_lg,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    ),
                    side: const BorderSide(color: AppTheme.gray300),
                  ),
                  child: Text(
                    'Logout',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.darkText,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
