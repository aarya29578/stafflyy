import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  final Function(String) onNavigate;

  const SplashScreen({Key? key, required this.onNavigate}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _opacityController;
  late AnimationController _spinController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    // Scale animation for icon box
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOut),
    );

    // Opacity animation for title and subtitle
    _opacityController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _opacityController, curve: Curves.easeOut),
    );

    // Spinner rotation
    _spinController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();

    // Start animations
    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _opacityController.forward();
    });

    // Navigate after 2.5 seconds
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        widget.onNavigate('onboarding');
      }
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _opacityController.dispose();
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFBF5700), // #BF5700
              Color(0xFFD67635), // #D67635
            ],
          ),
        ),
        child: Stack(
          children: [
            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon Box with scale animation
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      width: 96, // 24 * 4 = 96px (w-24)
                      height: 96,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24), // rounded-3xl
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 24,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.restaurant,
                          size: 48, // w-12 h-12 = 48px
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16), // gap-4 = 16px
                  // Title with opacity animation
                  FadeTransition(
                    opacity: _opacityAnimation,
                    child: Text(
                      'StaffNow',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontSize: 32, // text-3xl
                            letterSpacing: 0.5, // tracking-wide
                          ),
                    ),
                  ),
                  const SizedBox(height: 8), // gap-4 between elements
                  // Subtitle with opacity animation
                  FadeTransition(
                    opacity: _opacityAnimation,
                    child: Text(
                      'Restaurant Staffing Made Easy',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Colors.white.withValues(alpha: 0.8), // white/80
                            fontSize: 12, // text-sm
                            letterSpacing: 0.5, // tracking-wider
                          ),
                    ),
                  ),
                ],
              ),
            ),
            // Loading spinner at bottom
            Positioned(
              bottom: 48, // bottom-12 = 48px
              left: 0,
              right: 0,
              child: Center(
                child: FadeTransition(
                  opacity: _opacityAnimation,
                  child: RotationTransition(
                    turns: _spinController,
                    child: Container(
                      width: 32, // w-8 = 32px
                      height: 32,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 2,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
