import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tamil_nadu_tourism/features/booking/domain/entities/hotel.dart';

class HotelsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const List<Hotel> _mockHotels = [
    Hotel(
      id: 'h1',
      name: 'Taj Palace',
      address: 'New Delhi',
      pricePerNight: 25000,
      rating: 4.9,
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=1000',
      amenities: ['Spa', 'Pool', 'Fine Dining'],
      latitude: 28.5947,
      longitude: 77.1722,
    ),
    Hotel(
      id: 'h2',
      name: 'ITC Grand Chola',
      address: 'Chennai, Tamil Nadu',
      pricePerNight: 15000,
      rating: 4.8,
      imageUrl: 'https://images.unsplash.com/photo-1551882547-ff43c63efe81?q=80&w=1000',
      amenities: ['Heritage', 'Luxury', 'Pool'],
      latitude: 13.0116,
      longitude: 80.2207,
    ),
    Hotel(
      id: 'h3',
      name: 'Oberoi Udaivilas',
      address: 'Udaipur, Rajasthan',
      pricePerNight: 45000,
      rating: 4.9,
      imageUrl: 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=1000',
      amenities: ['Lake View', 'Spa', 'Royal'],
      latitude: 24.5796,
      longitude: 73.6733,
    ),
    Hotel(
      id: 'h4',
      name: 'The Leela Palace',
      address: 'Bengaluru, Karnataka',
      pricePerNight: 18000,
      rating: 4.7,
      imageUrl: 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?q=80&w=1000',
      amenities: ['Garden', 'Luxury', 'Pool'],
      latitude: 12.9606,
      longitude: 77.6484,
    ),
    Hotel(
      id: 'h5',
      name: 'Vivanta by Taj',
      address: 'Madurai, Tamil Nadu',
      pricePerNight: 9000,
      rating: 4.6,
      imageUrl: 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?q=80&w=1000',
      amenities: ['Temple View', 'Pool', 'Fine Dining'],
      latitude: 9.9366,
      longitude: 78.1404,
    ),
  ];

  Future<List<Hotel>> getHotels() async {
    try {
      final snapshot = await _firestore.collection('hotels').limit(20).get();
      if (snapshot.docs.isEmpty) return _mockHotels;
      return snapshot.docs.map((doc) => Hotel.fromFirestore(doc.data(), doc.id)).toList();
    } catch (e) {
      return _mockHotels;
    }
  }

  Future<List<Hotel>> getHotelsNearPlace(double lat, double lng, {double radiusInKm = 50}) async {
    try {
      final snapshot = await _firestore.collection('hotels').get();
      final List<Hotel> allHotels = [];
      
      if (snapshot.docs.isNotEmpty) {
        allHotels.addAll(snapshot.docs.map((doc) => Hotel.fromFirestore(doc.data(), doc.id)));
      } else {
        allHotels.addAll(_mockHotels);
      }
      
      return allHotels.where((h) {
        final latDiff = (h.latitude - lat).abs();
        final lngDiff = (h.longitude - lng).abs();
        return latDiff < (radiusInKm / 111) && lngDiff < (radiusInKm / 111);
      }).toList();
    } catch (e) {
      return _mockHotels.where((h) {
        final latDiff = (h.latitude - lat).abs();
        final lngDiff = (h.longitude - lng).abs();
        return latDiff < (radiusInKm / 111) && lngDiff < (radiusInKm / 111);
      }).toList();
    }
  }
}

final hotelsRepositoryProvider = Provider<HotelsRepository>((ref) {
  return HotelsRepository();
});

final hotelsProvider = FutureProvider<List<Hotel>>((ref) async {
  final repo = ref.watch(hotelsRepositoryProvider);
  return repo.getHotels();
});

final nearbyHotelsProvider = FutureProvider.family<List<Hotel>, ({double lat, double lng})>((ref, pos) async {
  final repo = ref.watch(hotelsRepositoryProvider);
  return repo.getHotelsNearPlace(pos.lat, pos.lng);
});
