import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const NotificationsScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<Map<String, dynamic>> _notifications = [
    {
      'id': 1,
      'type': 'application',
      'title': 'New Application Received',
      'description': 'Sarah Johnson applied for Server - Weekend shift',
      'time': '5 min ago',
      'unread': true,
      'icon': Icons.people,
      'color': Colors.blue,
    },
    {
      'id': 2,
      'type': 'accepted',
      'title': 'Application Accepted',
      'description': 'Maria Santos accepted your shift offer',
      'time': '1 hour ago',
      'unread': true,
      'icon': Icons.check_circle,
      'color': Colors.green,
    },
    {
      'id': 3,
      'type': 'reminder',
      'title': 'Shift Starting Soon',
      'description': 'Kitchen Staff shift starts in 30 minutes',
      'time': '2 hours ago',
      'unread': false,
      'icon': Icons.access_time,
      'color': AppTheme.primary,
    },
    {
      'id': 4,
      'type': 'rejected',
      'title': 'Application Withdrawn',
      'description': 'John Doe withdrew from Bartender position',
      'time': '3 hours ago',
      'unread': false,
      'icon': Icons.cancel,
      'color': Colors.red,
    },
    {
      'id': 5,
      'type': 'application',
      'title': 'Multiple Applications',
      'description': '3 new applications for Chef position',
      'time': '5 hours ago',
      'unread': false,
      'icon': Icons.people,
      'color': Colors.blue,
    },
  ];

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
                  'Notifications',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppTheme.darkText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          // Notifications List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing_xl,
                vertical: AppTheme.spacing_md,
              ),
              children: List.generate(
                _notifications.length,
                (index) => Column(
                  children: [
                    _buildNotificationCard(_notifications[index]),
                    if (index < _notifications.length - 1)
                      const SizedBox(height: AppTheme.spacing_md),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notif) {
    final unread = notif['unread'] as bool;
    final color = notif['color'] as Color;

    return GestureDetector(
      onTap: () {
        if (notif['type'] == 'application') {
          widget.onNavigate('applications');
        }
      },
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacing_md),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: unread ? AppTheme.primary : AppTheme.gray200,
            width: unread ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              ),
              child: Icon(notif['icon'] as IconData, size: 24, color: color),
            ),
            const SizedBox(width: AppTheme.spacing_md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif['title'] as String,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.darkText,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                      if (unread)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif['description'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.gray600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif['time'] as String,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppTheme.gray400,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
