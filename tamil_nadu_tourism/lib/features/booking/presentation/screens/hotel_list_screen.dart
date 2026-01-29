import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/hotels_repository.dart';
import '../../domain/entities/hotel.dart';
import '../widgets/hotel_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'package:tamil_nadu_tourism/features/authentication/presentation/providers/auth_provider.dart';
import 'package:tamil_nadu_tourism/features/booking/data/repositories/bookings_repository.dart';

class HotelListScreen extends ConsumerWidget {
  const HotelListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check for query parameters for nearby hotels
    final state = GoRouterState.of(context);
    final latStr = state.uri.queryParameters['lat'];
    final lngStr = state.uri.queryParameters['lng'];
    
    final hotelsAsync = (latStr != null && lngStr != null)
        ? ref.watch(nearbyHotelsProvider((
            lat: double.parse(latStr),
            lng: double.parse(lngStr),
          )))
        : ref.watch(hotelsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          latStr != null ? "Nearby Hotels" : "Popular Hotels",
          style: AppTextStyles.displayMedium.copyWith(fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: hotelsAsync.when(
        data: (hotels) {
          if (hotels.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   const Icon(Icons.hotel_class_outlined, size: 64, color: AppColors.textSecondary),
                   const SizedBox(height: 16),
                   Text("No hotels found nearby.", style: AppTextStyles.bodyLarge),
                   Text("Try zooming out or searching another area.", style: AppTextStyles.bodyMedium),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: hotels.length,
            itemBuilder: (context, index) {
              return HotelCard(
                hotel: hotels[index],
                onTap: () {
                  _showBookingSheet(context, ref, hotels[index]);
                },
              ).animate().fade(delay: (100 * index).ms).slideY(begin: 0.1);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
      ),
    );
  }

  void _showBookingSheet(BuildContext context, WidgetRef ref, Hotel hotel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Book Your Stay", style: AppTextStyles.displayMedium),
              const SizedBox(height: 16),
              Text(hotel.name, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
              Text("₹${hotel.pricePerNight.toInt()} / night", style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Check-in", style: AppTextStyles.bodyMedium),
                  Text("Tomorrow", style: AppTextStyles.bodyLarge),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                           context.pop();
                           context.push('/map?focusedPlaceId=${hotel.id}'); // Or just /map
                        },
                         style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          side: const BorderSide(color: Colors.white),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text("View Map", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                           final user = ref.read(authStateProvider).value;
                           if (user == null) {
                             ScaffoldMessenger.of(context).showSnackBar(
                               const SnackBar(content: Text("Please login to book.")),
                             );
                             return;
                           }

                           try {
                             await ref.read(bookingsRepositoryProvider).addBooking({
                               'userId': user.uid,
                               'hotelId': hotel.id,
                               'hotelName': hotel.name,
                               'price': hotel.pricePerNight,
                               'status': 'Upcoming',
                             });
                             if (context.mounted) {
                               context.pop();
                               ScaffoldMessenger.of(context).showSnackBar(
                                 const SnackBar(content: Text("Booking Successful!")),
                               );
                             }
                           } catch (e) {
                             if (context.mounted) {
                               ScaffoldMessenger.of(context).showSnackBar(
                                 SnackBar(content: Text("Booking failed: $e")),
                               );
                             }
                           }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text("Book Now", style: TextStyle(color: Colors.black)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
