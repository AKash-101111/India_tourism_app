import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:tamil_nadu_tourism/features/home/data/repositories/places_repository.dart';
import 'package:tamil_nadu_tourism/features/home/presentation/widgets/category_selector.dart';
import 'package:tamil_nadu_tourism/features/home/presentation/widgets/featured_place_card.dart';
import 'package:tamil_nadu_tourism/features/home/presentation/widgets/place_list_item.dart';
import 'package:tamil_nadu_tourism/core/theme/app_colors.dart';
import 'package:tamil_nadu_tourism/core/theme/app_text_styles.dart';
import 'package:tamil_nadu_tourism/features/authentication/presentation/providers/auth_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final featuredPlacesAsync = ref.watch(featuredPlacesProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Good Morning,", style: AppTextStyles.bodyLarge),
                        Text("Explore India", style: AppTextStyles.displayLarge.copyWith(fontSize: 24)),
                      ],
                    ),
                    Consumer(
                      builder: (context, ref, child) {
                        final user = ref.watch(authStateProvider).value;
                        return CircleAvatar(
                          radius: 24,
                          backgroundImage: NetworkImage(user?.photoURL ?? 'https://i.pravatar.cc/150?img=3'),
                        );
                      },
                    ),
                  ],
                ),
              ).animate().fade().slideY(),
              
              const SizedBox(height: 10),
              
              // Search Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  style: AppTextStyles.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: "Find places to visit...",
                    hintStyle: TextStyle(color: AppColors.textSecondary),
                    icon: Icon(Icons.search, color: AppColors.textSecondary),
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ).animate().fade(delay: 200.ms),
              
              const SizedBox(height: 24),
              
              // Categories
              CategorySelector(onCategorySelected: (category) {
                setState(() {
                  _selectedCategory = category;
                });
              }).animate().fade(delay: 300.ms).slideX(),
              
              const SizedBox(height: 24),
              
              // Featured Section
              if (_searchQuery.isEmpty && _selectedCategory == 'All') ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Featured Places", style: AppTextStyles.displayMedium.copyWith(fontSize: 20)),
                      Text("See All", style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
                    ],
                  ),
                ).animate().fade(delay: 400.ms),
                
                const SizedBox(height: 16),
                
                 SizedBox(
                  height: 320,
                  child: featuredPlacesAsync.when(
                    data: (places) => ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(left: 20),
                      itemCount: places.length,
                      itemBuilder: (context, index) {
                        return FeaturedPlaceCard(
                          place: places[index],
                          onTap: () {
                             context.push('/place/${places[index].id}');
                          },
                        );
                      },
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text("Error: $err")),
                  ),
                ).animate().fade(delay: 500.ms),
                
                const SizedBox(height: 24),
              ],
              
              // All Places (Filtered)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  _searchQuery.isNotEmpty 
                      ? "Search Results" 
                      : (_selectedCategory == 'All' ? "Popular Destinations" : "$_selectedCategory Destinations"), 
                  style: AppTextStyles.displayMedium.copyWith(fontSize: 20)
                ),
              ),
              
              const SizedBox(height: 16),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: featuredPlacesAsync.when(
                  data: (places) {
                    final filteredPlaces = places.where((p) {
                      final matchesCategory = _selectedCategory == 'All' || p.category == _selectedCategory;
                      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                                          p.location.toLowerCase().contains(_searchQuery.toLowerCase());
                      return matchesCategory && matchesSearch;
                    }).toList();
                    
                    if (filteredPlaces.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Center(child: Column(
                          children: [
                            const Icon(Icons.search_off, size: 48, color: AppColors.textSecondary),
                            const SizedBox(height: 16),
                            Text("No places found for your search.", style: AppTextStyles.bodyMedium),
                          ],
                        )),
                      );
                    }

                    return Column(
                      children: filteredPlaces.map((place) => PlaceListItem(
                        place: place,
                        onTap: () => context.push('/place/${place.id}'),
                      )).toList(),
                    );
                  },
                  loading: () => const SizedBox(),
                  error: (err, stack) => const SizedBox(),
                ),
              ).animate().fade(delay: 600.ms),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1) context.push('/map');
          if (index == 2) context.push('/saved');
          if (index == 3) context.push('/profile');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: "Map"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Saved"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
