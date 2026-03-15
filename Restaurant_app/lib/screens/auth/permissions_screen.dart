import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class PermissionsScreen extends StatefulWidget {
  final Function(String) onNavigate;

  const PermissionsScreen({Key? key, required this.onNavigate})
      : super(key: key);

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  late List<Map<String, dynamic>> _permissions;

  @override
  void initState() {
    super.initState();
    _permissions = [
      {
        'icon': Icons.location_on,
        'iconBg': const Color(0xFFFFF4ED), // bg-[#FFF4ED]
        'title': 'Location Access',
        'description': 'Find nearby workers and track shift locations',
        'granted': false,
      },
      {
        'icon': Icons.notifications,
        'iconBg': const Color(0xFFFFF4ED), // bg-[#FFF4ED]
        'title': 'Notifications',
        'description': 'Get alerts for shift applications and updates',
        'granted': false,
      },
    ];
  }

  void _grantPermission(int index) {
    setState(() {
      _permissions[index]['granted'] = true;
    });
  }

  void _continueWithPermissions() {
    widget.onNavigate('login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacing_xl, // p-6 = 24px
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                          height: AppTheme.spacing_xl), // Add top padding
                      // Title
                      Text(
                        'Enable Permissions',
                        style:
                            Theme.of(context).textTheme.displaySmall?.copyWith(
                                  fontSize: 24, // text-2xl
                                ),
                      ),
                      const SizedBox(height: AppTheme.spacing_md), // mb-2
                      // Subtitle
                      Text(
                        'We need a few permissions to provide the best experience',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.gray500,
                            ),
                      ),
                      const SizedBox(height: AppTheme.spacing_3xl), // mb-12
                      // Permission Cards
                      Column(
                        children: List.generate(
                          _permissions.length,
                          (index) => _buildPermissionCard(index),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Continue Button
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacing_xl), // p-6
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _continueWithPermissions,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTheme.spacing_lg, // py-4
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionCard(int index) {
    final permission = _permissions[index];
    final granted = permission['granted'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing_md), // mb-4 = 16px
      padding: const EdgeInsets.all(AppTheme.spacing_xl), // p-6 = 24px
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg), // rounded-2xl
        border: Border.all(
          color: AppTheme.gray200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04), // shadow-sm
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Box
          Container(
            width: 48, // w-12
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12), // rounded-xl
              color: permission['iconBg'] as Color,
            ),
            child: Center(
              child: Icon(
                permission['icon'] as IconData,
                size: 24, // w-6 h-6
                color: AppTheme.primary, // text-[#BF5700]
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacing_lg), // gap-4
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  permission['title'] as String,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.darkText,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppTheme.spacing_sm), // mb-1
                // Description
                Text(
                  permission['description'] as String,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.gray500,
                      ),
                ),
                const SizedBox(height: AppTheme.spacing_md), // mb-3
                // Status or Enable Button
                if (granted)
                  Row(
                    children: [
                      Icon(
                        Icons.check,
                        size: 20,
                        color: AppTheme.successGreen,
                      ),
                      const SizedBox(width: AppTheme.spacing_sm),
                      Text(
                        'Granted',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.successGreen,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  )
                else
                  GestureDetector(
                    onTap: () => _grantPermission(index),
                    child: Text(
                      'Enable',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
