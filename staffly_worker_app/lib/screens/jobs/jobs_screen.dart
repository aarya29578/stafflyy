import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';
import 'package:staffly_worker_app/routes/app_routes.dart';
import 'package:staffly_worker_app/providers/shift_provider.dart';
import 'package:staffly_worker_app/providers/auth_provider.dart';
import 'package:staffly_worker_app/screens/debug/debug_shifts_screen.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({Key? key}) : super(key: key);

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All Shifts';

  // Local mutable copy — allows instant removal on swipe
  // without waiting for the provider stream to update.
  List<Map<String, dynamic>> _localShifts = [];
  final Set<String> _dismissedIds = {}; // prevent re-appearance

  void _syncFromProvider(ShiftProvider provider) {
    final incoming = provider.openShifts;
    // Add genuinely new shifts, skip already-dismissed ones
    final newItems = incoming
        .where((s) => !_dismissedIds.contains(s['id'] ?? ''))
        .toList();
    // Only call setState if the list actually changed
    final currentIds = _localShifts.map((s) => s['id']).toSet();
    final incomingIds = newItems.map((s) => s['id']).toSet();
    if (currentIds.length != incomingIds.length ||
        !currentIds.containsAll(incomingIds)) {
      setState(() => _localShifts = newItems);
    }
  }

  @override
  void initState() {
    super.initState();
    print('\n\n🟢🟢🟢 [JOBS SCREEN] initState STARTING 🟢🟢🟢');

    final shiftProvider = context.read<ShiftProvider>();
    final authProvider = context.read<AuthProvider>();

    // Only initialize streams if user is authenticated
    if (authProvider.isAuthenticated) {
      print('🟢 [JOBS SCREEN] User authenticated, reinitializing streams...');
      shiftProvider.reinitializeStreams();
    } else {
      print(
        '⚠️  [JOBS SCREEN] User not authenticated yet, skipping stream initialization',
      );
    }

    // Seed local list immediately + listen for future provider updates
    _localShifts = shiftProvider.openShifts
        .where((s) => !_dismissedIds.contains(s['id'] ?? ''))
        .toList();
    shiftProvider.addListener(() => _syncFromProvider(shiftProvider));

    // Add a small delay and then log the current state
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        print(
          '🟢 [JOBS SCREEN] After 2 seconds - openShifts count: ${shiftProvider.openShifts.length}',
        );
        if (shiftProvider.openShifts.isNotEmpty) {
          for (var i = 0; i < shiftProvider.openShifts.length; i++) {
            print(
              '🟢 [JOBS SCREEN]   Shift $i: ${shiftProvider.openShifts[i]['role']} @${shiftProvider.openShifts[i]['restaurantName']}',
            );
          }
        } else {
          print('⚠️  [JOBS SCREEN] No shifts found after 2 seconds');
        }
      }
    });

    print('🟢🟢🟢 [JOBS SCREEN] initState COMPLETE 🟢🟢🟢\n');
  }

  @override
  void dispose() {
    _searchController.dispose();
    // Remove our listener from the provider
    try {
      context.read<ShiftProvider>().removeListener(
        () => _syncFromProvider(context.read<ShiftProvider>()),
      );
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Sticky Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Search Bar
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: 'Search roles, restaurants...',
                            border: InputBorder.none,
                            icon: Icon(Icons.search, color: AppColors.subtle),
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onLongPress: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DebugShiftsScreen(),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: const Icon(
                          Icons.tune,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All Shifts', 'High Pay', '< 2 miles', 'Server']
                        .map((filter) {
                          final isSelected = filter == _selectedFilter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedFilter = filter),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.secondary
                                      : Colors.white,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.secondary
                                        : AppColors.border,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  filter,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.secondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          );
                        })
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          // Job List
          Expanded(
            child: Consumer<ShiftProvider>(
              builder: (context, shiftProvider, _) {
                // Show loading spinner only on first load
                if (shiftProvider.isLoading && _localShifts.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (_localShifts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.work_off,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No shifts available',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: Colors.black),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Swipe right to apply for shifts as they become available',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.subtle),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: _localShifts.length,
                  itemBuilder: (context, index) {
                    final shift = _localShifts[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildSwipableShiftCard(context, shift, index),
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

  /// Build swipable shift card with Dismissible
  Widget _buildSwipableShiftCard(
    BuildContext context,
    Map<String, dynamic> shift,
    int index,
  ) {
    final shiftId = shift['id'] ?? '';
    final restaurantName = shift['restaurantName'] ?? 'Restaurant';
    final role = shift['role'] ?? 'Position';
    final startTime = shift['startTime'] ?? '';
    final endTime = shift['endTime'] ?? '';
    final payRate = (shift['payRate'] as num?)?.toDouble() ?? 0.0;
    final location = shift['location'] ?? 'Location';

    return Dismissible(
      key: ValueKey(shiftId),
      direction: DismissDirection.horizontal,
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.3,
        DismissDirection.endToStart: 0.3,
      },
      onDismissed: (direction) {
        // 1) IMMEDIATELY remove from local list — MUST happen before any async work
        setState(() {
          _dismissedIds.add(shiftId);
          if (index < _localShifts.length) _localShifts.removeAt(index);
        });

        // 2) Haptic feedback
        HapticFeedback.mediumImpact();

        final shiftProvider = context.read<ShiftProvider>();

        if (direction == DismissDirection.startToEnd) {
          // RIGHT SWIPE → APPLY (fire and forget)
          shiftProvider
              .applyToShift(shiftId)
              .then((success) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Applied! The restaurant will review your request.'
                          : 'Couldn\'t send application. Please try again.',
                    ),
                    duration: const Duration(seconds: 2),
                    backgroundColor: success
                        ? Colors.green.shade700
                        : Colors.orange.shade700,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                if (!success) {
                  debugPrint(
                    '[JobsScreen] Apply failed: ${shiftProvider.error}',
                  );
                }
              })
              .catchError((e) {
                debugPrint('[JobsScreen] Apply exception: $e');
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'Couldn\'t send application. Please try again.',
                    ),
                    duration: const Duration(seconds: 3),
                    backgroundColor: Colors.orange.shade700,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              });
        } else {
          // LEFT SWIPE → SKIP (fire and forget)
          shiftProvider.skipShift(shiftId).catchError((e) {
            debugPrint('[JobsScreen] Skip exception: $e');
            return false;
          });
        }
      },
      background: Container(
        decoration: BoxDecoration(
          color: Colors.green.shade600,
          borderRadius: BorderRadius.circular(22),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 32),
            SizedBox(width: 10),
            Text(
              'APPLY',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        decoration: BoxDecoration(
          color: Colors.red.shade600,
          borderRadius: BorderRadius.circular(22),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'SKIP',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(width: 10),
            Icon(Icons.cancel, color: Colors.white, size: 32),
          ],
        ),
      ),
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(context, AppRoutes.jobDetail, arguments: shift);
        },
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Restaurant image banner
              if (shift['restaurantImageUrl'] != null &&
                  (shift['restaurantImageUrl'] as String).isNotEmpty)
                Image.network(
                  shift['restaurantImageUrl'],
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _imagePlaceholder(),
                )
              else
                _imagePlaceholder(),
              // Card content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with restaurant name and pay
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                restaurantName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.secondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                role,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.gray400,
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
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '₹${payRate.toStringAsFixed(0)}/hr',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Time
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 16,
                          color: AppColors.subtle,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$startTime - $endTime',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.subtle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Location
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppColors.subtle,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            location,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.subtle,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Swipe hint
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.pan_tool,
                            color: Colors.blue.shade700,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Swipe right to apply • Swipe left to skip',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500,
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
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 120,
      width: double.infinity,
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.restaurant, size: 40, color: Colors.grey),
      ),
    );
  }
}
