import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'location_service.dart';

class NearbyWorkersService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get nearby available workers — direct Firestore query, no geo library
  static Stream<List<Map<String, dynamic>>> getNearbyWorkers({
    required double centerLat,
    required double centerLon,
    double radiusInKm = 5.0,
    double? minRating,
    List<String>? blockedWorkerIds,
  }) {
    try {
      return _firestore
          .collection('workers')
          .where('isAvailable', isEqualTo: true)
          .snapshots()
          .map((snapshot) {
        final List<Map<String, dynamic>> workers = [];

        for (final doc in snapshot.docs) {
          final data = doc.data();
          final workerId = doc.id;

          if (data['isAvailable'] != true) continue;
          if (blockedWorkerIds != null && blockedWorkerIds.contains(workerId)) continue;
          if (minRating != null) {
            final rating = (data['rating'] as num?)?.toDouble() ?? 0.0;
            if (rating < minRating) continue;
          }

          double? wLat;
          double? wLng;
          final dynamic loc = data['location'];
          if (loc is GeoPoint) {
            wLat = loc.latitude;
            wLng = loc.longitude;
          } else if (loc is Map) {
            wLat = (loc['latitude'] as num?)?.toDouble() ?? (loc['lat'] as num?)?.toDouble();
            wLng = (loc['longitude'] as num?)?.toDouble() ?? (loc['lng'] as num?)?.toDouble();
          }

          double? distance;
          if (wLat != null && wLng != null) {
            distance = LocationService.calculateDistance(
              lat1: centerLat, lon1: centerLon, lat2: wLat, lon2: wLng);
          }

          workers.add({
            'id': workerId,
            'name': data['fullName'] ?? data['name'] ?? 'Unknown',
            'role': data['role'] ?? 'Worker',
            'rating': (data['rating'] as num?)?.toDouble() ?? 0.0,
            'totalJobs': data['totalJobs'] ?? 0,
            'hourlyRate': (data['hourlyRate'] as num?)?.toDouble() ?? 0.0,
            'photoUrl': data['photoUrl'],
            'phone': data['phone'],
            'location': data['location'],
            'distance': distance ?? 0.0,
            'isAvailable': true,
            'skills': data['skills'] ?? [],
          });
        }

        workers.sort((a, b) =>
            (a['distance'] as double).compareTo(b['distance'] as double));
        return workers;
      });
    } catch (e) {
      print('Error getting nearby workers: $e');
      return Stream.value([]);
    }
  }

  /// Get a single worker's details by ID
  static Future<Map<String, dynamic>?> getWorkerDetails(String workerId) async {
    try {
      final doc = await _firestore.collection('workers').doc(workerId).get();

      if (!doc.exists) return null;

      final data = doc.data()!;
      return {
        'id': doc.id,
        ...data,
      };
    } catch (e) {
      print('Error getting worker details: $e');
      return null;
    }
  }

  /// Get blocked worker IDs for the current restaurant
  static Future<List<String>> getBlockedWorkerIds(String restaurantId) async {
    try {
      final doc =
          await _firestore.collection('restaurants').doc(restaurantId).get();

      if (!doc.exists) return [];

      final data = doc.data();
      final blocked = data?['blockedWorkers'] as List?;

      return blocked?.map((e) => e.toString()).toList() ?? [];
    } catch (e) {
      print('Error getting blocked workers: $e');
      return [];
    }
  }

  /// Check if location permission is granted and get current position
  static Future<Position?> getCurrentRestaurantLocation() async {
    try {
      final permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await LocationService.getCurrentLocation();
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }
}
