class FirebaseConfig {
  // Add your Firebase config here
  // This will be configured during Firebase setup
}

class AppConstants {
  static const String appName = 'Staffly Worker App';
  static const String appVersion = '1.0.0';

  // API endpoints
  static const String baseUrl = 'https://api.staffly.app';

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);

  // Pagination
  static const int pageSize = 20;

  // Availability slots
  static const List<String> availabilitySlots = [
    '08:00 - 12:00',
    '12:00 - 16:00',
    '16:00 - 20:00',
    '20:00 - 00:00',
  ];
}
