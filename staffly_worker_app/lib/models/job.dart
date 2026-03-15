class Job {
  final String id;
  final String restaurantName;
  final String restaurantEmoji;
  final String position;
  final String description;
  final double hourlyRate;
  final double rating;
  final String distanceInMiles;
  final DateTime startTime;
  final DateTime endTime;
  final int durationInHours;
  final List<String> requirements;
  final List<String> tags;
  final String status; // available, filled, expired
  final bool isUrgent;
  final String imageUrl;
  final double latitude;
  final double longitude;

  Job({
    required this.id,
    required this.restaurantName,
    required this.restaurantEmoji,
    required this.position,
    required this.description,
    required this.hourlyRate,
    required this.rating,
    required this.distanceInMiles,
    required this.startTime,
    required this.endTime,
    required this.durationInHours,
    required this.requirements,
    required this.tags,
    required this.status,
    required this.isUrgent,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] ?? '',
      restaurantName: json['restaurantName'] ?? '',
      restaurantEmoji: json['restaurantEmoji'] ?? '🍽️',
      position: json['position'] ?? '',
      description: json['description'] ?? '',
      hourlyRate: json['hourlyRate'] is num
          ? (json['hourlyRate'] as num).toDouble()
          : double.tryParse(json['hourlyRate']?.toString() ?? '') ?? 0.0,
      rating: json['rating'] is num
          ? (json['rating'] as num).toDouble()
          : double.tryParse(json['rating']?.toString() ?? '') ?? 0.0,
      distanceInMiles: json['distanceInMiles']?.toString() ?? '0.0',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'].toString())
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'].toString())
          : DateTime.now(),
      durationInHours: json['durationInHours'] is int
          ? json['durationInHours']
          : int.tryParse(json['durationInHours']?.toString() ?? '') ?? 0,
      requirements: List<String>.from(json['requirements'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      status: json['status']?.toString() ?? 'available',
      isUrgent: json['isUrgent'] is bool
          ? json['isUrgent']
          : json['isUrgent']?.toString() == 'true',
      imageUrl: json['imageUrl']?.toString() ?? '',
      latitude: json['latitude'] is num
          ? (json['latitude'] as num).toDouble()
          : double.tryParse(json['latitude']?.toString() ?? '') ?? 0.0,
      longitude: json['longitude'] is num
          ? (json['longitude'] as num).toDouble()
          : double.tryParse(json['longitude']?.toString() ?? '') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantName': restaurantName,
      'restaurantEmoji': restaurantEmoji,
      'position': position,
      'description': description,
      'hourlyRate': hourlyRate,
      'rating': rating,
      'distanceInMiles': distanceInMiles,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'durationInHours': durationInHours,
      'requirements': requirements,
      'tags': tags,
      'status': status,
      'isUrgent': isUrgent,
      'imageUrl': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
