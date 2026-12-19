import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import 'hostel_list_screen.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

/// First screen for logged-out users: logo, short welcome and entry buttons.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _guest(BuildContext context) {
    AuthService.instance.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HostelListScreen()),
      (route) => false,
    );
  }

  void _signIn(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _signUp(BuildContext context) async {
    final email = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const SignUpScreen()),
    );
    if (email != null && context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => LoginScreen(initialEmail: email)),
      );
    }
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  Widget _pill(String label, Color bg, Color fg, VoidCallback onTap) {
    return SizedBox(
      height: 54,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(27),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(27),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          Expanded(
            child: ClipRect(
              child: Stack(
                children: [
                  Positioned(
                    top: -80,
                    right: -60,
                    child: _blob(220, AppColors.sky),
                  ),
                  Positioned(
                    bottom: -110,
                    left: -90,
                    child: _blob(240, AppColors.marigold),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(44, 24, 44, 16),
                      child: Center(
                        child: Image.asset(
                          'assets/images/logo-full-transparent.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 30, 28, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.beige,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Find a safe, comfortable hostel near campus, read '
                      'honest reviews from boarders and compare your options.',
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.5,
                        color: AppColors.sky,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: _pill(
                            'Sign In',
                            AppColors.marigold,
                            AppColors.navy,
                            () => _signIn(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _pill(
                            'Sign Up',
                            AppColors.beige,
                            AppColors.navy,
                            () => _signUp(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: TextButton(
                        onPressed: () => _guest(context),
                        child: const Text(
                          'Continue as guest',
                          style: TextStyle(
                            color: AppColors.sky,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
