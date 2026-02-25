import 'package:flutter/material.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/widgets/glass_container.dart';
import 'package:skycast/features/onboarding/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    _controller.forward();

    // Navigate after delay
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const OnboardingScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.deepNavyGradient : null,
          color: isDark ? null : Colors.white,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    Image.asset(
                      isDark
                          ? 'assets/images/logo_dark-.png'
                          : 'assets/images/logo_ligh.png',
                      height: 120,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'SkyCast',
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.textWhite : Colors.black,
                        letterSpacing: 2.0,
                      ),
                    ),
                    Text(
                      'Premium Weather',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? AppColors.textWhite70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 80),
              // Glassmorphic Loading Bar
              GlassContainer(
                width: 200,
                height: 10,
                borderRadius: 5,
                opacity: isDark ? 0.1 : 0.05,
                child: LinearProgressIndicator(
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDark ? AppColors.accentAmber : AppColors.lightPrimaryButton,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
