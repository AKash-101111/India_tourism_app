import 'package:flutter/material.dart';
import '../../../../core/widgets/cinematic_image.dart';
import '../../domain/entities/place.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class PlaceListItem extends StatelessWidget {
  final Place place;
  final VoidCallback onTap;

  const PlaceListItem({super.key, required this.place, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: SizedBox(
                width: 100,
                height: 100,
                child: CinematicImage(
                  imageUrl: place.imageUrl,
                ),
              ),
            ),
            
            // Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: AppTextStyles.displayMedium.copyWith(fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      place.location,
                      style: AppTextStyles.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: AppColors.primary, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          place.rating.toString(),
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.thermostat, color: AppColors.secondary, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          place.weather['temp'],
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.secondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Icon
            Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
            ),
          ],
        ),
      ),
    );
  }
}
