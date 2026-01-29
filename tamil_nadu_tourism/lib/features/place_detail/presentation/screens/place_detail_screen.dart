import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/cinematic_image.dart';
import '../../../../core/widgets/cinematic_button.dart';
import '../../../home/data/repositories/places_repository.dart';

class PlaceDetailScreen extends ConsumerWidget {
  final String placeId;

  const PlaceDetailScreen({super.key, required this.placeId});

  Future<void> _openExternalMap(double lat, double lng, String name) async {
    final uri = Uri.parse("geo:$lat,$lng?q=$lat,$lng($name)");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      // Fallback to web maps
      final webUri = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In a real app, we would fetch by ID. Here we find from mock list
    final placesAsync = ref.watch(featuredPlacesProvider);

    return Scaffold(
      body: placesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (places) {
          final place = places.firstWhere((p) => p.id == placeId, orElse: () => places.first);
          
          return CustomScrollView(
            slivers: [
              // Parallax App Bar
              SliverAppBar(
                expandedHeight: 400,
                pinned: true,
                backgroundColor: AppColors.scaffoldBackground,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.share, color: Colors.white),
                      onPressed: () {},
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                       Hero(
                        tag: place.id,
                        child: CinematicImage(
                          imageUrl: place.imageUrl,
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.transparent, AppColors.scaffoldBackground],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.6, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title & Rating
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              place.name,
                              style: AppTextStyles.displayLarge.copyWith(fontSize: 28),
                            ).animate().fade().slideY(begin: 0.2),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: AppColors.primary, size: 16),
                          const SizedBox(width: 4),
                          Text(place.location, style: AppTextStyles.bodyMedium),
                          const Spacer(),
                          const Icon(Icons.star, color: AppColors.primary, size: 18),
                          const SizedBox(width: 4),
                          Text(place.rating.toString(), style: AppTextStyles.bodyLarge),
                          Text(" (2.5k reviews)", style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                        ],
                      ).animate().fade(delay: 100.ms),
                      
                      const SizedBox(height: 24),
                      
                      // Info Cards (Weather, Distance, Crowd)
                      Row(
                        children: [
                          _InfoCard(icon: Icons.thermostat, label: place.weather['temp'], subLabel: place.weather['condition']),
                          _InfoCard(icon: Icons.groups, label: place.crowdLevel, subLabel: "Crowd"),
                          _InfoCard(icon: Icons.access_time, label: place.timings.split(' ').first, subLabel: "Opens"),
                        ],
                      ).animate().fade(delay: 200.ms).slideX(),
                      
                      const SizedBox(height: 24),

                      // Best Time & Season
                       Row(
                        children: [
                           const Icon(Icons.calendar_month, color: AppColors.primary, size: 20),
                           const SizedBox(width: 8),
                           Text("Best Time: ${place.bestTime}", style: AppTextStyles.bodyMedium),
                        ],
                      ).animate().fade(delay: 250.ms),
                      const SizedBox(height: 16),
                      
                      // Description
                      Text(
                        "About Destination",
                        style: AppTextStyles.displayMedium.copyWith(fontSize: 20),
                      ).animate().fade(delay: 300.ms),
                      const SizedBox(height: 12),
                      Text(
                        place.description,
                        style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary, height: 1.5),
                      ).animate().fade(delay: 350.ms),
                      
                      const SizedBox(height: 32),
                      
                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: CinematicButton(
                              text: "View on Map",
                              onPressed: () {
                                context.go('/map?focusedPlaceId=${place.id}');
                              },
                              isOutline: true,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            height: 56,
                            width: 56,
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.directions, color: AppColors.primary),
                              onPressed: () => _openExternalMap(place.latitude, place.longitude, place.name),
                              tooltip: "Open in Maps App",
                            ),
                          ),
                        ],
                      ).animate().fade(delay: 400.ms).slideY(begin: 0.2),
                      
                      const SizedBox(height: 16),
                      
                      CinematicButton(
                        text: "Find Nearby Hotels",
                        onPressed: () {
                           context.push('/hotels?placeId=${place.id}&lat=${place.latitude}&lng=${place.longitude}');
                        },
                      ).animate().fade(delay: 500.ms).slideY(begin: 0.2),
                      
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subLabel;

  const _InfoCard({required this.icon, required this.label, required this.subLabel});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.secondary, size: 24),
            const SizedBox(height: 8),
            Text(label, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subLabel, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
