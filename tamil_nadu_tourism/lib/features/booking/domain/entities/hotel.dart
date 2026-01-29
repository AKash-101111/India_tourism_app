class Hotel {
  final String id;
  final String name;
  final String address;
  final double rating;
  final double pricePerNight;
  final String imageUrl;
  final List<String> amenities;
  final double latitude;
  final double longitude;

  const Hotel({
    required this.id,
    required this.name,
    required this.address,
    required this.rating,
    required this.pricePerNight,
    required this.imageUrl,
    required this.amenities,
    required this.latitude,
    required this.longitude,
  });

  factory Hotel.fromFirestore(Map<String, dynamic> json, String id) {
    return Hotel(
      id: id,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      pricePerNight: (json['pricePerNight'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] ?? '',
      amenities: List<String>.from(json['amenities'] ?? []),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'address': address,
      'rating': rating,
      'pricePerNight': pricePerNight,
      'imageUrl': imageUrl,
      'amenities': amenities,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
