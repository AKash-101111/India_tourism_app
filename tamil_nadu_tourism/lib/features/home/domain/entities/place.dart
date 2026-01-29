class Place {
  final String id;
  final String name;
  final String description;
  final String location;
  final String imageUrl;
  final double rating;
  final String category; // Temple, Hill, Beach, Heritage, Nature
  final List<String> images;
  final String crowdLevel; // Low, Medium, High
  final String openingTime;
  final String closingTime;
  final String bestTime;
  final String timings;
  final Map<String, dynamic> weather;
  final double latitude;
  final double longitude;

  const Place({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.category,
    required this.images,
    this.crowdLevel = "Medium",
    this.openingTime = "9:00 AM",
    this.closingTime = "6:00 PM",
    this.bestTime = "Nov - Feb",
    this.timings = "9:00 AM - 6:00 PM",
    this.weather = const {'temp': '28°C', 'condition': 'Sunny'},
    this.latitude = 0.0,
    this.longitude = 0.0,
  });

  factory Place.fromFirestore(Map<String, dynamic> json, String id) {
    return Place(
      id: id,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? 'Nature',
      images: List<String>.from(json['images'] ?? []),
      crowdLevel: json['crowdLevel'] ?? "Medium",
      openingTime: json['openingTime'] ?? "9:00 AM",
      closingTime: json['closingTime'] ?? "6:00 PM",
      bestTime: json['bestTime'] ?? "Nov - Feb",
      timings: json['timings'] ?? "9:00 AM - 6:00 PM",
      weather: Map<String, dynamic>.from(json['weather'] ?? {'temp': '28°C', 'condition': 'Sunny'}),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'location': location,
      'imageUrl': imageUrl,
      'rating': rating,
      'category': category,
      'images': images,
      'crowdLevel': crowdLevel,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'bestTime': bestTime,
      'timings': timings,
      'weather': weather,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
