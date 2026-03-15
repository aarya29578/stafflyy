import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_theme.dart';
import '../../services/shift_service.dart';
import '../../services/messaging_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ApplicationsScreen extends StatefulWidget {
  final Function(String, {Map<String, dynamic>? data}) onNavigate;
  final Function? goBack;

  const ApplicationsScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  final MessagingService _messagingService = MessagingService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.gray50,
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: ShiftService.streamRestaurantApplications(),
        builder: (context, snapshot) {
          final applications = snapshot.data ?? [];

          return Column(
            children: [
              // Header
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing_xl,
                  vertical: AppTheme.spacing_2xl,
                ).copyWith(bottom: AppTheme.spacing_xl),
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
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                        ),
                        child: Icon(Icons.arrow_back,
                            size: 24, color: AppTheme.darkText),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacing_md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Applications',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  color: AppTheme.darkText,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          if (snapshot.connectionState ==
                              ConnectionState.waiting)
                            Text(
                              'Loading...',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppTheme.gray600,
                                  ),
                            )
                          else
                            Text(
                              '${applications.length} ${applications.length == 1 ? 'application' : 'applications'}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppTheme.gray600,
                                  ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Applications List
              if (snapshot.hasError)
                Expanded(
                  child: Center(
                    child: Text('Error: ${snapshot.error}'),
                  ),
                )
              else if (snapshot.connectionState == ConnectionState.waiting)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (applications.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: AppTheme.gray300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No applications yet',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppTheme.gray600,
                                  ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing_xl,
                      vertical: AppTheme.spacing_md,
                    ),
                    children: List.generate(
                      applications.length,
                      (index) => _buildApplicationCard(applications[index]),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildApplicationCard(Map<String, dynamic> app) {
    final workerName = app['workerName'] as String? ?? 'Unknown Worker';
    final workerEmail = app['workerEmail'] as String? ?? '';
    final workerPhone = app['workerPhone'] as String? ?? '';
    final shiftRole = app['shiftRole'] as String? ?? 'Position';

    // Convert Firestore Timestamp to formatted date string
    String shiftDate = '';
    final shiftDateField = app['shiftDate'];
    if (shiftDateField != null) {
      try {
        final dateTime = shiftDateField.toDate();
        shiftDate = '${dateTime.month}/${dateTime.day}/${dateTime.year}';
      } catch (e) {
        shiftDate = '';
      }
    }

    final payRate = app['payRate'] as double? ?? 0.0;

    // Get initials safely - handle short names
    final words = workerName.split(' ').where((w) => w.isNotEmpty).toList();
    final initialsString = words.isNotEmpty
        ? words.map((w) => w[0].toUpperCase()).take(2).join()
        : 'U';
    final initials = initialsString.padRight(2, '?');

    final status = app['status'] as String? ?? 'applied';
    final shiftStatus = app['shiftStatus'] as String? ?? 'open';
    final shiftIsFull = shiftStatus == 'full';
    final appliedAt = app['appliedAt'];

    String appliedTimeStr = 'Recently';
    try {
      if (appliedAt != null) {
        final dateTime = appliedAt.toDate();
        final now = DateTime.now();
        final difference = now.difference(dateTime);

        if (difference.inHours < 1) {
          appliedTimeStr = 'Just now';
        } else if (difference.inHours < 24) {
          appliedTimeStr = '${difference.inHours}h ago';
        } else if (difference.inDays < 7) {
          appliedTimeStr = '${difference.inDays}d ago';
        }
      }
    } catch (e) {
      // Just use default if there's an error parsing the timestamp
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing_md),
      padding: const EdgeInsets.all(AppTheme.spacing_md),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.gray200),
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar + Worker Info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar gradient box
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primary,
                      const Color(0xFFD67635),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacing_md),
              // Info column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workerName,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppTheme.darkText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      status[0].toUpperCase() + status.substring(1),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.gray600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: status == 'accepted'
                            ? Colors.green.withOpacity(0.1)
                            : status == 'rejected'
                                ? Colors.red.withOpacity(0.1)
                                : Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status == 'applied'
                            ? 'Pending Review'
                            : status[0].toUpperCase() + status.substring(1),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: status == 'accepted'
                                  ? Colors.green
                                  : status == 'rejected'
                                      ? Colors.red
                                      : Colors.blue,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing_md),
          // Applied time and shift info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Applied $appliedTimeStr',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.gray500,
                    ),
              ),
              if (shiftDate.isNotEmpty)
                Text(
                  shiftDate,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.gray600,
                        fontWeight: FontWeight.w600,
                      ),
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing_md),
          // Contact info section
          Container(
            padding: const EdgeInsets.all(AppTheme.spacing_sm),
            decoration: BoxDecoration(
              color: AppTheme.gray50,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Shift role and pay rate
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.work_outline,
                              size: 14, color: AppTheme.gray600),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              shiftRole,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: AppTheme.darkText,
                                    fontWeight: FontWeight.w600,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacing_sm),
                    Text(
                      '\$${payRate.toStringAsFixed(2)}/hr',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Email
                if (workerEmail.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Icon(Icons.email_outlined,
                            size: 14, color: AppTheme.gray600),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            workerEmail,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppTheme.gray600,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                // Phone
                if (workerPhone.isNotEmpty)
                  Row(
                    children: [
                      Icon(Icons.phone_outlined,
                          size: 14, color: AppTheme.gray600),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          workerPhone,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppTheme.gray600,
                                  ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacing_md),
          // Chat button (show for accepted applications)
          if (status == 'accepted')
            GestureDetector(
              onTap: () async {
                try {
                  final restaurantId =
                      FirebaseAuth.instance.currentUser?.uid ?? '';
                  String restaurantName = 'Restaurant';
                  try {
                    final restaurantSnapshot = await FirebaseFirestore.instance
                        .collection('restaurants')
                        .doc(restaurantId)
                        .get();
                    final rData = restaurantSnapshot.data();
                    restaurantName = rData?['restaurantName'] ??
                        rData?['name'] ??
                        'Restaurant';
                  } catch (_) {}

                  final workerId = app['workerId'] as String;
                  final conversationId =
                      await _messagingService.getOrCreateConversation(
                    workerId,
                    app['workerName'] as String,
                    restaurantId,
                    restaurantName,
                  );

                  widget.onNavigate('chat', data: {
                    'conversationId': conversationId,
                    'workerName': app['workerName'],
                    'workerAvatar': (app['workerName'] as String)
                        .split(' ')
                        .map((w) => w[0])
                        .take(2)
                        .join()
                        .toUpperCase(),
                  });
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: AppTheme.spacing_md,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.message, size: 16, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      'Message',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppTheme.spacing_md),
          // Reject / Accept buttons (only show if pending AND shift not full)
          if (status == 'applied' && !shiftIsFull) ...[
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      _handleRejectApplication(context, app['id'] as String);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTheme.spacing_md,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.gray100,
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.close, size: 16, color: AppTheme.darkText),
                          const SizedBox(width: 6),
                          Text(
                            'Reject',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppTheme.darkText,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing_md),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      _handleAcceptApplication(context, app['id'] as String);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTheme.spacing_md,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check, size: 16, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            'Accept',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Shift full banner — shown when the shift is full and app is still pending
          if (status == 'applied' && shiftIsFull) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_alt_outlined,
                      size: 16, color: Colors.orange.shade700),
                  const SizedBox(width: 8),
                  Text(
                    'Shift Full — no more spots available',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _handleAcceptApplication(
      BuildContext context, String applicationId) async {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Processing…'),
          duration: Duration(hours: 1),
        ),
      );

      final result = await ShiftService.acceptApplication(applicationId);
      messenger.clearSnackBars();

      if (!mounted) return;

      if (result['success'] == true) {
        messenger.showSnackBar(
          const SnackBar(
            content:
                Text('Application accepted! You can now message this worker.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
                result['message'] as String? ?? 'Error accepting application'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      messenger.clearSnackBars();
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      messenger.showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleRejectApplication(
      BuildContext context, String applicationId) async {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Processing…'),
          duration: Duration(hours: 1),
        ),
      );

      final result = await ShiftService.rejectApplication(applicationId);
      messenger.clearSnackBars();

      if (!mounted) return;

      if (result['success'] == true) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Application rejected'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
                result['message'] as String? ?? 'Error rejecting application'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      messenger.clearSnackBars();
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      messenger.showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
