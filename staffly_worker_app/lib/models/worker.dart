import 'package:cloud_firestore/cloud_firestore.dart';

class Worker {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String address;
  final String profileImageUrl;
  final double rating;
  final int shiftsCompleted;
  final String status; // online, offline
  final bool isVerified;
  final bool profileCompleted;
  final DateTime createdAt;
  final String bio;
  final List<String> skills;

  Worker({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.city = '',
    this.address = '',
    required this.profileImageUrl,
    required this.rating,
    required this.shiftsCompleted,
    required this.status,
    required this.isVerified,
    this.profileCompleted = false,
    required this.createdAt,
    required this.bio,
    required this.skills,
  });

  factory Worker.fromJson(Map<String, dynamic> json) {
    DateTime parsedCreatedAt;
    final rawCreatedAt = json['createdAt'];
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      parsedCreatedAt = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    } else {
      parsedCreatedAt = DateTime.now();
    }

    return Worker(
      id: json['uid'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      profileImageUrl: json['profileImageUrl'] ?? '',
      rating: json['rating'] is num
          ? (json['rating'] as num).toDouble()
          : double.tryParse(json['rating']?.toString() ?? '') ?? 0.0,
      shiftsCompleted: json['shiftsCompleted'] is int
          ? json['shiftsCompleted']
          : int.tryParse(json['shiftsCompleted']?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? 'offline',
      isVerified: json['isVerified'] is bool
          ? json['isVerified']
          : json['isVerified']?.toString() == 'true',
      profileCompleted: json['profileCompleted'] is bool
          ? json['profileCompleted']
          : json['profileCompleted']?.toString() == 'true',
      createdAt: parsedCreatedAt,
      bio: json['bio'] ?? '',
      skills: List<String>.from(json['skills'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': id,
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'city': city,
      'address': address,
      'profileImageUrl': profileImageUrl,
      'rating': rating,
      'shiftsCompleted': shiftsCompleted,
      'status': status,
      'isVerified': isVerified,
      'profileCompleted': profileCompleted,
      'createdAt': createdAt.toIso8601String(),
      'bio': bio,
      'skills': skills,
    };
  }

  Worker copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? city,
    String? address,
    String? profileImageUrl,
    double? rating,
    int? shiftsCompleted,
    String? status,
    bool? isVerified,
    bool? profileCompleted,
    DateTime? createdAt,
    String? bio,
    List<String>? skills,
  }) {
    return Worker(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      address: address ?? this.address,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      rating: rating ?? this.rating,
      shiftsCompleted: shiftsCompleted ?? this.shiftsCompleted,
      status: status ?? this.status,
      isVerified: isVerified ?? this.isVerified,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      createdAt: createdAt ?? this.createdAt,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
    );
  }
}
