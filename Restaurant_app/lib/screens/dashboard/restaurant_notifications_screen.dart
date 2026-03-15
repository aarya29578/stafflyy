import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/restaurant_state_provider.dart';

class RestaurantNotificationsScreen extends StatelessWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const RestaurantNotificationsScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  IconData _getNotificationIcon(RestaurantNotificationType type) {
    switch (type) {
      case RestaurantNotificationType.workerApplied:
        return Icons.person_add;
      case RestaurantNotificationType.workerAccepted:
        return Icons.check_circle;
      case RestaurantNotificationType.workerArrived:
        return Icons.location_on;
      case RestaurantNotificationType.workerCancelled:
        return Icons.cancel;
      case RestaurantNotificationType.jobCompleted:
        return Icons.check_circle_outline;
      case RestaurantNotificationType.payment:
        return Icons.account_balance_wallet;
      case RestaurantNotificationType.branchApproval:
        return Icons.store;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(RestaurantNotificationType type) {
    switch (type) {
      case RestaurantNotificationType.workerApplied:
        return Colors.blue;
      case RestaurantNotificationType.workerAccepted:
        return Colors.green;
      case RestaurantNotificationType.workerArrived:
        return Colors.purple;
      case RestaurantNotificationType.workerCancelled:
        return Colors.orange;
      case RestaurantNotificationType.jobCompleted:
        return AppTheme.successGreen;
      case RestaurantNotificationType.payment:
        return AppTheme.primary;
      case RestaurantNotificationType.branchApproval:
        return Colors.green;
      default:
        return AppTheme.textGray;
    }
  }

  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 7) {
      return DateFormat('MMM d').format(timestamp);
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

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
                    if (goBack != null) {
                      goBack!();
                    } else {
                      onNavigate('home');
                    }
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: Colors.transparent),
                    child: const Icon(Icons.arrow_back,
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
                const Spacer(),
                Consumer<RestaurantStateProvider>(
                  builder: (context, restaurantState, child) {
                    return GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Mark all as read?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  restaurantState.markAllNotificationsAsRead();
                                  Navigator.pop(context);
                                },
                                child: const Text('Mark All'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Text(
                        'Mark all read',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Notifications List
          Expanded(
            child: Consumer<RestaurantStateProvider>(
              builder: (context, restaurantState, child) {
                final notifications = restaurantState.notifications;

                if (notifications.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_off_outlined,
                          size: 64,
                          color: AppTheme.gray300,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No notifications yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'We\'ll notify you when something happens',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textGray,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppTheme.spacing_xl),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return GestureDetector(
                      onTap: () {
                        if (!notification.isRead) {
                          restaurantState
                              .markNotificationAsRead(notification.id);
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: notification.isRead
                              ? Colors.white
                              : AppTheme.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: notification.isRead
                                ? AppTheme.borderColor
                                : AppTheme.primary.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color:
                                        _getNotificationColor(notification.type)
                                            .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    _getNotificationIcon(notification.type),
                                    color: _getNotificationColor(
                                        notification.type),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              notification.title,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.darkText,
                                              ),
                                            ),
                                          ),
                                          if (!notification.isRead)
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: AppTheme.primary,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        notification.message,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.darkText,
                                          height: 1.4,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _getTimeAgo(notification.timestamp),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textGray,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    restaurantState.markNotificationAsRead(
                                        notification.id);
                                  },
                                  child: Text(
                                    notification.isRead ? 'Read' : 'Mark read',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textGray,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
