import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/place.dart';

class PlacesRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const List<Place> _mockPlaces = [
    Place(
      id: 'taj-mahal',
      name: 'Taj Mahal',
      location: 'Agra, Uttar Pradesh',
      category: 'Heritage',
      rating: 4.9,
      description: 'The Taj Mahal is an ivory-white marble mausoleum on the south bank of the Yamuna river in the Indian city of Agra.',
      imageUrl: 'https://images.unsplash.com/photo-1564507592333-c60657451ddc?q=80&w=1000',
      images: ['https://images.unsplash.com/photo-1564507592333-c60657451ddc?q=80&w=1000'],
      latitude: 27.1751,
      longitude: 78.0421,
    ),
    Place(
      id: 'marina-beach',
      name: 'Marina Beach',
      location: 'Chennai, Tamil Nadu',
      category: 'Beach',
      rating: 4.5,
      description: 'Marina Beach is a natural urban beach in Chennai, Tamil Nadu, India, along the Bay of Bengal.',
      imageUrl: 'https://images.unsplash.com/photo-1589183417472-3c06017ad3ca?q=80&w=1000',
      images: ['https://images.unsplash.com/photo-1589183417472-3c06017ad3ca?q=80&w=1000'],
      latitude: 13.0418,
      longitude: 80.2850,
    ),
    Place(
      id: 'meenakshi-temple',
      name: 'Meenakshi Temple',
      location: 'Madurai, Tamil Nadu',
      category: 'Temple',
      rating: 4.8,
      description: 'Historic Hindu temple located on the southern bank of the Vaigai River in the temple city of Madurai.',
      imageUrl: 'https://images.unsplash.com/photo-1517400508447-f8dd518b86db?q=80&w=1000',
      images: ['https://images.unsplash.com/photo-1517400508447-f8dd518b86db?q=80&w=1000'],
      latitude: 9.9195,
      longitude: 78.1193,
    ),
    Place(
      id: 'ooty-hills',
      name: 'Ooty Hill Station',
      location: 'Nilgiris, Tamil Nadu',
      category: 'Hill',
      rating: 4.7,
      description: 'Popular hill station in the Nilgiri Hills, known as the Queen of Hill Stations.',
      imageUrl: 'https://images.unsplash.com/photo-1590766940554-634a7ed41450?q=80&w=1000',
      images: ['https://images.unsplash.com/photo-1590766940554-634a7ed41450?q=80&w=1000'],
      latitude: 11.4102,
      longitude: 76.6950,
    ),
    Place(
      id: 'golden-temple',
      name: 'Golden Temple',
      location: 'Amritsar, Punjab',
      category: 'Temple',
      rating: 4.9,
      description: 'The Golden Temple, also known as Harmandir Sahib, is a Gurdwara located in the city of Amritsar.',
      imageUrl: 'https://images.unsplash.com/photo-1582510003544-2300b6ca803f?q=80&w=1000',
      images: ['https://images.unsplash.com/photo-1582510003544-2300b6ca803f?q=80&w=1000'],
      latitude: 31.6200,
      longitude: 74.8765,
    ),
    Place(
      id: 'hampi-ruins',
      name: 'Hampi Ruins',
      location: 'Hampi, Karnataka',
      category: 'Heritage',
      rating: 4.8,
      description: 'Ancient village in the south Indian state of Karnataka, known for its numerous temple complexes from the Vijayanagara Empire.',
      imageUrl: 'https://images.unsplash.com/photo-1572431441273-07f522b41073?q=80&w=1000',
      images: ['https://images.unsplash.com/photo-1572431441273-07f522b41073?q=80&w=1000'],
      latitude: 15.3350,
      longitude: 76.4600,
    ),
    Place(
      id: 'munnar-tea',
      name: 'Munnar Tea Gardens',
      location: 'Idukki, Kerala',
      category: 'Nature',
      rating: 4.7,
      description: 'Munnar is known for its rolling hills covered in emerald-green tea plantations.',
      imageUrl: 'https://images.unsplash.com/photo-1516738901171-8eb4fc13bd20?q=80&w=1000',
      images: ['https://images.unsplash.com/photo-1516738901171-8eb4fc13bd20?q=80&w=1000'],
      latitude: 10.0889,
      longitude: 77.0595,
    ),
    Place(
      id: 'brihadeeswarar',
      name: 'Brihadeeswarar Temple',
      location: 'Thanjavur, Tamil Nadu',
      category: 'Temple',
      rating: 4.9,
      description: 'UNESCO World Heritage Site, this 11th-century temple is an architectural marvel of the Chola era.',
      imageUrl: 'https://images.unsplash.com/photo-1621252179027-94459d278660?q=80&w=1000',
      images: ['https://images.unsplash.com/photo-1621252179027-94459d278660?q=80&w=1000'],
      latitude: 10.7828,
      longitude: 79.1318,
    ),
    Place(
      id: 'radhanagar-beach',
      name: 'Radhanagar Beach',
      location: 'Havelock, Andaman',
      category: 'Beach',
      rating: 4.9,
      description: 'Voted one of Asia\'s best beaches, known for its pristine white sand and turquoise waters.',
      imageUrl: 'https://images.unsplash.com/photo-1537953391147-f459c03281f9?q=80&w=1000',
      images: ['https://images.unsplash.com/photo-1537953391147-f459c03281f9?q=80&w=1000'],
      latitude: 12.0100,
      longitude: 92.9800,
    ),
    Place(
      id: 'shimla-mall',
      name: 'Shimla Mall Road',
      location: 'Shimla, Himachal Pradesh',
      category: 'Hill',
      rating: 4.6,
      description: 'The main shopping street and heart of the hill station of Shimla.',
      imageUrl: 'https://images.unsplash.com/photo-1626621341517-bbf3d9990a23?q=80&w=1000',
      images: ['https://images.unsplash.com/photo-1626621341517-bbf3d9990a23?q=80&w=1000'],
      latitude: 31.1048,
      longitude: 77.1734,
    ),
  ];

  Future<List<Place>> getFeaturedPlaces() async {
    try {
      final snapshot = await _firestore.collection('places').limit(10).get();
      if (snapshot.docs.isEmpty) return _mockPlaces;
      return snapshot.docs.map((doc) => Place.fromFirestore(doc.data(), doc.id)).toList();
    } catch (e) {
      return _mockPlaces;
    }
  }

  Future<List<Place>> getPlacesByCategory(String category) async {
    try {
      final snapshot = await _firestore
          .collection('places')
          .where('category', isEqualTo: category)
          .get();
      
      final results = snapshot.docs.map((doc) => Place.fromFirestore(doc.data(), doc.id)).toList();
      if (results.isEmpty) {
        return _mockPlaces.where((p) => p.category == category).toList();
      }
      return results;
    } catch (e) {
      return _mockPlaces.where((p) => p.category == category).toList();
    }
  }

  Future<List<Place>> searchPlaces(String query) async {
    try {
      final snapshot = await _firestore.collection('places').get();
      final List<Place> allPlaces = [];
      
      if (snapshot.docs.isNotEmpty) {
        allPlaces.addAll(snapshot.docs.map((doc) => Place.fromFirestore(doc.data(), doc.id)));
      } else {
        allPlaces.addAll(_mockPlaces);
      }
      
      final lowerQuery = query.toLowerCase();
      return allPlaces.where((p) => 
        p.name.toLowerCase().contains(lowerQuery) || 
        p.location.toLowerCase().contains(lowerQuery) ||
        p.category.toLowerCase().contains(lowerQuery)
      ).toList();
    } catch (e) {
      final lowerQuery = query.toLowerCase();
      return _mockPlaces.where((p) => 
        p.name.toLowerCase().contains(lowerQuery) || 
        p.location.toLowerCase().contains(lowerQuery)
      ).toList();
    }
  }
}

// Providers
final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  return PlacesRepository();
});

final featuredPlacesProvider = FutureProvider<List<Place>>((ref) async {
  final repository = ref.watch(placesRepositoryProvider);
  return repository.getFeaturedPlaces();
});

final categoryPlacesProvider = FutureProvider.family<List<Place>, String>((ref, category) async {
  final repository = ref.watch(placesRepositoryProvider);
  return repository.getPlacesByCategory(category);
});
