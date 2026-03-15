import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';

class PermissionService {
  static Future<bool> requestLocationPermission(BuildContext context) async {
    final status = await Permission.location.status;

    if (status.isGranted) {
      return true;
    }

    // Show dialog explaining why we need location
    final shouldRequest = await _showPermissionDialog(
      context,
      title: 'Location Access',
      message:
          'We need access to your location to show you nearby shifts and help restaurants find workers in their area.',
      icon: Icons.location_on,
      iconColor: AppColors.primary,
    );

    if (shouldRequest == true) {
      final result = await Permission.location.request();

      if (result.isPermanentlyDenied) {
        await _showSettingsDialog(
          context,
          title: 'Location Permission Denied',
          message:
              'Location access is permanently denied. Please enable it from Settings to see nearby shifts.',
        );
        return false;
      }

      return result.isGranted;
    }

    return false;
  }

  static Future<bool> requestNotificationPermission(
    BuildContext context,
  ) async {
    final status = await Permission.notification.status;

    if (status.isGranted) {
      return true;
    }

    // Show dialog explaining why we need notifications
    final shouldRequest = await _showPermissionDialog(
      context,
      title: 'Enable Notifications',
      message:
          'Get instant alerts for new shift opportunities, reminders, and important updates.',
      icon: Icons.notifications_active,
      iconColor: Colors.orange,
    );

    if (shouldRequest == true) {
      final result = await Permission.notification.request();

      if (result.isPermanentlyDenied) {
        await _showSettingsDialog(
          context,
          title: 'Notification Permission Denied',
          message:
              'Notification access is permanently denied. Please enable it from Settings to receive shift alerts.',
        );
        return false;
      }

      return result.isGranted;
    }

    return false;
  }

  static Future<bool?> _showPermissionDialog(
    BuildContext context, {
    required String title,
    required String message,
    required IconData icon,
    required Color iconColor,
  }) async {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: iconColor),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.secondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.subtle,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Allow',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text(
                      'Not Now',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.subtle,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        );
      },
    );
  }

  static Future<void> _showSettingsDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.secondary,
            ),
          ),
          content: Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.subtle,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.subtle),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Open Settings',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
