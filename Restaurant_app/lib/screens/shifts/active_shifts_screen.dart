import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/shift_service.dart';

class ActiveShiftsScreen extends StatefulWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const ActiveShiftsScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<ActiveShiftsScreen> createState() => _ActiveShiftsScreenState();
}

class _ActiveShiftsScreenState extends State<ActiveShiftsScreen> {
  final Set<String> _pendingWorkerCheckActions = <String>{};

  String _getInitials(String name) {
    List<String> nameParts = name.split(' ');
    String initials = '';
    for (var part in nameParts) {
      if (part.isNotEmpty) {
        initials += part[0].toUpperCase();
      }
    }
    return initials.length > 2 ? initials.substring(0, 2) : initials;
  }

  String _formatDateTime(dynamic timestamp) {
    try {
      if (timestamp == null) return 'N/A';
      DateTime dateTime;
      if (timestamp is String) {
        dateTime = DateTime.parse(timestamp);
      } else {
        dateTime = timestamp.toDate();
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      final shiftDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

      String dateStr;
      if (shiftDate == today) {
        dateStr = 'Today';
      } else if (shiftDate == tomorrow) {
        dateStr = 'Tomorrow';
      } else {
        dateStr = '${dateTime.month}/${dateTime.day}/${dateTime.year}';
      }

      final timeStr =
          '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      return '$dateStr • $timeStr';
    } catch (e) {
      return 'N/A';
    }
  }

  Future<void> _toggleWorkerCheckStatus({
    required String applicationId,
    required bool isCheckedIn,
  }) async {
    if (applicationId.isEmpty ||
        _pendingWorkerCheckActions.contains(applicationId)) {
      return;
    }

    setState(() => _pendingWorkerCheckActions.add(applicationId));

    try {
      await ShiftService.toggleWorkerCheckStatus(
        applicationId: applicationId,
        isCheckedIn: isCheckedIn,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update worker status: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _pendingWorkerCheckActions.remove(applicationId));
      }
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
            ).copyWith(bottom: AppTheme.spacing_xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Shifts',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppTheme.darkText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Currently ongoing and scheduled shifts',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.gray600,
                      ),
                ),
              ],
            ),
          ),
          // Shifts List - Load from Firebase
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: ShiftService.streamRestaurantShifts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final shifts = snapshot.data ?? [];

                if (shifts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 64,
                          color: AppTheme.gray300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No active shifts',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppTheme.gray600,
                                  ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacing_xl,
                    vertical: AppTheme.spacing_md,
                  ),
                  children: List.generate(
                    shifts.length,
                    (index) => _buildShiftCard(shifts[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftCard(Map<String, dynamic> shift) {
    // Determine status from shift data
    final shiftStatus = shift['status'] ?? 'Scheduled';
    final acceptedCount = shift['acceptedCount'] as int? ?? 0;
    final positionsAvailable = shift['positionsAvailable'] as int? ?? 1;

    // Show "Booked" if all positions are filled
    final isFull = acceptedCount >= positionsAvailable;
    final displayStatus = isFull ? 'Booked' : shiftStatus;

    final statusColor = displayStatus == 'In Progress'
        ? Colors.green
        : displayStatus == 'Completed'
            ? AppTheme.gray500
            : displayStatus == 'Booked'
                ? Colors.green
                : Colors.blue;

    // Get worker info - for restaurant view, show number of applicants or workers assigned
    final applicantCount = shift['applicantCount'] as int? ?? 0;
    final filledPositions = shift['acceptedCount'] as int? ?? 0;

    final role = shift['role'] ?? 'Unknown Role';
    final payRate = shift['payRate'] ?? 0.0;
    final restaurantName = shift['restaurantName'] ?? 'Unknown Location';

    final acceptedApplications =
        (shift['acceptedApplications'] as List<dynamic>? ?? [])
            .whereType<Map>()
            .map((app) => Map<String, dynamic>.from(app))
            .toList();

    // Get shift times
    final shiftStartTime = shift['shiftStartTime'];

    final timeDisplay = _formatDateTime(shiftStartTime);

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
          // Role + Status badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                role,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.darkText,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  displayStatus,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing_md),
          // Worker info - Show positions filled/available for restaurant view
          Container(
            padding: const EdgeInsets.only(bottom: AppTheme.spacing_md),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.gray100),
              ),
            ),
            child: Row(
              children: [
                // Avatar with position count
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primary,
                        const Color(0xFFD67635),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  child: Center(
                    child: Text(
                      '$filledPositions/$positionsAvailable',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing_md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Positions Filled',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.darkText,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        '$filledPositions/$positionsAvailable positions • $applicantCount ${applicantCount == 1 ? 'application' : 'applications'}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (acceptedApplications.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacing_md),
            Text(
              'Active Workers',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.darkText,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppTheme.spacing_sm),
            ...acceptedApplications.map((application) {
              final applicationId = application['id'] as String? ?? '';
              final workerNameRaw =
                  (application['workerName'] as String? ?? '').trim();
              final workerName =
                  workerNameRaw.isEmpty ? 'Unknown Worker' : workerNameRaw;
              final isCheckedIn = application['isCheckedIn'] as bool? ?? false;
              final isCompleted = application['isCompleted'] as bool? ?? false;
              final isLoading =
                  _pendingWorkerCheckActions.contains(applicationId);

              return Container(
                margin: const EdgeInsets.only(bottom: AppTheme.spacing_sm),
                padding: const EdgeInsets.all(AppTheme.spacing_sm),
                decoration: BoxDecoration(
                  color: AppTheme.gray50,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      child: Center(
                        child: Text(
                          _getInitials(workerName),
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacing_sm),
                    Expanded(
                      child: Text(
                        workerName,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.darkText,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                    GestureDetector(
                      onTap: isLoading || isCompleted || applicationId.isEmpty
                          ? null
                          : () => _toggleWorkerCheckStatus(
                                applicationId: applicationId,
                                isCheckedIn: isCheckedIn,
                              ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacing_md,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? AppTheme.gray300
                              : isCheckedIn
                                  ? AppTheme.gray100
                                  : AppTheme.primary,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusLg),
                        ),
                        child: isLoading
                            ? SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isCheckedIn || isCompleted
                                        ? AppTheme.darkText
                                        : Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                isCompleted
                                    ? 'Completed'
                                    : isCheckedIn
                                        ? 'Check Out'
                                        : 'Check In',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: isCheckedIn || isCompleted
                                          ? AppTheme.darkText
                                          : Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          const SizedBox(height: AppTheme.spacing_md),
          // Details - Date/Time
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: AppTheme.gray600),
              const SizedBox(width: 8),
              Text(
                timeDisplay,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.gray600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Details - Location
          Row(
            children: [
              Icon(Icons.location_on, size: 16, color: AppTheme.gray600),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  restaurantName,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.gray600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Details - Pay Rate
          Row(
            children: [
              Icon(Icons.attach_money, size: 16, color: AppTheme.gray600),
              const SizedBox(width: 8),
              Text(
                '\$${payRate.toStringAsFixed(2)}/hr',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.gray600,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
