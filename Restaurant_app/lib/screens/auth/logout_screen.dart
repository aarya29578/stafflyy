import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class LogoutScreen extends StatefulWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const LogoutScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<LogoutScreen> createState() => _LogoutScreenState();
}

class _LogoutScreenState extends State<LogoutScreen> {
  void _handleLogout() {
    widget.onNavigate('splash');
  }

  void _handleCancel() {
    if (widget.goBack != null) {
      widget.goBack!();
    } else {
      widget.onNavigate('profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary.withOpacity(0.5),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(AppTheme.spacing_xl),
          padding: const EdgeInsets.all(AppTheme.spacing_xl),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_outlined,
                  color: const Color(0xFFDC2626),
                  size: 32,
                ),
              ),
              const SizedBox(height: AppTheme.spacing_md),

              // Title
              Text(
                'Logout',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.darkText,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: AppTheme.spacing_sm),

              // Message
              Text(
                'Are you sure you want to logout from your account?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.gray600,
                    ),
              ),
              const SizedBox(height: AppTheme.spacing_xl),

              // Logout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                    ),
                  ),
                  onPressed: _handleLogout,
                  child: Text(
                    'Yes, Logout',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacing_md),

              // Cancel Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.gray100,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                    ),
                  ),
                  onPressed: _handleCancel,
                  child: Text(
                    'Cancel',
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
