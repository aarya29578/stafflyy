import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  final Function(String) onNavigate;

  const OnboardingScreen({Key? key, required this.onNavigate})
      : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      'title': 'Find Quality Staff',
      'description':
          'Access verified hospitality workers ready to fill your shifts instantly',
      'icon': Icons.people,
    },
    {
      'title': 'Post Shifts in Seconds',
      'description':
          'Create and publish shift requirements with just a few taps',
      'icon': Icons.access_time,
    },
    {
      'title': 'Track & Manage',
      'description':
          'Monitor performance, manage payments, and build your dream team',
      'icon': Icons.trending_up,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Skip button
          Padding(
            padding: const EdgeInsets.only(
              top: AppTheme.spacing_xl,
              right: AppTheme.spacing_xl,
            ),
            child: Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => widget.onNavigate('login'),
                child: Text(
                  'Skip',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.gray500,
                      ),
                ),
              ),
            ),
          ),
          // PageView
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemCount: _onboardingData.length,
              itemBuilder: (context, index) {
                return _buildOnboardingPage(_onboardingData[index]);
              },
            ),
          ),
          // Bottom controls
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing_xl), // p-6 = 24px
            child: Column(
              children: [
                // Progress indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _onboardingData.length,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4, // gap-2 / 2
                      ),
                      height: 8, // h-2 = 8px
                      width: index == _currentPage
                          ? 32
                          : 8, // w-8 when active, w-2 when inactive
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: index == _currentPage
                            ? AppTheme.primary
                            : AppTheme.gray300,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacing_2xl), // mb-8
                // Continue button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentPage < _onboardingData.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        widget.onNavigate('login');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTheme.spacing_lg, // py-4
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                      ),
                    ),
                    child: Text(
                      _currentPage == _onboardingData.length - 1
                          ? 'Get Started'
                          : 'Continue',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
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

  Widget _buildOnboardingPage(Map<String, dynamic> data) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacing_2xl), // px-8 = 32px
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon box - gradient circle
          Container(
            width: 128, // w-32
            height: 128,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFBF5700), // from-[#BF5700]
                  Color(0xFFD67635), // to-[#D67635]
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 24,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                data['icon'] as IconData,
                size: 64, // w-16 h-16
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacing_3xl), // mb-12
          // Title
          Text(
            data['title'] as String,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: 24, // text-2xl
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacing_md), // mb-4
          // Description
          Text(
            data['description'] as String,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.gray500,
                  height: 1.5, // leading-relaxed
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
