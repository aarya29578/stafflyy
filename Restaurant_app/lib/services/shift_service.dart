import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ShiftService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// PHASE 2: Post Shift
  /// Restaurant creates a new job shift
  static Future<Map<String, dynamic>> postShift({
    required String restaurantName,
    required String role,
    required String date, // YYYY-MM-DD
    required String startTime, // HH:MM
    required String endTime, // HH:MM
    required double payRate,
    required int positionsAvailable,
  }) async {
    try {
      print('\n🟢 [SHIFT SERVICE] Starting postShift...');

      final user = _auth.currentUser;
      if (user == null) {
        print('🔴 [SHIFT SERVICE] User not authenticated');
        throw Exception('User not authenticated');
      }

      print('🟢 [SHIFT SERVICE] User authenticated: ${user.uid}');

      // Verify restaurant is approved
      print('🟢 [SHIFT SERVICE] Checking restaurant approval status...');
      final restaurantDoc =
          await _firestore.collection('restaurants').doc(user.uid).get();

      if (!restaurantDoc.exists) {
        print('🔴 [SHIFT SERVICE] Restaurant document does not exist');
        throw Exception('Restaurant is not approved to post shifts');
      }

      if (!restaurantDoc['approved']) {
        print(
            '🔴 [SHIFT SERVICE] Restaurant not approved. Status: ${restaurantDoc['approved']}');
        throw Exception('Restaurant is not approved to post shifts');
      }

      print('🟢 [SHIFT SERVICE] Restaurant is approved');

      // Calculate shiftStartTime (combine date + startTime into timestamp)
      final dateParts = date.split('-');
      final year = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final day = int.parse(dateParts[2]);

      final timeParts = startTime.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      final shiftDateTime = DateTime(year, month, day, hour, minute);
      final shiftStartTimestamp = Timestamp.fromDate(shiftDateTime);

      print('🟢 [SHIFT SERVICE] DateTime: $shiftDateTime');
      print('🟢 [SHIFT SERVICE] Writing to shifts collection...');

      // Create shift document
      final shiftRef = await _firestore.collection('shifts').add({
        'restaurantId': user.uid,
        'restaurantName': restaurantName,
        'role': role,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'payRate': payRate,
        'positionsAvailable': positionsAvailable,
        'positionsFilled': 0,
        'status': 'open', // "open" or "full"
        'shiftStartTime': shiftStartTimestamp, // For sorting
        'createdAt': FieldValue.serverTimestamp(),
      });

      print(
          '🟢 [SHIFT SERVICE] ✅ SUCCESS! Shift created with ID: ${shiftRef.id}');

      return {
        'success': true,
        'shiftId': shiftRef.id,
        'message': 'Shift posted successfully',
      };
    } catch (e) {
      print('🔴 [SHIFT SERVICE] ❌ Error: $e');
      print('🔴 [SHIFT SERVICE] Error type: ${e.runtimeType}');
      rethrow;
    }
  }

  /// PHASE 3: Browse Open Shifts
  /// Workers query all available shifts sorted by date
  static Future<List<Map<String, dynamic>>> getOpenShifts() async {
    try {
      final snapshot = await _firestore
          .collection('shifts')
          .where('status', isEqualTo: 'open')
          .orderBy('shiftStartTime', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } catch (e) {
      print('Error fetching open shifts: $e');
      rethrow;
    }
  }

  /// Stream open shifts for realtime updates
  static Stream<List<Map<String, dynamic>>> streamOpenShifts() {
    try {
      return _firestore
          .collection('shifts')
          .where('status', isEqualTo: 'open')
          .orderBy('shiftStartTime', descending: false)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => {
                    'id': doc.id,
                    ...doc.data(),
                  })
              .toList());
    } catch (e) {
      print('Error streaming open shifts: $e');
      rethrow;
    }
  }

  /// PHASE 4: Worker Apply to Shift
  /// Check if already applied, then create application
  static Future<Map<String, dynamic>> applyToShift({
    required String shiftId,
    required String restaurantId,
    required String workerName,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Check if already applied
      final existingSnapshot = await _firestore
          .collection('applications')
          .where('shiftId', isEqualTo: shiftId)
          .where('workerId', isEqualTo: user.uid)
          .get();

      if (existingSnapshot.docs.isNotEmpty) {
        return {
          'success': false,
          'message': 'You have already applied to this shift',
        };
      }

      // Create application
      final appRef = await _firestore.collection('applications').add({
        'shiftId': shiftId,
        'restaurantId': restaurantId,
        'workerId': user.uid,
        'workerName': workerName,
        'status': 'applied', // "applied", "accepted", "rejected"
        'appliedAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'applicationId': appRef.id,
        'message': 'Application submitted successfully',
      };
    } catch (e) {
      print('Error applying to shift: $e');
      rethrow;
    }
  }

  /// PHASE 5: Get Applications for Restaurant
  /// Restaurant views all applications for their shifts
  static Future<List<Map<String, dynamic>>> getRestaurantApplications() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final snapshot = await _firestore
          .collection('applications')
          .where('restaurantId', isEqualTo: user.uid)
          .get();

      return snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } catch (e) {
      print('Error fetching applications: $e');
      rethrow;
    }
  }

  /// Stream applications for realtime updates with enriched worker data
  static Stream<List<Map<String, dynamic>>> streamRestaurantApplications() {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      return _firestore
          .collection('applications')
          .where('restaurantId', isEqualTo: user.uid)
          .snapshots()
          .asyncMap((snapshot) async {
        final List<Map<String, dynamic>> enrichedApplications = [];

        for (final doc in snapshot.docs) {
          final data = doc.data();
          final workerId = data['workerId'] as String?;

          // Fetch worker details if workerId exists
          Map<String, dynamic> workerData = {};
          if (workerId != null && workerId.isNotEmpty) {
            try {
              final workerDoc =
                  await _firestore.collection('workers').doc(workerId).get();
              if (workerDoc.exists) {
                workerData = workerDoc.data() ?? {};
              }
            } catch (e) {
              print('Error fetching worker data: $e');
            }
          }

          // Fetch shift status so the UI can show 'Shift Full' on the card.
          String shiftStatus = 'open';
          final shiftIdForStatus = data['shiftId'] as String?;
          if (shiftIdForStatus != null && shiftIdForStatus.isNotEmpty) {
            try {
              final shiftDoc = await _firestore
                  .collection('shifts')
                  .doc(shiftIdForStatus)
                  .get();
              if (shiftDoc.exists) {
                shiftStatus = (shiftDoc.data()?['status'] as String?) ?? 'open';
              }
            } catch (e) {
              print('Error fetching shift status: $e');
            }
          }

          enrichedApplications.add({
            'id': doc.id,
            'workerId': workerId,
            'shiftId': data['shiftId'],
            'restaurantId': data['restaurantId'],
            'status': data['status'] ?? 'applied',
            'shiftStatus': shiftStatus,
            'appliedAt': data['appliedAt'],
            'workerName': workerData['fullName'] ??
                workerData['name'] ??
                'Unknown Worker',
            'workerEmail': workerData['email'] ?? '',
            'workerPhone': workerData['phone'] ?? '',
            'shiftRole': data['shiftRole'] ?? 'Shift Worker',
            'shiftDate': data['shiftDate'] ?? '',
            'payRate': data['payRate'] ?? 0.0,
          });
        }

        // Sort client-side by appliedAt (newest first)
        enrichedApplications.sort((a, b) {
          final appliedAtA = a['appliedAt'] as Timestamp?;
          final appliedAtB = b['appliedAt'] as Timestamp?;
          if (appliedAtA == null || appliedAtB == null) return 0;
          return appliedAtB.compareTo(appliedAtA);
        });

        return enrichedApplications;
      });
    } catch (e) {
      print('Error streaming applications: $e');
      rethrow;
    }
  }

  /// Get applications for a specific shift
  static Future<List<Map<String, dynamic>>> getShiftApplications(
      String shiftId) async {
    try {
      final snapshot = await _firestore
          .collection('applications')
          .where('shiftId', isEqualTo: shiftId)
          .get();

      return snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } catch (e) {
      print('Error fetching shift applications: $e');
      rethrow;
    }
  }

  /// Get worker's applications
  static Future<List<Map<String, dynamic>>> getWorkerApplications() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final snapshot = await _firestore
          .collection('applications')
          .where('workerId', isEqualTo: user.uid)
          .get();

      return snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } catch (e) {
      print('Error fetching worker applications: $e');
      rethrow;
    }
  }

  /// PHASE 6: Accept Application
  /// Restaurant accepts a worker - uses transaction for safety
  static Future<Map<String, dynamic>> acceptApplication(
      String applicationId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      return await _firestore
          .runTransaction<Map<String, dynamic>>((transaction) async {
        // Get application
        final appRef = _firestore.collection('applications').doc(applicationId);
        final appSnap = await transaction.get(appRef);

        if (!appSnap.exists) {
          throw Exception('Application not found');
        }

        final appData = appSnap.data()!;
        final shiftId = appData['shiftId'];

        // Get shift
        final shiftRef = _firestore.collection('shifts').doc(shiftId);
        final shiftSnap = await transaction.get(shiftRef);

        if (!shiftSnap.exists) {
          throw Exception('Shift not found');
        }

        final shiftData = shiftSnap.data()!;

        // Check if shift is already full
        if (shiftData['status'] == 'full') {
          throw Exception('Shift is already full');
        }

        // Check if already accepted
        if (appData['status'] == 'accepted') {
          throw Exception('Worker is already accepted for this shift');
        }

        // Calculate new positionsFilled
        final positionsFilled = shiftData['positionsFilled'] ?? 0;
        final newPositionsFilled = positionsFilled + 1;
        final isNowFull = newPositionsFilled >= shiftData['positionsAvailable'];

        // Update application
        transaction.update(appRef, {
          'status': 'accepted',
        });

        // Update shift
        final shiftUpdate = {
          'positionsFilled': newPositionsFilled,
        };

        if (isNowFull) {
          shiftUpdate['status'] = 'full';
        }

        transaction.update(shiftRef, shiftUpdate);

        return {
          'success': true,
          'message': 'Worker accepted successfully',
          'shiftNowFull': isNowFull,
        };
      });
    } catch (e) {
      print('Error accepting application: $e');
      rethrow;
    }
  }

  /// PHASE 7: Reject Application
  /// Restaurant rejects a worker
  static Future<Map<String, dynamic>> rejectApplication(
      String applicationId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      await _firestore.collection('applications').doc(applicationId).update({
        'status': 'rejected',
      });

      return {
        'success': true,
        'message': 'Application rejected',
      };
    } catch (e) {
      print('Error rejecting application: $e');
      rethrow;
    }
  }

  /// Restaurant toggles worker check-in / check-out on an accepted application
  static Future<void> toggleWorkerCheckStatus({
    required String applicationId,
    required bool isCheckedIn,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final appRef = _firestore.collection('applications').doc(applicationId);
      final appSnapshot = await appRef.get();

      if (!appSnapshot.exists) {
        throw Exception('Application not found');
      }

      final appData = appSnapshot.data() ?? {};
      if (appData['restaurantId'] != user.uid) {
        throw Exception('Unauthorized action');
      }

      if (appData['status'] != 'accepted') {
        throw Exception('Only accepted workers can be checked in/out');
      }

      final isCompleted = appData['isCompleted'] as bool? ?? false;

      if (isCheckedIn) {
        await appRef.update({
          'isCheckedIn': false,
          'isCompleted': true,
          'checkedOutAt': FieldValue.serverTimestamp(),
        });
      } else {
        if (isCompleted) {
          throw Exception('Worker check-out is already completed');
        }

        await appRef.update({
          'isCheckedIn': true,
          'isCompleted': false,
          'checkedInAt': FieldValue.serverTimestamp(),
          'checkedOutAt': FieldValue.delete(),
        });
      }
    } catch (e) {
      print('Error toggling worker check status: $e');
      rethrow;
    }
  }

  /// Get shift details by ID
  static Future<Map<String, dynamic>> getShiftDetails(String shiftId) async {
    try {
      final doc = await _firestore.collection('shifts').doc(shiftId).get();

      if (!doc.exists) {
        throw Exception('Shift not found');
      }

      return {
        'id': doc.id,
        ...doc.data()!,
      };
    } catch (e) {
      print('Error fetching shift details: $e');
      rethrow;
    }
  }

  /// Get restaurant's posted shifts
  static Future<List<Map<String, dynamic>>> getRestaurantShifts() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final snapshot = await _firestore
          .collection('shifts')
          .where('restaurantId', isEqualTo: user.uid)
          .orderBy('shiftStartTime', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } catch (e) {
      print('Error fetching restaurant shifts: $e');
      rethrow;
    }
  }

  /// Stream restaurant's shifts for realtime updates with application counts
  static Stream<List<Map<String, dynamic>>> streamRestaurantShifts() {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      return _firestore
          .collection('shifts')
          .where('restaurantId', isEqualTo: user.uid)
          .snapshots()
          .asyncMap((snapshot) async {
        final List<Map<String, dynamic>> shiftsWithApplications = [];

        for (final doc in snapshot.docs) {
          final shiftData = doc.data();
          final shiftId = doc.id;

          // Fetch applications for this shift
          try {
            final applicationsSnapshot = await _firestore
                .collection('applications')
                .where('shiftId', isEqualTo: shiftId)
                .get();

            final acceptedApplications = applicationsSnapshot.docs
                .where((app) => app['status'] == 'accepted')
                .toList();

            final List<Map<String, dynamic>> enrichedAcceptedApplications = [];
            for (final app in acceptedApplications) {
              final appData = app.data();
              final workerId = appData['workerId'] as String?;

              String workerName =
                  (appData['workerName'] as String? ?? '').trim();

              if ((workerName.isEmpty || workerName == 'Unknown Worker') &&
                  workerId != null &&
                  workerId.isNotEmpty) {
                try {
                  final workerDoc = await _firestore
                      .collection('workers')
                      .doc(workerId)
                      .get();
                  if (workerDoc.exists) {
                    final workerData = workerDoc.data() ?? {};
                    workerName = (workerData['fullName'] as String? ??
                            workerData['name'] as String? ??
                            '')
                        .trim();
                  }
                } catch (e) {
                  print(
                      'Error fetching accepted worker name for $workerId: $e');
                }
              }

              enrichedAcceptedApplications.add({
                'id': app.id,
                ...appData,
                'workerName':
                    workerName.isEmpty ? 'Unknown Worker' : workerName,
              });
            }

            // Count accepted applications
            final acceptedCount = acceptedApplications.length;

            shiftsWithApplications.add({
              'id': shiftId,
              ...shiftData,
              'applicants': applicationsSnapshot.docs
                  .map((doc) => {
                        'id': doc.id,
                        ...doc.data(),
                      })
                  .toList(), // Include all applications
              'applicantCount':
                  applicationsSnapshot.size, // Total application count
              'acceptedCount': acceptedCount, // Accepted workers count
              'acceptedApplications': enrichedAcceptedApplications,
              'assignedWorkers': acceptedApplications
                  .map((app) => {'workerId': app['workerId']})
                  .toList(),
            });
          } catch (e) {
            print('Error fetching applications for shift $shiftId: $e');
            shiftsWithApplications.add({
              'id': shiftId,
              ...shiftData,
              'applicants': [],
              'applicantCount': 0,
              'acceptedCount': 0,
              'assignedWorkers': [],
            });
          }
        }

        return shiftsWithApplications;
      });
    } catch (e) {
      print('Error streaming restaurant shifts: $e');
      rethrow;
    }
  }

  /// Stream recent shifts for the restaurant (for Recent Activity section)
  static Stream<List<Map<String, dynamic>>> streamRecentRestaurantShifts({
    required int limit,
  }) {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      return _firestore
          .collection('shifts')
          .where('restaurantId', isEqualTo: user.uid)
          .snapshots()
          .map((snapshot) {
        // Get all shifts and sort client-side by createdAt descending
        final shifts = snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data(),
                })
            .toList();

        shifts.sort((a, b) {
          final createdAtA = a['createdAt'] as Timestamp?;
          final createdAtB = b['createdAt'] as Timestamp?;
          if (createdAtA == null || createdAtB == null) return 0;
          return createdAtB.compareTo(createdAtA);
        });

        return shifts.take(limit).toList();
      });
    } catch (e) {
      print('Error streaming recent shifts: $e');
      rethrow;
    }
  }
}
