import 'package:flutter/material.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';
import 'package:staffly_worker_app/screens/home/home_screen.dart';
import 'package:staffly_worker_app/screens/jobs/jobs_screen.dart';
// import 'package:staffly_worker_app/screens/availability/availability_screen.dart'; // PLAN SCREEN — commented out
import 'package:staffly_worker_app/screens/profile/profile_screen.dart';
import 'package:staffly_worker_app/screens/messaging/messages_list_screen.dart';

class MainAppScreen extends StatefulWidget {
  final int initialTabIndex;
  const MainAppScreen({Key? key, this.initialTabIndex = 0}) : super(key: key);

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  late int _currentTabIndex;

  @override
  void initState() {
    super.initState();
    _currentTabIndex = widget.initialTabIndex;
  }

  void _onTabChanged(int index) {
    setState(() {
      _currentTabIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // PopScope prevents back navigation from the main shell.
    // - If user is on a non-home tab, pressing back returns them to the Home tab.
    // - If already on the Home tab, the back gesture is swallowed (no exit, no
    //   return to onboarding/GetStarted screen).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_currentTabIndex != 0) {
          // Back from any tab → go back to Home tab
          setState(() => _currentTabIndex = 0);
        }
        // On Home tab: do nothing — prevent exit and prevent pop to onboarding
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            // Main Screen Content using IndexedStack for performance
            IndexedStack(
              index: _currentTabIndex,
              children: [
                const HomeScreen(),
                const JobsScreen(),
                // const AvailabilityScreen(), // PLAN SCREEN — commented out
                const MessagesListScreen(),
                const ProfileScreen(),
              ],
            ),

            // Bottom Navigation (fixed at bottom)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: AppColors.border, width: 1),
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                ),
                padding: const EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 12,
                  bottom: 24,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Home
                    _buildNavItem(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      isActive: _currentTabIndex == 0,
                      onTap: () => _onTabChanged(0),
                    ),

                    // Shifts
                    _buildNavItem(
                      icon: Icons.work_outline,
                      label: 'Shifts',
                      isActive: _currentTabIndex == 1,
                      onTap: () => _onTabChanged(1),
                    ),

                    // Availability/Plan — COMMENTED OUT
                    // _buildNavItem(
                    //   icon: Icons.calendar_today_outlined,
                    //   label: 'Plan',
                    //   isActive: _currentTabIndex == 2,
                    //   onTap: () => _onTabChanged(2),
                    // ),

                    // Messages
                    _buildNavItem(
                      icon: Icons.message_outlined,
                      label: 'Messages',
                      isActive: _currentTabIndex == 2,
                      onTap: () => _onTabChanged(2),
                    ),

                    // Profile/Me
                    _buildNavItem(
                      icon: Icons.person_outline,
                      label: 'Me',
                      isActive: _currentTabIndex == 3,
                      onTap: () => _onTabChanged(3),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ); // end PopScope
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 48,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? AppColors.primary : AppColors.subtle,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? AppColors.primary : AppColors.subtle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
