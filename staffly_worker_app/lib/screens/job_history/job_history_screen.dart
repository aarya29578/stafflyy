import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';
import 'package:staffly_worker_app/providers/shift_provider.dart';

class JobHistoryScreen extends StatefulWidget {
  const JobHistoryScreen({Key? key}) : super(key: key);

  @override
  State<JobHistoryScreen> createState() => _JobHistoryScreenState();
}

class _JobHistoryScreenState extends State<JobHistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize job history stream
    final shiftProvider = context.read<ShiftProvider>();
    shiftProvider.initializeStreams();
    shiftProvider.listenToJobHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.secondary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Shift History',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.secondary,
          ),
        ),
        centerTitle: false,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Consumer<ShiftProvider>(
          builder: (context, shiftProvider, _) {
            final jobHistory = shiftProvider.jobHistory;

            if (jobHistory.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 64,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No applications yet',
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(color: Colors.black),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your shift applications will appear here',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.subtle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: List.generate(jobHistory.length, (index) {
                  final application = jobHistory[index];
                  final shiftRole = application['shiftRole'] ?? 'Position';
                  final restaurantName =
                      application['restaurantName'] ??
                      application['restaurantId'] ??
                      'Restaurant';
                  final status = application['status'] ?? 'applied';
                  final appliedAt = application['appliedAt'];
                  final payRate =
                      (application['payRate'] as num?)?.toDouble() ?? 0.0;
                  final shiftTime = application['shiftTime'] ?? 'Time TBD';
                  final shiftDate = application['shiftDate'];

                  // Parse appliedAt timestamp
                  DateTime appliedDateTime = DateTime.now();
                  if (appliedAt != null) {
                    if (appliedAt is String) {
                      appliedDateTime = DateTime.parse(appliedAt);
                    } else {
                      appliedDateTime = appliedAt.toDate();
                    }
                  }

                  // Parse shift date
                  DateTime parsedShiftDate = DateTime.now();
                  if (shiftDate != null) {
                    if (shiftDate is String) {
                      parsedShiftDate = DateTime.parse(shiftDate);
                    } else {
                      parsedShiftDate = shiftDate.toDate();
                    }
                  }

                  String getShiftDateDisplay() {
                    final now = DateTime.now();
                    final tomorrow = DateTime(now.year, now.month, now.day + 1);
                    final shiftDay = DateTime(
                      parsedShiftDate.year,
                      parsedShiftDate.month,
                      parsedShiftDate.day,
                    );

                    if (shiftDay == DateTime(now.year, now.month, now.day)) {
                      return 'Today';
                    } else if (shiftDay == tomorrow) {
                      return 'Tomorrow';
                    } else {
                      return '${shiftDay.month}/${shiftDay.day}/${shiftDay.year}';
                    }
                  }

                  Color getStatusColor() {
                    if (status == 'accepted') {
                      return Colors.green.shade50;
                    } else if (status == 'rejected' || status == 'withdrawn') {
                      return Colors.red.shade50;
                    }
                    return Colors.blue.shade50;
                  }

                  Color getStatusTextColor() {
                    if (status == 'accepted') {
                      return Colors.green.shade700;
                    } else if (status == 'rejected' || status == 'withdrawn') {
                      return Colors.red.shade700;
                    }
                    return Colors.blue.shade700;
                  }

                  String getStatusLabel() {
                    if (status == 'applied') return 'Applied';
                    if (status == 'accepted') return 'Accepted';
                    if (status == 'rejected') return 'Rejected';
                    if (status == 'withdrawn') return 'Withdrawn';
                    return status;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header row with role and status
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    shiftRole,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    restaurantName,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.subtle,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: getStatusColor(),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                getStatusLabel(),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: getStatusTextColor(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Divider
                        Container(height: 1, color: AppColors.border),
                        const SizedBox(height: 12),
                        // Shift details grid
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today,
                                        size: 14,
                                        color: AppColors.subtle,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Shift Date',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.subtle,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    getShiftDateDisplay(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.schedule,
                                        size: 14,
                                        color: AppColors.subtle,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Shift Time',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.subtle,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    shiftTime,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Payment details
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.attach_money,
                                        size: 14,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Pay Rate',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.subtle,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₹${payRate.toStringAsFixed(2)}/hr',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline,
                                        size: 14,
                                        color: AppColors.subtle,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Applied On',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.subtle,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${appliedDateTime.month}/${appliedDateTime.day}/${appliedDateTime.year}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ),
            );
          },
        ),
      ),
    );
  }
}
