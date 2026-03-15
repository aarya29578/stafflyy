import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire2/geoflutterfire2.dart';

class LocationService {
  static final GeoFlutterFire geo = GeoFlutterFire();

  /// Check if location services are enabled
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Check location permission status
  static Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Request location permission with proper dialogs
  static Future<bool> requestLocationPermission(BuildContext context) async {
    // Check if location service is enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (context.mounted) {
        await _showLocationServiceDialog(context);
      }
      return false;
    }

    // Check permission status
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        if (context.mounted) {
          await _showPermissionDeniedDialog(context);
        }
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (context.mounted) {
        await _showPermanentlyDeniedDialog(context);
      }
      return false;
    }

    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  /// Get current location
  static Future<Position?> getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return position;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  /// Save worker location to Firestore with geohash
  static Future<void> saveWorkerLocation({
    required String workerId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final GeoFirePoint point = geo.point(
        latitude: latitude,
        longitude: longitude,
      );

      await FirebaseFirestore.instance
          .collection('workers')
          .doc(workerId)
          .update({
            'location': {'latitude': latitude, 'longitude': longitude},
            'geohash': point.hash,
            'geopoint': point.geoPoint,
            'lastUpdated': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      print('Error saving worker location: $e');
      rethrow;
    }
  }

  /// Save restaurant location to Firestore with geohash
  static Future<void> saveRestaurantLocation({
    required String restaurantId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final GeoFirePoint point = geo.point(
        latitude: latitude,
        longitude: longitude,
      );

      await FirebaseFirestore.instance
          .collection('restaurants')
          .doc(restaurantId)
          .update({
            'location': {'latitude': latitude, 'longitude': longitude},
            'geohash': point.hash,
            'geopoint': point.geoPoint,
            'lastUpdated': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      print('Error saving restaurant location: $e');
      rethrow;
    }
  }

  /// Calculate distance between two points in kilometers
  static double calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    double distanceInMeters = Geolocator.distanceBetween(
      lat1,
      lon1,
      lat2,
      lon2,
    );
    return distanceInMeters / 1000; // Convert to kilometers
  }

  // Private dialog methods

  static Future<void> _showLocationServiceDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Service Disabled'),
        content: const Text(
          'Location services are disabled. Please enable location services to use this feature.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.openLocationSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  static Future<void> _showPermissionDeniedDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'Staffly needs your location to:\n\n'
          '• Show you nearby shift opportunities\n'
          '• Help restaurants find available workers nearby\n'
          '• Provide accurate distance calculations\n\n'
          'Your location is only used when you\'re available for work.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Not Now'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // Request again
              await Geolocator.requestPermission();
            },
            child: const Text('Allow'),
          ),
        ],
      ),
    );
  }

  static Future<void> _showPermanentlyDeniedDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'Location permission has been permanently denied.\n\n'
          'Please enable location permission in app settings to use this feature.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
}
