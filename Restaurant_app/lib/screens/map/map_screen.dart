import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class MapScreen extends StatefulWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const MapScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final List<Map<String, dynamic>> nearbyWorkers = [
    {
      'id': 1,
      'name': 'Maria S.',
      'role': 'Server',
      'distance': '1.2 mi',
      'rating': 4.9,
      'available': true,
    },
    {
      'id': 2,
      'name': 'James W.',
      'role': 'Chef',
      'distance': '1.8 mi',
      'rating': 4.8,
      'available': true,
    },
    {
      'id': 3,
      'name': 'Sarah J.',
      'role': 'Bartender',
      'distance': '2.3 mi',
      'rating': 4.7,
      'available': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    print("🔴 BUILDING OLD MAP_SCREEN (PLACEHOLDER - NOT THE REAL MAP!)");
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
                    if (widget.goBack != null) {
                      widget.goBack!();
                    } else {
                      widget.onNavigate('home');
                    }
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppTheme.gray200),
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Icon(Icons.arrow_back,
                        size: 24, color: AppTheme.darkText),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing_md),
                Text(
                  'Find Nearby Workers',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppTheme.darkText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),

          // Map Placeholder
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(AppTheme.spacing_xl),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.grey[100]!,
                    Colors.grey[200]!,
                  ],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              ),
              child: Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withOpacity(0.3),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.location_on,
                      size: 32, color: Colors.white),
                ),
              ),
            ),
          ),

          // Nearby Workers List
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing_xl,
              vertical: AppTheme.spacing_xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nearby Workers',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.darkText,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppTheme.spacing_md),
                Column(
                  children: List.generate(
                    nearbyWorkers.length,
                    (index) => Column(
                      children: [
                        _buildWorkerCard(nearbyWorkers[index]),
                        if (index < nearbyWorkers.length - 1)
                          const SizedBox(height: AppTheme.spacing_md),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkerCard(Map<String, dynamic> worker) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing_md),
      decoration: BoxDecoration(
        color: AppTheme.gray50,
        border: Border.all(color: AppTheme.gray200),
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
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
                worker['name'].substring(0, 1),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacing_md),
          // Worker Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      worker['name'],
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.darkText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.star, size: 14, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      '${worker['rating']}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppTheme.gray600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${worker['role']} • ${worker['distance']}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.gray600,
                      ),
                ),
              ],
            ),
          ),
          // Availability
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: worker['available']
                  ? Colors.green.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              worker['available'] ? 'Available' : 'Busy',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color:
                        worker['available'] ? Colors.green : AppTheme.gray600,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
