import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/restaurant_service.dart';

class BranchManagementScreen extends StatefulWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const BranchManagementScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<BranchManagementScreen> createState() => _BranchManagementScreenState();
}

class _BranchManagementScreenState extends State<BranchManagementScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.gray50,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          widget.onNavigate('branch-edit');
        },
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Branch',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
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
                      widget.onNavigate('profile');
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
                  'Branch Management',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppTheme.darkText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          // Branches List - Load from Firebase
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: RestaurantService.streamBranches(),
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

                final branches = snapshot.data ?? [];

                if (branches.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.store_outlined,
                          size: 64,
                          color: AppTheme.gray300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No branches yet',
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
                    branches.length,
                    (index) => Column(
                      children: [
                        _buildBranchCard(branches[index]),
                        if (index < branches.length - 1)
                          const SizedBox(height: AppTheme.spacing_md),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchCard(Map<String, dynamic> branch) {
    final branchId = branch['id'] as String? ?? '';
    final status = (branch['status'] as String? ?? 'pending').toLowerCase();
    final approvalStatus =
        (branch['approvalStatus'] as String? ?? 'pending').toLowerCase();

    // Determine status color based on approval status
    Color statusColor;
    String statusText;

    switch (approvalStatus) {
      case 'approved':
        statusColor = Colors.green;
        statusText = 'Approved';
        break;
      case 'rejected':
        statusColor = Colors.red;
        statusText = 'Rejected';
        break;
      case 'pending':
      default:
        statusColor = Colors.orange;
        statusText = 'Pending Approval';
        break;
    }

    final isPending = approvalStatus == 'pending';
    final isRejected = approvalStatus == 'rejected';

    return GestureDetector(
      onTap: isPending || isRejected
          ? null
          : () {
              widget.onNavigate('branch-edit?id=$branchId');
            },
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacing_md),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: isPending || isRejected
                ? statusColor.withOpacity(0.3)
                : AppTheme.gray200,
            width: isPending || isRejected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    branch['name'] as String? ?? 'Unknown Branch',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.darkText,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusText,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    if (!isPending && !isRejected) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.chevron_right,
                          color: AppTheme.gray400, size: 20),
                    ],
                  ],
                ),
              ],
            ),
            if (isPending) ...[
              const SizedBox(height: AppTheme.spacing_sm),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 16, color: Colors.orange.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Waiting for admin approval. You cannot edit this branch yet.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (isRejected) ...[
              const SizedBox(height: AppTheme.spacing_sm),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.cancel_outlined,
                        size: 16, color: Colors.red.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This branch was rejected by admin. ${branch['rejectionReason'] ?? 'Contact support for details.'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppTheme.spacing_md),
            _buildBranchDetail(
                Icons.location_on, branch['address'] as String? ?? 'N/A'),
            const SizedBox(height: 8),
            _buildBranchDetail(
                Icons.phone, branch['phone'] as String? ?? 'N/A'),
            const SizedBox(height: 8),
            _buildBranchDetail(
                Icons.people, '${branch['staff'] ?? 0} active staff'),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchDetail(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.gray600),
        const SizedBox(width: 8),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.gray600,
              ),
        ),
      ],
    );
  }
}
