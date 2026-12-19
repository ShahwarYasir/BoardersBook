import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../services/auth_service.dart';
import 'hostel_list_screen.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _goNext();
      }
    });
  }

  /// Skips Login when a saved session exists (the user stays logged in).
  Future<void> _goNext() async {
    final user = await AuthService.instance.authChanges.first;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            user != null ? const HostelListScreen() : const WelcomeScreen(),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/images/logo-full.png'), context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final height = media.size.height;

    // Design canvas: 390 x 844
    final scale = width / 390.0;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: ClipRect(
        child: Stack(
          children: [
            // Circle 1: 420px sky at left -170, top -150, opacity 0.65
            Positioned(
              left: (-170.0 / 390.0) * width,
              top: (-150.0 / 844.0) * height,
              child: Container(
                width: 420 * scale,
                height: 420 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.sky.withValues(alpha: 0.65),
                ),
              ),
            ),

            // Circle 2: 360px teal at left 200, top 640, opacity 0.30
            Positioned(
              left: (200.0 / 390.0) * width,
              top: (640.0 / 844.0) * height,
              child: Container(
                width: 360 * scale,
                height: 360 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.teal.withValues(alpha: 0.30),
                ),
              ),
            ),

            // Circle 3: 110px sky at left -40, top 560, opacity 0.55
            Positioned(
              left: (-40.0 / 390.0) * width,
              top: (560.0 / 844.0) * height,
              child: Container(
                width: 110 * scale,
                height: 110 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.sky.withValues(alpha: 0.55),
                ),
              ),
            ),

            // Circle 4: 70px teal at left 318, top 96, opacity 0.25
            Positioned(
              left: (318.0 / 390.0) * width,
              top: (96.0 / 844.0) * height,
              child: Container(
                width: 70 * scale,
                height: 70 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.teal.withValues(alpha: 0.25),
                ),
              ),
            ),

            // Loading bar near bottom (72px from bottom, centered)
            Positioned(
              left: 0,
              right: 0,
              bottom: 72,
              child: Center(
                child: Container(
                  width: 120,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.navy.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: AnimatedBuilder(
                      animation: _animation,
                      builder: (context, child) {
                        return Stack(
                          children: [
                            Positioned(
                              left: _animation.value * (120 - 48),
                              top: 0,
                              bottom: 0,
                              child: Container(
                                width: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.marigold,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            // Centered logo-full.png, 240px wide with height auto (BoxFit.contain), last child of Stack
            Center(
              child: Image.asset(
                'assets/images/logo-full.png',
                width: 240,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('Error loading logo-full.png: $error');
                  return const Text(
                    'BoardersBook',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
