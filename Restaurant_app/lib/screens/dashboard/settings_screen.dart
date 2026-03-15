import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const SettingsScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _applicationsNotif = true;
  bool _shiftRemindersNotif = true;
  bool _paymentsNotif = true;
  bool _marketingNotif = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.gray50,
      body: Column(
        children: [
          // Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing_xl,
              vertical: AppTheme.spacing_2xl,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (widget.goBack != null) {
                      widget.goBack!();
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: Colors.transparent),
                    child: Icon(Icons.arrow_back,
                        size: 24, color: AppTheme.darkText),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing_md),
                Text(
                  'Settings',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppTheme.darkText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing_xl,
                vertical: AppTheme.spacing_md,
              ),
              children: [
                // Notifications Section
                _buildSectionTitle('Notifications'),
                _buildSettingsCard([
                  _buildToggleRow('New Applications', _applicationsNotif,
                      (val) {
                    setState(() => _applicationsNotif = val);
                  }),
                  _buildDivider(),
                  _buildToggleRow('Shift Reminders', _shiftRemindersNotif,
                      (val) {
                    setState(() => _shiftRemindersNotif = val);
                  }),
                  _buildDivider(),
                  _buildToggleRow('Payment Updates', _paymentsNotif, (val) {
                    setState(() => _paymentsNotif = val);
                  }),
                  _buildDivider(),
                  _buildToggleRow('Marketing', _marketingNotif, (val) {
                    setState(() => _marketingNotif = val);
                  }, isLast: true),
                ]),
                const SizedBox(height: AppTheme.spacing_xl),
                // Preferences Section
                _buildSectionTitle('Preferences'),
                _buildSettingsCard([
                  _buildPreferenceRow('Language', 'English'),
                  _buildDivider(),
                  _buildPreferenceRow('Dark Mode', 'Off', isLast: true),
                ]),
                const SizedBox(height: AppTheme.spacing_xl),
                // Security & Privacy Section
                _buildSectionTitle('Security & Privacy'),
                _buildSettingsCard([
                  _buildSecurityRow('Change Password'),
                  _buildDivider(),
                  _buildSecurityRow('Privacy Policy', isLast: true),
                ]),
                const SizedBox(height: 64),
                // App Info
                Center(
                  child: Column(
                    children: [
                      Text(
                        'StaffNow v1.0.0',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.gray600,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '© 2024 StaffNow. All rights reserved.',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.gray600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacing_md),
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppTheme.darkText,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.gray200),
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildToggleRow(String label, bool value, Function(bool) onChanged,
      {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacing_md),
      child: Row(
        children: [
          Icon(Icons.notifications, size: 20, color: AppTheme.gray600),
          const SizedBox(width: AppTheme.spacing_md),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.darkText,
                  ),
            ),
          ),
          // Custom toggle switch
          GestureDetector(
            onTap: () => onChanged(!value),
            child: Container(
              width: 48,
              height: 28,
              decoration: BoxDecoration(
                color: value ? AppTheme.primary : AppTheme.gray300,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: Duration(milliseconds: 200),
                    left: value ? 24 : 4,
                    top: 4,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceRow(String label, String value,
      {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacing_md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                label == 'Language' ? Icons.language : Icons.dark_mode,
                size: 20,
                color: AppTheme.gray600,
              ),
              const SizedBox(width: AppTheme.spacing_md),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.darkText,
                    ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.gray600,
                    ),
              ),
              const SizedBox(width: 8),
              // Rotated chevron
              Transform.rotate(
                angle: 0.785, // 45 degrees
                child: Icon(
                  Icons.keyboard_arrow_right,
                  size: 16,
                  color: AppTheme.gray400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityRow(String label, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacing_md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                label == 'Change Password' ? Icons.lock : Icons.shield,
                size: 20,
                color: AppTheme.gray600,
              ),
              const SizedBox(width: AppTheme.spacing_md),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.darkText,
                    ),
              ),
            ],
          ),
          // Rotated chevron
          Transform.rotate(
            angle: 0.785, // 45 degrees
            child: Icon(
              Icons.keyboard_arrow_right,
              size: 16,
              color: AppTheme.gray400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      color: AppTheme.gray100,
      indent: AppTheme.spacing_xl + 20 + AppTheme.spacing_md,
      endIndent: 0,
    );
  }
}
