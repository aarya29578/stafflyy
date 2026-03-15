import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class WorkerStateProvider extends ChangeNotifier {
  // ─── Visibility / location ──────────────────────────────────────────────
  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;

  StreamSubscription<Position>? _locationSub;
  DateTime? _lastWriteAt; // throttle guard

  /// Called once when the home screen is mounted to sync local state with
  /// whatever is currently stored in Firestore.
  Future<void> loadVisibilityFromFirestore() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('workers')
          .doc(uid)
          .get();
      if (doc.exists) {
        final visible = doc.data()?['isVisible'] as bool? ?? false;
        _isAvailable = visible;
        notifyListeners();
        // If already visible, restore location stream AND re-write location
        // (it may have been null from a previous session).
        if (visible) {
          debugPrint(
            '[WorkerState] Already visible on load — restoring location',
          );
          await setAvailability(true);
        }
      }
    } catch (e) {
      debugPrint('WorkerStateProvider.loadVisibilityFromFirestore error: $e');
    }
  }

  /// Toggle visibility. When turning ON, immediately fetches GPS and writes
  /// isVisible + location in one merged set so the restaurant map sees the
  /// marker without waiting for the stream's first event.
  Future<void> setAvailability(bool available) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      debugPrint('[WorkerState] setAvailability: uid is null, aborting');
      return;
    }

    debugPrint('[WorkerState] setAvailability($available) uid=$uid');
    _isAvailable = available;
    notifyListeners();

    if (!available) {
      // ── Toggle OFF ───────────────────────────────────────────────────────
      _stopLocationStream();
      try {
        await FirebaseFirestore.instance.collection('workers').doc(uid).set({
          'isVisible': false,
          'lastSeen': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        debugPrint('[WorkerState] ✅ Marked isVisible=false in Firestore');
      } catch (e) {
        debugPrint('[WorkerState] ❌ isVisible=false write error: $e');
      }
      return;
    }

    // ── Toggle ON ─────────────────────────────────────────────────────────
    // Step 1: check location service enabled
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    debugPrint('[WorkerState] Location service enabled: $serviceEnabled');

    // Step 2: request permission
    debugPrint('[WorkerState] Checking location permission…');
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    debugPrint('[WorkerState] Permission result: $perm');

    if (!serviceEnabled) {
      debugPrint(
        '[WorkerState] ⚠️ Location service OFF — writing isVisible only, stream will retry',
      );
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      debugPrint(
        '[WorkerState] ❌ Permission denied ($perm) — writing isVisible only',
      );
    }

    // Step 3: get position using fastest method first
    Position? pos;
    if (serviceEnabled &&
        perm != LocationPermission.denied &&
        perm != LocationPermission.deniedForever) {
      // 3a — last-known (zero latency)
      try {
        pos = await Geolocator.getLastKnownPosition();
        if (pos != null) {
          debugPrint(
            '[WorkerState] ✅ Last-known → lat=${pos.latitude}, lng=${pos.longitude}',
          );
        }
      } catch (e) {
        debugPrint('[WorkerState] getLastKnownPosition error: $e');
      }

      // 3b — network/cell location (LocationAccuracy.lowest = fastest, ~1s)
      if (pos == null) {
        try {
          debugPrint(
            '[WorkerState] Trying network location (accuracy=lowest, timeout=8s)…',
          );
          pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.lowest,
          ).timeout(const Duration(seconds: 8));
          debugPrint(
            '[WorkerState] ✅ Network pos → lat=${pos.latitude}, lng=${pos.longitude}',
          );
        } catch (e) {
          debugPrint('[WorkerState] Network location failed: $e');
        }
      }

      // 3c — reduced accuracy GPS (timeout=20s)
      if (pos == null) {
        try {
          debugPrint(
            '[WorkerState] Trying GPS location (accuracy=medium, timeout=20s)…',
          );
          pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
          ).timeout(const Duration(seconds: 20));
          debugPrint(
            '[WorkerState] ✅ GPS pos → lat=${pos.latitude}, lng=${pos.longitude}',
          );
        } catch (e) {
          debugPrint('[WorkerState] GPS location failed: $e');
        }
      }
    }

    // Step 4: write to Firestore — always write isVisible; include location only when available
    final Map<String, dynamic> payload = {
      'isVisible': true,
      'lastSeen': FieldValue.serverTimestamp(),
    };
    if (pos != null) {
      payload['location'] = {
        'latitude': pos.latitude,
        'longitude': pos.longitude,
      };
    }
    debugPrint(
      '[WorkerState] Writing Firestore payload → isVisible=true, location=${pos != null ? "{lat=${pos.latitude}, lng=${pos.longitude}}" : "NOT INCLUDED — GPS unavailable"}',
    );
    try {
      await FirebaseFirestore.instance
          .collection('workers')
          .doc(uid)
          .set(payload, SetOptions(merge: true));
      debugPrint(
        '[WorkerState] ✅ Firestore write OK (location included: ${pos != null})',
      );
      // Reset throttle so that the stream's first event writes location immediately
      _lastWriteAt = pos != null ? DateTime.now() : null;
    } catch (e) {
      debugPrint('[WorkerState] ❌ Firestore write error: $e');
    }

    // Step 5: start continuous stream — first event will write location if initial GPS was null
    _startLocationStream(uid);
  }

  void _startLocationStream(String uid) {
    _locationSub?.cancel();
    _checkAndStream(
      uid,
    ); // fire-and-forget: permission already checked in setAvailability
  }

  Future<void> _checkAndStream(String uid) async {
    // Permission was already verified in setAvailability; double-check silently.
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      debugPrint(
        '[WorkerState] Stream: permission not available, stream not started',
      );
      return;
    }

    const settings = LocationSettings(
      accuracy: LocationAccuracy.low, // low = network+GPS, faster first fix
      distanceFilter: 10, // metres
    );

    debugPrint('[WorkerState] Starting continuous location stream');
    _locationSub = Geolocator.getPositionStream(
      locationSettings: settings,
    ).listen((Position pos) => _onPosition(uid, pos));
  }

  void _onPosition(String uid, Position pos) {
    // Throttle: write at most once every 10 seconds
    final now = DateTime.now();
    if (_lastWriteAt != null && now.difference(_lastWriteAt!).inSeconds < 10) {
      debugPrint('[WorkerState] Throttle — skipping stream write');
      return;
    }
    _lastWriteAt = now;

    debugPrint(
      '[WorkerState] Stream update → lat=${pos.latitude}, lng=${pos.longitude}',
    );

    FirebaseFirestore.instance
        .collection('workers')
        .doc(uid)
        .set({
          'location': {'latitude': pos.latitude, 'longitude': pos.longitude},
          'lastSeen': FieldValue.serverTimestamp(),
          'isVisible': true,
        }, SetOptions(merge: true))
        .then((_) => debugPrint('[WorkerState] ✅ Stream location written OK'))
        .catchError((e) {
          debugPrint('[WorkerState] ❌ Stream location write error: $e');
        });
  }

  void _stopLocationStream() {
    _locationSub?.cancel();
    _locationSub = null;
    _lastWriteAt = null;
  }

  @override
  void dispose() {
    _stopLocationStream();
    super.dispose();
  }

  // Job Status Management
  final Map<int, JobStatus> _jobStatuses = {};

  JobStatus getJobStatus(int jobId) {
    return _jobStatuses[jobId] ?? JobStatus.available;
  }

  void acceptJob(int jobId, DateTime acceptedAt) {
    _jobStatuses[jobId] = JobStatus.accepted;
    _jobAcceptedTimes[jobId] = acceptedAt;
    notifyListeners();
  }

  void markArrived(int jobId, DateTime arrivedAt) {
    _jobStatuses[jobId] = JobStatus.arrived;
    _jobArrivedTimes[jobId] = arrivedAt;
    notifyListeners();
  }

  void completeJob(int jobId, DateTime completedAt) {
    _jobStatuses[jobId] = JobStatus.completed;
    _jobCompletedTimes[jobId] = completedAt;
    notifyListeners();
  }

  void cancelJob(int jobId, String reason, DateTime cancelledAt) {
    _jobStatuses[jobId] = JobStatus.cancelled;
    _jobCancellationReasons[jobId] = reason;
    _jobCancelledTimes[jobId] = cancelledAt;
    notifyListeners();
  }

  // Job timestamps
  final Map<int, DateTime> _jobAcceptedTimes = {};
  final Map<int, DateTime> _jobArrivedTimes = {};
  final Map<int, DateTime> _jobCompletedTimes = {};
  final Map<int, DateTime> _jobCancelledTimes = {};

  DateTime? getAcceptedTime(int jobId) => _jobAcceptedTimes[jobId];
  DateTime? getArrivedTime(int jobId) => _jobArrivedTimes[jobId];
  DateTime? getCompletedTime(int jobId) => _jobCompletedTimes[jobId];
  DateTime? getCancelledTime(int jobId) => _jobCancelledTimes[jobId];

  // Cancellation reasons
  final Map<int, String> _jobCancellationReasons = {};
  String? getCancellationReason(int jobId) => _jobCancellationReasons[jobId];

  // Get jobs by status
  List<int> getJobsByStatus(JobStatus status) {
    return _jobStatuses.entries
        .where((entry) => entry.value == status)
        .map((entry) => entry.key)
        .toList();
  }

  // Notifications
  final List<WorkerNotification> _notifications = [
    WorkerNotification(
      id: 1,
      title: 'Welcome to Staffly!',
      message: 'Complete your profile to start getting shift offers',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
      type: NotificationType.system,
    ),
    WorkerNotification(
      id: 2,
      title: 'New Shift Posted',
      message: 'Server position at Pizza Palace - ₹18/hr',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: false,
      type: NotificationType.jobAlert,
    ),
  ];

  List<WorkerNotification> get notifications => _notifications;
  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  void markNotificationAsRead(int notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void addNotification(WorkerNotification notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }

  // Worker Rating
  double _averageRating = 4.7;
  int _completedJobsCount = 23;

  double get averageRating => _averageRating;
  int get completedJobsCount => _completedJobsCount;

  // Earnings
  double getTodayEarnings() {
    final today = DateTime.now();
    return _jobCompletedTimes.entries
            .where(
              (entry) =>
                  entry.value.year == today.year &&
                  entry.value.month == today.month &&
                  entry.value.day == today.day,
            )
            .length *
        18.0; // Mock $18 per job
  }

  double getWeeklyEarnings() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    return _jobCompletedTimes.entries
            .where((entry) => entry.value.isAfter(weekStart))
            .length *
        18.0;
  }

  double getMonthlyEarnings() {
    final now = DateTime.now();
    return _jobCompletedTimes.entries
            .where(
              (entry) =>
                  entry.value.year == now.year &&
                  entry.value.month == now.month,
            )
            .length *
        18.0;
  }

  List<EarningEntry> getEarningsHistory() {
    return _jobCompletedTimes.entries.map((entry) {
      return EarningEntry(
        jobId: entry.key,
        jobTitle: 'Server - Shift #${entry.key}',
        amount: 18.0,
        date: entry.value,
        duration: '4 hours',
      );
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }
}

enum JobStatus { available, accepted, arrived, completed, cancelled }

enum NotificationType {
  system,
  jobAlert,
  jobAccepted,
  jobCancelled,
  jobCompleted,
  payment,
}

class WorkerNotification {
  final int id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final NotificationType type;

  WorkerNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.isRead,
    required this.type,
  });

  WorkerNotification copyWith({
    int? id,
    String? title,
    String? message,
    DateTime? timestamp,
    bool? isRead,
    NotificationType? type,
  }) {
    return WorkerNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
    );
  }
}

class EarningEntry {
  final int jobId;
  final String jobTitle;
  final double amount;
  final DateTime date;
  final String duration;

  EarningEntry({
    required this.jobId,
    required this.jobTitle,
    required this.amount,
    required this.date,
    required this.duration,
  });
}
