import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import 'package:tamil_nadu_tourism/core/theme/app_colors.dart';
import 'package:tamil_nadu_tourism/features/home/data/repositories/places_repository.dart';
import 'package:tamil_nadu_tourism/features/home/domain/entities/place.dart';
import 'package:tamil_nadu_tourism/features/booking/domain/entities/hotel.dart';
import 'package:tamil_nadu_tourism/features/booking/data/repositories/hotels_repository.dart';

class MapScreen extends ConsumerStatefulWidget {
  final String? focusedPlaceId;
  const MapScreen({super.key, this.focusedPlaceId});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  static const LatLng _indiaCenter = LatLng(20.5937, 78.9629);

  @override
  void initState() {
    super.initState();
    // Use post frame callback to move map if initial location is set
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.focusedPlaceId != null) {
        // This will be handled by the data load if we want to be reactive
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final placesAsync = ref.watch(featuredPlacesProvider);
    
    // Find focused place/item to get its coordinates
    dynamic focusedItem;
    if (widget.focusedPlaceId != null) {
      final list = placesAsync.value ?? [];
      focusedItem = list.where((p) => p.id == widget.focusedPlaceId).firstOrNull;
      
      if (focusedItem == null) {
        // Fallback to hotels if not found in places
        // Note: we might need to wait for hotelsAsync too, or just handle it below
      }
    }

    final hotelsAsync = (focusedItem is Place)
        ? ref.watch(nearbyHotelsProvider((lat: focusedItem.latitude, lng: focusedItem.longitude)))
        : ref.watch(hotelsProvider);

    return Scaffold(
      body: Stack(
        children: [
          placesAsync.when(
            data: (places) {
              return hotelsAsync.when(
                data: (hotels) {
                  LatLng initialCenter = _indiaCenter;
                  double initialZoom = 5.0;

                  // Update focusedItem if it's a hotel
                  if (widget.focusedPlaceId != null && focusedItem == null) {
                    focusedItem = hotels.where((h) => h.id == widget.focusedPlaceId).firstOrNull;
                  }

                  if (focusedItem != null) {
                    initialCenter = LatLng(focusedItem.latitude, focusedItem.longitude);
                    initialZoom = (focusedItem is Hotel) ? 15.0 : 13.0;
                  }

                  final placeMarkers = places.map((place) {
                    final isFocused = place.id == widget.focusedPlaceId;
                    return Marker(
                      point: LatLng(place.latitude, place.longitude),
                      width: 60,
                      height: 60,
                      child: GestureDetector(
                        onTap: () => _showPlacePreview(context, place),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: isFocused ? AppColors.secondary : AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: (isFocused ? AppColors.secondary : AppColors.primary).withAlpha(128),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Icon(
                                isFocused ? Icons.star : Icons.location_on,
                                color: Colors.white,
                                size: isFocused ? 28 : 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList();

                  final hotelMarkers = hotels.map((hotel) {
                    return Marker(
                      point: LatLng(hotel.latitude, hotel.longitude),
                      width: 50,
                      height: 50,
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Hotel: ${hotel.name}\n₹${hotel.pricePerNight.toInt()} / night")),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.blueAccent,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.hotel,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    );
                  }).toList();

                  return FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: initialCenter,
                      initialZoom: initialZoom,
                      minZoom: 3.0,
                      maxZoom: 18.0,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                        subdomains: const ['a', 'b', 'c', 'd'],
                        userAgentPackageName: 'com.india.tourism.app',
                      ),
                      MarkerLayer(
                        markers: [...placeMarkers, ...hotelMarkers],
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('Error: $err')),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          ),

          // Search Bar Overlay (Conceptual for now)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.surface,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => context.go('/home'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.white54, size: 20),
                        const SizedBox(width: 8),
                        Text("Search India Destinations...", style: TextStyle(color: Colors.white54)),
                      ],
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

  void _showPlacePreview(BuildContext context, Place place) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 220,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      place.name,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.star, color: AppColors.primary, size: 18),
                      const SizedBox(width: 4),
                      Text(place.rating.toString(), style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on, color: AppColors.primary, size: 16),
                  const SizedBox(width: 4),
                  Text(place.location, style: const TextStyle(color: Colors.grey)),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => context.pop(),
                      child: const Text("Close"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        context.pop();
                        context.push('/place/${place.id}');
                      },
                      child: const Text("View Details"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
