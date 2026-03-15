class SimpleJobStatusManager {
  static final SimpleJobStatusManager _instance =
      SimpleJobStatusManager._internal();

  factory SimpleJobStatusManager() {
    return _instance;
  }

  SimpleJobStatusManager._internal();

  // Job status: id -> status
  final Map<int, String> _jobStatuses = {
    0: 'Accepted', // Pizza Paradiso - Today 6:00 PM
    1: 'Accepted', // Morning Brew - Tomorrow 7:00 AM
    2: 'Accepted', // Burger & Co. - Today 5:00 PM
    3: 'Accepted', // Noodle House - Tomorrow 11:00 AM
    4: 'Accepted', // Fresh & Fit - Tomorrow 6:00 AM
    5: 'Accepted', // Tony's Pizza - Today 4:00 PM
    6: 'Accepted', // Taco Tuesday - Today 3:00 PM
    7: 'Accepted', // Sweet Dreams Bakery - Tomorrow 5:00 AM
    8: 'Rejected by Restaurant', // Steakhouse Prime
    9: 'Rejected by You', // Pasta Palace
    10: 'Rejected by Restaurant', // Sushi Spot
    11: 'Rejected by You', // Burrito Boulevard
    12: 'Available',
    13: 'Available',
    14: 'Available',
  };

  String getStatus(int jobId) => _jobStatuses[jobId] ?? 'Available';

  void setStatus(int jobId, String status) {
    _jobStatuses[jobId] = status;
  }

  List<int> getUpcomingShiftJobIds() {
    return _jobStatuses.entries
        .where((e) => e.value == 'Accepted')
        .map((e) => e.key)
        .toList();
  }

  List<int> getAvailableJobIds() {
    return _jobStatuses.entries
        .where((e) => e.value == 'Available')
        .map((e) => e.key)
        .toList();
  }

  Map<int, String> getAllJobs() => _jobStatuses;

  void reset() {
    _jobStatuses.forEach((key, value) {
      _jobStatuses[key] = 'Available';
    });
  }
}
