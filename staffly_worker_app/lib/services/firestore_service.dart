import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:staffly_worker_app/models/worker.dart';
import 'package:staffly_worker_app/models/job.dart';
import 'package:staffly_worker_app/models/shift.dart';
import 'package:staffly_worker_app/models/job_application.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===== WORKERS =====
  Future<void> createWorker(String uid, Worker worker) async {
    await _firestore.collection('workers').doc(uid).set(worker.toJson());
  }

  Future<Worker?> getWorker(String uid) async {
    try {
      final doc = await _firestore.collection('workers').doc(uid).get();
      if (doc.exists) {
        return Worker.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch worker: $e');
    }
  }

  Future<void> updateWorker(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('workers').doc(uid).update(data);
  }

  Future<void> updateWorkerStatus(String uid, String status) async {
    await _firestore.collection('workers').doc(uid).update({'status': status});
  }

  // ===== JOBS =====
  Future<List<Job>> getAllJobs() async {
    try {
      final snapshot = await _firestore
          .collection('jobs')
          .where('status', isEqualTo: 'available')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => Job.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch jobs: $e');
    }
  }

  Future<Job?> getJob(String jobId) async {
    try {
      final doc = await _firestore.collection('jobs').doc(jobId).get();
      if (doc.exists) {
        return Job.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch job: $e');
    }
  }

  Stream<List<Job>> getJobsStream() {
    return _firestore
        .collection('jobs')
        .where('status', isEqualTo: 'available')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Job.fromJson(doc.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  // ===== JOB APPLICATIONS =====
  Future<void> applyForJob(String workerId, String jobId) async {
    try {
      final applicationId = _firestore.collection('applications').doc().id;
      final application = JobApplication(
        id: applicationId,
        workerId: workerId,
        jobId: jobId,
        appliedAt: DateTime.now(),
        status: 'pending',
      );
      await _firestore
          .collection('applications')
          .doc(applicationId)
          .set(application.toJson());
    } catch (e) {
      throw Exception('Failed to apply for job: $e');
    }
  }

  Future<List<JobApplication>> getWorkerApplications(String workerId) async {
    try {
      final snapshot = await _firestore
          .collection('applications')
          .where('workerId', isEqualTo: workerId)
          .orderBy('appliedAt', descending: true)
          .get();
      return snapshot.docs
          .map(
            (doc) =>
                JobApplication.fromJson(doc.data() as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch applications: $e');
    }
  }

  // ===== SHIFTS =====
  Future<void> createShift(Shift shift) async {
    await _firestore.collection('shifts').doc(shift.id).set(shift.toJson());
  }

  Future<Shift?> getShift(String shiftId) async {
    try {
      final doc = await _firestore.collection('shifts').doc(shiftId).get();
      if (doc.exists) {
        return Shift.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch shift: $e');
    }
  }

  Future<List<Shift>> getWorkerShifts(String workerId) async {
    try {
      final snapshot = await _firestore
          .collection('shifts')
          .where('workerId', isEqualTo: workerId)
          .orderBy('startTime', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => Shift.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch shifts: $e');
    }
  }

  Stream<List<Shift>> getWorkerShiftsStream(String workerId) {
    return _firestore
        .collection('shifts')
        .where('workerId', isEqualTo: workerId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Shift.fromJson(doc.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Future<void> updateShift(String shiftId, Map<String, dynamic> data) async {
    await _firestore.collection('shifts').doc(shiftId).update(data);
  }

  Future<void> clockIn(String shiftId) async {
    await _firestore.collection('shifts').doc(shiftId).update({
      'clockInTime': DateTime.now().toIso8601String(),
      'status': 'active',
    });
  }

  Future<void> clockOut(String shiftId) async {
    await _firestore.collection('shifts').doc(shiftId).update({
      'clockOutTime': DateTime.now().toIso8601String(),
      'status': 'completed',
    });
  }

  // ===== AVAILABILITY =====
  Future<void> updateAvailability(
    String workerId,
    Map<String, dynamic> availability,
  ) async {
    await _firestore
        .collection('availability')
        .doc(workerId)
        .set(availability, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getAvailability(String workerId) async {
    try {
      final doc = await _firestore
          .collection('availability')
          .doc(workerId)
          .get();
      return doc.data();
    } catch (e) {
      throw Exception('Failed to fetch availability: $e');
    }
  }

  // ===== NOTIFICATIONS =====
  Future<void> saveNotification(
    String userId,
    Map<String, dynamic> notificationData,
  ) async {
    await _firestore
        .collection('notifications')
        .doc(userId)
        .collection('items')
        .add(notificationData);
  }

  Stream<List<Map<String, dynamic>>> getNotificationsStream(String userId) {
    return _firestore
        .collection('notifications')
        .doc(userId)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
