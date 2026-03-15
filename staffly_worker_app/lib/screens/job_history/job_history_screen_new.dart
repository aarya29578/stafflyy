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
                  final status = application['status'] ?? 'applied';
                  final appliedAt = application['appliedAt'];
                  final payRate =
                      (application['payRate'] as num?)?.toDouble() ?? 0.0;
                  final shiftTime = application['shiftTime'] ?? '';

                  // Parse appliedAt timestamp
                  DateTime parsedDate = DateTime.now();
                  if (appliedAt != null) {
                    if (appliedAt is String) {
                      parsedDate = DateTime.parse(appliedAt);
                    } else {
                      parsedDate = appliedAt.toDate();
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
                    margin: const EdgeInsets.only(bottom: 12),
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
                                      fontSize: 14,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                  Text(
                                    shiftTime,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.subtle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: getStatusColor(),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                getStatusLabel(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: getStatusTextColor(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Applied on',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: AppColors.subtle),
                                ),
                                Text(
                                  '${parsedDate.month}/${parsedDate.day}/${parsedDate.year}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Colors.grey.shade400,
                                        fontSize: 11,
                                      ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Pay Rate',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: AppColors.subtle),
                                ),
                                Text(
                                  '₹${payRate.toStringAsFixed(2)}/hr',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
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
