import 'package:flutter/material.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';
import 'package:intl/intl.dart';

class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({Key? key}) : super(key: key);

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  Set<String> _selectedSlots = {'2 hours', '4 hours'};
  DateTime _currentDate = DateTime.now();
  late int _selectedDayIndex;

  final List<String> _timeSlots = ['1 hours', '2 hours', '4 hours', '6 hours'];

  @override
  void initState() {
    super.initState();
    // Set selected day to today's actual position in the week
    final today = DateTime.now();
    final weekDays = _getWeekDays();

    // Find which index in the week array matches today
    _selectedDayIndex = weekDays.indexWhere(
      (date) =>
          date.day == today.day &&
          date.month == today.month &&
          date.year == today.year,
    );

    // If today is not in the current week view (e.g., Sunday), default to 0
    if (_selectedDayIndex == -1) {
      _selectedDayIndex = 0;
    }
  }

  void _goToPreviousWeek() {
    setState(() {
      _currentDate = _currentDate.subtract(const Duration(days: 7));
      _selectedDayIndex = 0;
    });
  }

  void _goToNextWeek() {
    setState(() {
      _currentDate = _currentDate.add(const Duration(days: 7));
      _selectedDayIndex = 0;
    });
  }

  List<DateTime> _getWeekDays() {
    // Get the first day of the week (Monday)
    final weekday = _currentDate.weekday;
    final firstDayOfWeek = _currentDate.subtract(Duration(days: weekday - 1));

    // Return 6 days starting from Monday
    return List.generate(
      6,
      (index) => firstDayOfWeek.add(Duration(days: index)),
    );
  }

  String _getMonthYearText() {
    return DateFormat('MMMM yyyy').format(_currentDate);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Availability',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.secondary,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 24),
            // Calendar Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getMonthYearText(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.secondary,
                  ),
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: _goToPreviousWeek,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.chevron_left, size: 20),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _goToNextWeek,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.chevron_right, size: 20),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Day Selection (only show 6 days)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: () {
                  final weekDays = _getWeekDays();
                  final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
                  final today = DateTime.now();

                  return List.generate(6, (index) {
                    final date = weekDays[index];
                    final isToday =
                        date.day == today.day &&
                        date.month == today.month &&
                        date.year == today.year;
                    final isSelected = _selectedDayIndex == index;

                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedDayIndex = index;
                          });
                        },
                        child: Column(
                          children: [
                            Text(
                              days[index],
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.subtle,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.white,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : isToday
                                      ? AppColors.primary.withOpacity(0.5)
                                      : AppColors.border,
                                  width: isToday && !isSelected ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary.withOpacity(
                                            0.2,
                                          ),
                                          blurRadius: 8,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Center(
                                child: Text(
                                  date.day.toString(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.secondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  });
                }(),
              ),
            ),
            const SizedBox(height: 32),
            // Time Slots
            const Text(
              'Time Slots',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.5,
              children: _timeSlots.map((slot) {
                final isSelected = _selectedSlots.contains(slot);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedSlots.remove(slot);
                      } else {
                        _selectedSlots.add(slot);
                      }
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFFFF0E3)
                          : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        slot,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.secondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
