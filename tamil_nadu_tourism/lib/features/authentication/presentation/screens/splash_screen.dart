import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        context.go('/onboarding');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.premiumGradient, // Use Gold gradient for splash
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Logo (Mock Icon + Text)
              Icon(
                Icons.explore, // Generic India icon
                size: 80,
                color: Colors.black,
              ).animate().fade(duration: 600.ms).scale(delay: 200.ms),
              const SizedBox(height: 20),
              Text(
                'INDIA\nTOURISM',
                textAlign: TextAlign.center,
                style: AppTextStyles.displayLarge.copyWith(
                  color: Colors.black,
                  letterSpacing: 4.0,
                  height: 1.2,
                ),
              ).animate().fade(delay: 400.ms).slideY(begin: 0.3, end: 0),
            ],
          ),
        ),
      ),
    );
  }
}
