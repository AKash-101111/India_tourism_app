import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/cinematic_image.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      "image": "https://images.unsplash.com/photo-1564507592333-c60657eea023?q=80&w=1000&auto=format&fit=crop", // Taj Mahal
      "title": "Discover India's Heritage",
      "description": "Explore the majestic landmarks and rich cultural soul of incredible India."
    },
    {
      "image": "https://images.unsplash.com/photo-1506461883276-594a12b11cf3?q=80&w=1000&auto=format&fit=crop", // Himalayas
      "title": "Escape to the Peaks",
      "description": "Experience the serenity of the Himalayas and lush green valleys across the country."
    },
    {
      "image": "https://images.unsplash.com/photo-1593693397690-362cb9666ec2?q=80&w=1000&auto=format&fit=crop", // Kerala Backwaters
      "title": "Relax by the Waters",
      "description": "Enjoy the breathtaking sunrises at Kerala, Goa, and Kanyakumari."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background PageView
          PageView.builder(
            controller: _pageController,
            itemCount: _onboardingData.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  CinematicImage(
                    imageUrl: _onboardingData[index]['image']!,
                  ),
                  // Dark Overlay gradient
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.3, 0.9],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          
          // Content
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _onboardingData[_currentPage]['title']!,
                  style: AppTextStyles.displayMedium.copyWith(height: 1.1),
                ).animate().fade(duration: 500.ms).slideX(),
                const SizedBox(height: 16),
                Text(
                  _onboardingData[_currentPage]['description']!,
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
                ).animate().fade(delay: 100.ms, duration: 500.ms),
                const SizedBox(height: 40),
                
                // Indicators & Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Indicators
                    Row(
                      children: List.generate(
                        _onboardingData.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 8),
                          height: 8,
                          width: _currentPage == index ? 24 : 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index ? AppColors.primary : Colors.white30,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    
                    // Next / Get Started Button
                    ElevatedButton(
                      onPressed: () {
                        if (_currentPage == _onboardingData.length - 1) {
                          context.go('/login');
                        } else {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(20),
                        backgroundColor: AppColors.primary,
                      ),
                      child: const Icon(Icons.arrow_forward, color: Colors.black),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Skip Button
          Positioned(
            top: 60,
            right: 20,
            child: TextButton(
              onPressed: () => context.go('/login'),
              child: Text(
                'Skip',
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
