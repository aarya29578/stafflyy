import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RestaurantStateProvider extends ChangeNotifier {
  // Branch approval listener
  StreamSubscription<QuerySnapshot>? _branchApprovalSub;
  final Map<String, String> _branchApprovalStates = {};

  RestaurantStateProvider() {
    _listenToBranchApprovals();
  }

  void _listenToBranchApprovals() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _branchApprovalSub = FirebaseFirestore.instance
        .collection('branches')
        .where('ownerId', isEqualTo: user.uid)
        .snapshots()
        .listen((snapshot) {
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.modified) {
          final data = change.doc.data() as Map<String, dynamic>;
          final branchId = change.doc.id;
          final newStatus = (data['approvalStatus'] as String? ?? 'pending');
          final previousStatus = _branchApprovalStates[branchId];
          final branchName = (data['name'] as String? ?? 'Your branch');

          // Only fire notification when status actually changes from previous known state
          if (previousStatus != null && previousStatus != newStatus) {
            if (newStatus == 'approved') {
              addNotification(RestaurantNotification(
                id: DateTime.now().millisecondsSinceEpoch,
                title: 'Branch Approved!',
                message:
                    '$branchName has been approved by admin. You can now post shifts on this branch.',
                timestamp: DateTime.now(),
                isRead: false,
                type: RestaurantNotificationType.branchApproval,
              ));
            } else if (newStatus == 'rejected') {
              final reason =
                  data['rejectionReason'] as String? ?? 'No reason provided';
              addNotification(RestaurantNotification(
                id: DateTime.now().millisecondsSinceEpoch,
                title: 'Branch Rejected',
                message: '$branchName was rejected. Reason: $reason',
                timestamp: DateTime.now(),
                isRead: false,
                type: RestaurantNotificationType.branchApproval,
              ));
            }
          }
          _branchApprovalStates[branchId] = newStatus;
        } else if (change.type == DocumentChangeType.added) {
          final data = change.doc.data() as Map<String, dynamic>;
          _branchApprovalStates[change.doc.id] =
              data['approvalStatus'] as String? ?? 'pending';
        }
      }
    });
  }

  @override
  void dispose() {
    _branchApprovalSub?.cancel();
    super.dispose();
  }

  // Job Status Management
  final Map<int, RestaurantJobStatus> _jobStatuses = {};
  final Map<int, String?> _assignedWorkers = {};
  final Map<int, DateTime?> _workerArrivedTimes = {};
  final Map<int, DateTime?> _jobCompletedTimes = {};
  final Map<int, String?> _cancellationReasons = {};
  final Map<int, bool> _paymentStatuses = {};

  // Worker Ratings
  final Map<int, WorkerRating?> _workerRatings = {};

  RestaurantJobStatus getJobStatus(int jobId) {
    return _jobStatuses[jobId] ?? RestaurantJobStatus.open;
  }

  String? getAssignedWorker(int jobId) => _assignedWorkers[jobId];
  DateTime? getWorkerArrivedTime(int jobId) => _workerArrivedTimes[jobId];
  DateTime? getJobCompletedTime(int jobId) => _jobCompletedTimes[jobId];
  String? getCancellationReason(int jobId) => _cancellationReasons[jobId];
  bool isJobPaid(int jobId) => _paymentStatuses[jobId] ?? false;
  WorkerRating? getWorkerRating(int jobId) => _workerRatings[jobId];

  // Worker Application Management
  final Map<int, List<WorkerApplication>> _pendingApplications = {
    0: [
      WorkerApplication(
        workerId: 1,
        workerName: 'Sarah Johnson',
        role: 'Server',
        rating: 4.8,
        completedJobs: 86,
        distance: '3.1 mi away',
        appliedTime: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      WorkerApplication(
        workerId: 2,
        workerName: 'David Martinez',
        role: 'Server',
        rating: 4.6,
        completedJobs: 54,
        distance: '4.5 mi away',
        appliedTime: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ],
  };

  List<WorkerApplication> getPendingApplications(int jobId) {
    return _pendingApplications[jobId] ?? [];
  }

  void acceptWorker(int jobId, WorkerApplication worker) {
    _jobStatuses[jobId] = RestaurantJobStatus.workerAssigned;
    _assignedWorkers[jobId] = worker.workerName;
    _pendingApplications[jobId] = []; // Clear other applications
    addNotification(
      RestaurantNotification(
        id: DateTime.now().millisecondsSinceEpoch,
        title: 'Worker Accepted',
        message: '${worker.workerName} was assigned to the shift',
        timestamp: DateTime.now(),
        isRead: false,
        type: RestaurantNotificationType.workerAccepted,
      ),
    );
    notifyListeners();
  }

  void rejectWorker(int jobId, int workerId) {
    _pendingApplications[jobId]?.removeWhere((app) => app.workerId == workerId);
    notifyListeners();
  }

  // Job Status Actions
  void markWorkerArrived(int jobId, DateTime arrivedTime) {
    _jobStatuses[jobId] = RestaurantJobStatus.arrived;
    _workerArrivedTimes[jobId] = arrivedTime;
    addNotification(
      RestaurantNotification(
        id: DateTime.now().millisecondsSinceEpoch,
        title: 'Worker Arrived',
        message: 'Worker has checked in at the location',
        timestamp: DateTime.now(),
        isRead: false,
        type: RestaurantNotificationType.workerArrived,
      ),
    );
    notifyListeners();
  }

  void markJobCompleted(int jobId) {
    _jobStatuses[jobId] = RestaurantJobStatus.completed;
    _jobCompletedTimes[jobId] = DateTime.now();
    addNotification(
      RestaurantNotification(
        id: DateTime.now().millisecondsSinceEpoch,
        title: 'Shift Completed',
        message: 'Shift has been marked as completed',
        timestamp: DateTime.now(),
        isRead: false,
        type: RestaurantNotificationType.jobCompleted,
      ),
    );
    notifyListeners();
  }

  void cancelJob(int jobId, String reason) {
    _jobStatuses[jobId] = RestaurantJobStatus.cancelled;
    _cancellationReasons[jobId] = reason;
    addNotification(
      RestaurantNotification(
        id: DateTime.now().millisecondsSinceEpoch,
        title: 'Shift Cancelled',
        message: 'Shift cancelled: $reason',
        timestamp: DateTime.now(),
        isRead: false,
        type: RestaurantNotificationType.jobCancelled,
      ),
    );
    notifyListeners();
  }

  void markJobPaid(int jobId, bool paid) {
    _paymentStatuses[jobId] = paid;
    if (paid) {
      _jobStatuses[jobId] = RestaurantJobStatus.paid;
      addNotification(
        RestaurantNotification(
          id: DateTime.now().millisecondsSinceEpoch,
          title: 'Payment Processed',
          message: 'Shift payment has been marked as paid',
          timestamp: DateTime.now(),
          isRead: false,
          type: RestaurantNotificationType.payment,
        ),
      );
    }
    notifyListeners();
  }

  // Worker Rating
  void submitWorkerRating(int jobId, int stars, String feedback) {
    _workerRatings[jobId] = WorkerRating(
      stars: stars,
      feedback: feedback,
      submittedAt: DateTime.now(),
    );
    notifyListeners();
  }

  bool hasRatedWorker(int jobId) => _workerRatings[jobId] != null;

  // Notifications
  final List<RestaurantNotification> _notifications = [
    RestaurantNotification(
      id: 1,
      title: 'Welcome to Staffly!',
      message: 'Start posting shifts and managing your team',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      isRead: false,
      type: RestaurantNotificationType.system,
    ),
    RestaurantNotification(
      id: 2,
      title: 'New Application',
      message: 'Sarah Johnson applied for Server position',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
      type: RestaurantNotificationType.workerApplied,
    ),
  ];

  List<RestaurantNotification> get notifications => _notifications;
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

  void addNotification(RestaurantNotification notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }

  // Simulate worker arriving from worker app
  void simulateWorkerArrival(int jobId) {
    if (_jobStatuses[jobId] == RestaurantJobStatus.workerAssigned) {
      markWorkerArrived(jobId, DateTime.now());
    }
  }
}

enum RestaurantJobStatus {
  open,
  workerAssigned,
  arrived,
  completed,
  cancelled,
  paid,
}

enum RestaurantNotificationType {
  system,
  workerApplied,
  workerAccepted,
  workerArrived,
  workerCancelled,
  jobCompleted,
  jobCancelled,
  payment,
  branchApproval,
}

class WorkerApplication {
  final int workerId;
  final String workerName;
  final String role;
  final double rating;
  final int completedJobs;
  final String distance;
  final DateTime appliedTime;

  WorkerApplication({
    required this.workerId,
    required this.workerName,
    required this.role,
    required this.rating,
    required this.completedJobs,
    required this.distance,
    required this.appliedTime,
  });
}

class WorkerRating {
  final int stars;
  final String feedback;
  final DateTime submittedAt;

  WorkerRating({
    required this.stars,
    required this.feedback,
    required this.submittedAt,
  });
}

class RestaurantNotification {
  final int id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final RestaurantNotificationType type;

  RestaurantNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.isRead,
    required this.type,
  });

  RestaurantNotification copyWith({
    int? id,
    String? title,
    String? message,
    DateTime? timestamp,
    bool? isRead,
    RestaurantNotificationType? type,
  }) {
    return RestaurantNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
    );
  }
}
