import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/shift_service.dart';
import '../../services/restaurant_service.dart';

class HomeScreen extends StatefulWidget {
  final Function(String) onNavigate;

  const HomeScreen({Key? key, required this.onNavigate}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  Map<String, dynamic>? _restaurantData;
  Map<String, dynamic>? _dashboardStats;
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final restaurantData = await RestaurantService.getRestaurantData();
      final dashboardStats = await RestaurantService.getDashboardStats();

      if (mounted) {
        setState(() {
          _restaurantData = restaurantData;
          _dashboardStats = dashboardStats;
          _isLoadingData = false;
        });
      }
    } catch (e) {
      print('Error loading dashboard data: $e');
      if (mounted) {
        setState(() {
          _isLoadingData = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.gray50,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with Welcome and Notification
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing_xl,
                vertical: AppTheme.spacing_2xl,
              ).copyWith(bottom: AppTheme.spacing_xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome section with notification bell
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back,',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppTheme.gray600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _restaurantData?['restaurantName'] ?? 'Restaurant',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  color: AppTheme.darkText,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => widget.onNavigate('notifications'),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.gray50,
                            borderRadius: BorderRadius.circular(
                                AppTheme.radiusLg), // 12px
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(Icons.notifications,
                                  size: 20, color: AppTheme.darkText),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primary,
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
                  const SizedBox(height: AppTheme.spacing_xl),
                  // Quick Stats - 3 card grid
                  Row(
                    children: [
                      // Active Staff - Gradient card
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppTheme.spacing_md),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppTheme.primary,
                                const Color(0xFFD67635),
                              ],
                            ),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusXl),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.people,
                                  size: 20,
                                  color: Colors.white.withOpacity(0.8)),
                              const SizedBox(height: AppTheme.spacing_sm),
                              Text(
                                '${_dashboardStats?['activeStaff'] ?? 0}',
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Active Staff',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacing_md),
                      // Open Shifts - White card
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppTheme.spacing_md),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppTheme.gray200),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusXl),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.access_time,
                                  size: 20, color: AppTheme.primary),
                              const SizedBox(height: AppTheme.spacing_sm),
                              Text(
                                '${_dashboardStats?['openShifts'] ?? 0}',
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(
                                      color: AppTheme.darkText,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Open Shifts',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: AppTheme.gray600),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacing_md),
                      // Fill Rate - White card
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppTheme.spacing_md),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppTheme.gray200),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusXl),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.trending_up,
                                  size: 20, color: Colors.green),
                              const SizedBox(height: AppTheme.spacing_sm),
                              Text(
                                '${_dashboardStats?['fillRate'] ?? 0}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(
                                      color: AppTheme.darkText,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Fill Rate',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: AppTheme.gray600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Quick Actions
            Padding(
              padding: const EdgeInsets.only(
                left: AppTheme.spacing_xl,
                right: AppTheme.spacing_xl,
                top: AppTheme.spacing_xl,
                bottom: AppTheme.spacing_xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Actions',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.darkText,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppTheme.spacing_md),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Post New Shift - Orange button
                        Expanded(
                          child: GestureDetector(
                            onTap: () => widget.onNavigate('post-shift'),
                            child: Container(
                              padding:
                                  const EdgeInsets.all(AppTheme.spacing_md),
                              decoration: BoxDecoration(
                                color: AppTheme.primary,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusXl),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primary.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(
                                          AppTheme.radiusLg),
                                    ),
                                    child: Icon(Icons.add,
                                        size: 20, color: Colors.white),
                                  ),
                                  const SizedBox(height: AppTheme.spacing_md),
                                  Text(
                                    'Post New Shift',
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
                        const SizedBox(width: AppTheme.spacing_md),
                        // Applications - White card
                        Expanded(
                          child: GestureDetector(
                            onTap: () => widget.onNavigate('applications'),
                            child: Container(
                              padding:
                                  const EdgeInsets.all(AppTheme.spacing_md),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: AppTheme.gray200),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusXl),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF4ED),
                                      borderRadius: BorderRadius.circular(
                                          AppTheme.radiusLg),
                                    ),
                                    child: Icon(Icons.people,
                                        size: 20, color: AppTheme.primary),
                                  ),
                                  const SizedBox(height: AppTheme.spacing_md),
                                  Text(
                                    'Applications',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppTheme.darkText,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_dashboardStats?['pendingApplications'] ?? 0} pending',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: AppTheme.gray600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing_md),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Active Shifts - Green card
                        Expanded(
                          child: GestureDetector(
                            onTap: () => widget.onNavigate('active-shifts'),
                            child: Container(
                              padding:
                                  const EdgeInsets.all(AppTheme.spacing_md),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: AppTheme.gray200),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusXl),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(
                                          AppTheme.radiusLg),
                                    ),
                                    child: Icon(Icons.access_time,
                                        size: 20, color: Colors.green),
                                  ),
                                  const SizedBox(height: AppTheme.spacing_md),
                                  Text(
                                    'Active Shifts',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppTheme.darkText,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_dashboardStats?['activeShifts'] ?? 0} ongoing',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: AppTheme.gray600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing_md),
                        // Find Workers - Blue card
                        Expanded(
                          child: GestureDetector(
                            onTap: () => widget.onNavigate('map'),
                            child: Container(
                              padding:
                                  const EdgeInsets.all(AppTheme.spacing_md),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: AppTheme.gray200),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusXl),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(
                                          AppTheme.radiusLg),
                                    ),
                                    child: Icon(Icons.people,
                                        size: 20, color: Colors.blue),
                                  ),
                                  const SizedBox(height: AppTheme.spacing_md),
                                  Text(
                                    'Find Workers',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppTheme.darkText,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Browse nearby',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: AppTheme.gray600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Recent Activity
            Padding(
              padding: const EdgeInsets.only(
                left: AppTheme.spacing_xl,
                right: AppTheme.spacing_xl,
                bottom: 120,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Activity',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.darkText,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppTheme.spacing_md),
                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: ShiftService.streamRecentRestaurantShifts(limit: 5),
                    builder: (context, snapshot) {
                      // Loading state
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(AppTheme.spacing_lg),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      // Error state
                      if (snapshot.hasError) {
                        return Container(
                          padding: const EdgeInsets.all(AppTheme.spacing_lg),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusLg),
                            border:
                                Border.all(color: Colors.red.withOpacity(0.3)),
                          ),
                          child: Text(
                            'Error loading recent activity',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Colors.red),
                          ),
                        );
                      }

                      final shifts = snapshot.data ?? [];

                      // Empty state
                      if (shifts.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(AppTheme.spacing_lg),
                          decoration: BoxDecoration(
                            color: AppTheme.gray50,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusLg),
                            border: Border.all(color: AppTheme.gray200),
                          ),
                          child: Center(
                            child: Text(
                              'No recent shifts posted yet',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppTheme.gray600),
                            ),
                          ),
                        );
                      }

                      // Display recent shifts
                      final widgets = <Widget>[];
                      for (int i = 0; i < shifts.length; i++) {
                        widgets.add(_buildActivityCard(context, shifts[i]));
                        if (i < shifts.length - 1) {
                          widgets
                              .add(const SizedBox(height: AppTheme.spacing_md));
                        }
                      }

                      return Column(
                        children: widgets,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    final navItems = [
      {'icon': Icons.home, 'label': 'Home'},
      {'icon': Icons.calendar_today, 'label': 'Shifts'},
      {'icon': Icons.message, 'label': 'Messages'},
      {'icon': Icons.person, 'label': 'Profile'},
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.gray200)),
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.gray600,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: navItems
            .map((item) => BottomNavigationBarItem(
                  icon: Icon(item['icon'] as IconData),
                  label: item['label'] as String,
                ))
            .toList(),
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          final routes = ['home', 'active-shifts', 'messages', 'profile'];
          widget.onNavigate(routes[index]);
        },
      ),
    );
  }

  Widget _buildActivityCard(BuildContext context, Map<String, dynamic> shift) {
    final role = shift['role'] as String? ?? 'Unknown Role';
    final date = shift['date'] as String? ?? 'No date';
    final status = shift['status'] as String? ?? 'open';
    final positionsFilled = shift['positionsFilled'] as int? ?? 0;
    final positionsAvailable = shift['positionsAvailable'] as int? ?? 0;

    // Determine status label and color
    String statusLabel = 'Open';
    Color statusColor = Colors.blue;
    if (status == 'full') {
      statusLabel = 'Filled';
      statusColor = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing_md),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.gray200),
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
                  role,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.darkText,
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
                  statusLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$date • $positionsFilled/$positionsAvailable positions',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppTheme.gray600),
          ),
        ],
      ),
    );
  }
}
