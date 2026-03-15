import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ShiftService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current authenticated user
  static User? get currentUser => _auth.currentUser;

  /// ============================================
  /// TEST/DEBUG METHODS
  /// ============================================

  /// Test method: Get ALL shifts without any filtering (for debugging)
  static Future<void> testGetAllShifts() async {
    print('\n🟢 [TEST] Testing direct Firestore query...');
    print('🟢 [TEST] Current user: ${_auth.currentUser?.uid}');

    try {
      final snapshot = await _firestore.collection('shifts').get();
      print('🟢 [TEST] ✅ Query successful!');
      print(
        '🟢 [TEST] Total documents in shifts collection: ${snapshot.docs.length}',
      );

      for (var i = 0; i < snapshot.docs.length; i++) {
        final doc = snapshot.docs[i];
        final data = doc.data();
        print('🟢 [TEST]   Document $i:');
        print('🟢 [TEST]     ID: ${doc.id}');
        print('🟢 [TEST]     status: ${data['status']}');
        print('🟢 [TEST]     role: ${data['role']}');
        print('🟢 [TEST]     restaurantName: ${data['restaurantName']}');
      }
    } catch (e) {
      print('🔴 [TEST] ❌ Query failed: $e');
      print('🔴 [TEST] Error type: ${e.runtimeType}');
    }
  }

  /// Test method: Get open shifts only
  static Future<void> testGetOpenShifts() async {
    print('\n🟢 [TEST] Testing filtered query (status=open)...');
    print('🟢 [TEST] Current user: ${_auth.currentUser?.uid}');

    try {
      final snapshot = await _firestore
          .collection('shifts')
          .where('status', isEqualTo: 'open')
          .get();
      print('🟢 [TEST] ✅ Filtered query successful!');
      print('🟢 [TEST] Open shifts: ${snapshot.docs.length}');

      for (var i = 0; i < snapshot.docs.length; i++) {
        final doc = snapshot.docs[i];
        final data = doc.data();
        print(
          '🟢 [TEST]   Shift $i: ${data['role']} at ${data['restaurantName']}',
        );
      }
    } catch (e) {
      print('🔴 [TEST] ❌ Filtered query failed: $e');
      print('🔴 [TEST] Error type: ${e.runtimeType}');
    }
  }

  /// ============================================
  /// SWIPE-TO-APPLY METHODS
  /// ============================================

  /// Apply to shift - creates application document and increments totalApplications
  static Future<void> applyToShift(String shiftId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    try {
      final shiftDoc = await _firestore.collection('shifts').doc(shiftId).get();
      if (!shiftDoc.exists) throw Exception('Shift not found');

      final shiftData = shiftDoc.data() as Map<String, dynamic>;
      final restaurantId = shiftData['restaurantId'] ?? '';

      // Fetch restaurant name
      String restaurantName = 'Restaurant';
      if (restaurantId.isNotEmpty) {
        try {
          final restaurantDoc = await _firestore
              .collection('restaurants')
              .doc(restaurantId)
              .get();
          if (restaurantDoc.exists) {
            restaurantName = restaurantDoc.data()?['name'] ?? 'Restaurant';
          }
        } catch (e) {
          print('Error fetching restaurant: $e');
        }
      }

      await _firestore.collection('applications').add({
        'workerId': user.uid,
        'shiftId': shiftId,
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'status': 'applied',
        'appliedAt': FieldValue.serverTimestamp(),
        'shiftRole': shiftData['role'] ?? shiftData['position'] ?? '',
        'shiftDate': shiftData['shiftStartTime'] ?? shiftData['date'] ?? null,
        'shiftTime':
            '${shiftData['startTime'] ?? ''}-${shiftData['endTime'] ?? ''}',
        'payRate': shiftData['payRate'] ?? shiftData['hourlyRate'] ?? 0.0,
      });

      // Increment totalApplications on shift — best-effort, never block apply
      try {
        await _firestore.collection('shifts').doc(shiftId).update({
          'totalApplications': FieldValue.increment(1),
        });
      } catch (e) {
        // Non-critical: log and continue
        print('[ShiftService] Could not increment totalApplications: $e');
      }
    } catch (e) {
      print('Error applying to shift: $e');
      rethrow;
    }
  }

  /// Skip shift - creates skipped_shifts document
  static Future<void> skipShift(String shiftId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    try {
      final userSkippedRef = _firestore
          .collection('skipped_shifts')
          .doc(user.uid)
          .collection('skipped');

      await userSkippedRef.doc(shiftId).set({
        'shiftId': shiftId,
        'skippedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error skipping shift: $e');
      rethrow;
    }
  }

  /// Get available shifts (excluding applied and skipped)
  static Stream<List<Map<String, dynamic>>> getAvailableShifts() {
    final user = _auth.currentUser;
    print('🟢 [SHIFT SERVICE] getAvailableShifts called');
    print('🟢 [SHIFT SERVICE] Current user: ${user?.uid}');
    print('🟢 [SHIFT SERVICE] User authenticated: ${user != null}');

    if (user == null) {
      print('🔴 [SHIFT SERVICE] ❌ No authenticated user found!');
      return Stream.error('User not authenticated');
    }

    print('🟢 [SHIFT SERVICE] Setting up listener for shifts collection...');

    return _firestore.collection('shifts').snapshots().asyncMap((
      shiftsSnapshot,
    ) async {
      try {
        print('\n🟢 [SHIFT SERVICE] 📥 Snapshot received from Firestore');
        print(
          '🟢 [SHIFT SERVICE] Total shifts in snapshot: ${shiftsSnapshot.docs.length}',
        );

        // Log all shifts first
        for (var i = 0; i < shiftsSnapshot.docs.length; i++) {
          final doc = shiftsSnapshot.docs[i];
          print('🟢 [SHIFT SERVICE]   Shift $i: ${doc.id}');
          print('       - role: ${doc['role']}');
          print('       - restaurant: ${doc['restaurantName']}');
          print('       - status: ${doc['status'] ?? 'NO STATUS FIELD'}');
        }

        print(
          '🟢 [SHIFT SERVICE] Processing snapshot with ${shiftsSnapshot.docs.length} shifts...',
        );

        // Get applied shifts for this worker - with error handling
        Set<String> appliedShiftIds = {};
        try {
          final applicationsSnapshot = await _firestore
              .collection('applications')
              .where('workerId', isEqualTo: user.uid)
              .get();
          appliedShiftIds = applicationsSnapshot.docs
              .map((doc) => doc['shiftId'] as String)
              .toSet();
          print(
            '🟢 [SHIFT SERVICE] ✅ Worker has applied to ${appliedShiftIds.length} shifts',
          );
        } catch (e) {
          print('⚠️  [SHIFT SERVICE] Could not get applications: $e');
        }

        // Get skipped shifts for this worker - with error handling
        Set<String> skippedShiftIds = {};
        try {
          // Try to get skipped shifts only if the subcollection exists
          final skippedSnapshot = await _firestore
              .collection('skipped_shifts')
              .doc(user.uid)
              .collection('skipped')
              .get();
          skippedShiftIds = skippedSnapshot.docs.map((doc) => doc.id).toSet();
          print(
            '🟢 [SHIFT SERVICE] ✅ Worker has skipped ${skippedShiftIds.length} shifts',
          );
        } catch (e) {
          // Silently ignore - subcollection might not exist yet
          print(
            '⚠️  [SHIFT SERVICE] Skipped shifts check failed (normal if none skipped): $e',
          );
        }

        // Filter out applied and skipped shifts
        final availableShifts = shiftsSnapshot.docs
            .where((doc) {
              final shiftId = doc.id;
              final isApplied = appliedShiftIds.contains(shiftId);
              final isSkipped = skippedShiftIds.contains(shiftId);

              if (isApplied) {
                print(
                  '🟢 [SHIFT SERVICE]   Hiding shift $shiftId (already applied)',
                );
              }
              if (isSkipped) {
                print(
                  '🟢 [SHIFT SERVICE]   Hiding shift $shiftId (already skipped)',
                );
              }

              return !isApplied && !isSkipped;
            })
            .map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return {'id': doc.id, ...data};
            })
            .toList();

        // Sort by start time
        availableShifts.sort((a, b) {
          final aTime = a['shiftStartTime'] as Timestamp?;
          final bTime = b['shiftStartTime'] as Timestamp?;
          if (aTime == null || bTime == null) return 0;
          return aTime.compareTo(bTime);
        });

        print(
          '🟢 [SHIFT SERVICE] ✅ Available shifts after filtering: ${availableShifts.length}',
        );
        if (availableShifts.isEmpty) {
          print('⚠️  [SHIFT SERVICE] No available shifts for worker');
        } else {
          for (var i = 0; i < availableShifts.length; i++) {
            print(
              '🟢 [SHIFT SERVICE]   Available shift $i: ${availableShifts[i]['id']} - ${availableShifts[i]['role']} @${availableShifts[i]['restaurantName']}',
            );
          }
        }

        return availableShifts;
      } catch (e) {
        print('🔴 [SHIFT SERVICE] ❌ Error processing snapshot: $e');
        print('🔴 [SHIFT SERVICE] Stack trace: ${StackTrace.current}');
        // Return empty list instead of rethrowing to prevent stream from erroring
        return <Map<String, dynamic>>[];
      }
    });
  }

  /// Get job history (all applications for current user) - enriched with shift details
  static Stream<List<Map<String, dynamic>>> getJobHistory() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.error('User not authenticated');
    }

    return _firestore
        .collection('applications')
        .where('workerId', isEqualTo: user.uid)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
          final List<Map<String, dynamic>> enrichedApplications = [];

          for (var appDoc in snapshot.docs) {
            final appData = appDoc.data();
            final shiftId = appData['shiftId'] as String?;

            if (shiftId != null) {
              try {
                // Fetch shift details
                final shiftDoc = await _firestore
                    .collection('shifts')
                    .doc(shiftId)
                    .get();
                if (shiftDoc.exists) {
                  final shiftData = shiftDoc.data() as Map<String, dynamic>;
                  final restaurantId = shiftData['restaurantId'] as String?;

                  String restaurantName = 'Restaurant';
                  if (restaurantId != null) {
                    try {
                      final restaurantDoc = await _firestore
                          .collection('restaurants')
                          .doc(restaurantId)
                          .get();
                      if (restaurantDoc.exists) {
                        restaurantName =
                            restaurantDoc.data()?['name'] ?? 'Restaurant';
                      }
                    } catch (e) {
                      print('Error fetching restaurant: $e');
                    }
                  }

                  // Merge application and shift data
                  enrichedApplications.add({
                    'id': appDoc.id,
                    ...appData,
                    'restaurantName': restaurantName,
                    'shiftRole':
                        shiftData['role'] ??
                        shiftData['position'] ??
                        appData['shiftRole'] ??
                        'Position',
                    'shiftDate':
                        shiftData['shiftStartTime'] ??
                        shiftData['date'] ??
                        appData['shiftDate'],
                    'shiftTime':
                        '${shiftData['startTime'] ?? ''}-${shiftData['endTime'] ?? ''}',
                    'payRate':
                        shiftData['payRate'] ??
                        shiftData['hourlyRate'] ??
                        appData['payRate'] ??
                        0.0,
                  });
                }
              } catch (e) {
                print('Error enriching application: $e');
                // Still add the application with available data
                enrichedApplications.add({'id': appDoc.id, ...appData});
              }
            } else {
              enrichedApplications.add({'id': appDoc.id, ...appData});
            }
          }

          return enrichedApplications;
        });
  }

  /// Get accepted shifts (where status == accepted) - enriched with shift details
  static Stream<List<Map<String, dynamic>>> getAcceptedShifts() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.error('User not authenticated');
    }

    return _firestore
        .collection('applications')
        .where('workerId', isEqualTo: user.uid)
        .where('status', isEqualTo: 'accepted')
        .snapshots()
        .asyncMap((snapshot) async {
          final List<Map<String, dynamic>> enrichedApplications = [];

          for (var appDoc in snapshot.docs) {
            final appData = appDoc.data();
            final shiftId = appData['shiftId'] as String?;

            if (shiftId != null) {
              try {
                // Fetch shift details
                final shiftDoc = await _firestore
                    .collection('shifts')
                    .doc(shiftId)
                    .get();
                if (shiftDoc.exists) {
                  final shiftData = shiftDoc.data() as Map<String, dynamic>;
                  final restaurantId = shiftData['restaurantId'] as String?;

                  String restaurantName = 'Restaurant';
                  if (restaurantId != null) {
                    try {
                      final restaurantDoc = await _firestore
                          .collection('restaurants')
                          .doc(restaurantId)
                          .get();
                      if (restaurantDoc.exists) {
                        restaurantName =
                            restaurantDoc.data()?['name'] ?? 'Restaurant';
                      }
                    } catch (e) {
                      print('Error fetching restaurant: $e');
                    }
                  }

                  // Merge application and shift data
                  enrichedApplications.add({
                    'id': appDoc.id,
                    ...appData,
                    'restaurantName': restaurantName,
                    'shiftRole':
                        shiftData['role'] ??
                        shiftData['position'] ??
                        appData['shiftRole'] ??
                        'Position',
                    'shiftDate':
                        shiftData['shiftStartTime'] ??
                        shiftData['date'] ??
                        appData['shiftDate'],
                    'shiftTime':
                        '${shiftData['startTime'] ?? ''}-${shiftData['endTime'] ?? ''}',
                    'payRate':
                        shiftData['payRate'] ??
                        shiftData['hourlyRate'] ??
                        appData['payRate'] ??
                        0.0,
                  });
                }
              } catch (e) {
                print('Error enriching application: $e');
                // Still add the application with available data
                enrichedApplications.add({'id': appDoc.id, ...appData});
              }
            } else {
              enrichedApplications.add({'id': appDoc.id, ...appData});
            }
          }

          return enrichedApplications;
        });
  }

  /// ============================================
  /// LEGACY METHODS (kept for compatibility)
  /// ============================================

  /// PHASE 3: Browse Open Shifts
  /// Workers query all available shifts sorted by date
  static Future<List<Map<String, dynamic>>> getOpenShifts() async {
    try {
      print('\n🟢 [WORKER SHIFT] Fetching open shifts...');

      final snapshot = await _firestore
          .collection('shifts')
          .where('status', isEqualTo: 'open')
          .get();

      print('🟢 [WORKER SHIFT] Found ${snapshot.docs.length} open shifts');

      final shifts = snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();

      shifts.sort((a, b) {
        final aTime = a['shiftStartTime'] as Timestamp?;
        final bTime = b['shiftStartTime'] as Timestamp?;
        if (aTime == null || bTime == null) return 0;
        return aTime.compareTo(bTime);
      });

      if (shifts.isEmpty) {
        print('⚠️  [WORKER SHIFT] No open shifts found');
      }

      return shifts;
    } catch (e) {
      print('🔴 [WORKER SHIFT] Error fetching open shifts: $e');
      print('🔴 [WORKER SHIFT] Error type: ${e.runtimeType}');
      rethrow;
    }
  }

  /// Stream open shifts for realtime updates
  static Stream<List<Map<String, dynamic>>> streamOpenShifts() {
    try {
      print('\n🟢 [WORKER SHIFT] Setting up stream for open shifts...');

      return _firestore
          .collection('shifts')
          .where('status', isEqualTo: 'open')
          .snapshots()
          .map((snapshot) {
            print(
              '🟢 [WORKER SHIFT] Stream update: ${snapshot.docs.length} shifts',
            );

            final shifts = snapshot.docs
                .map((doc) => {'id': doc.id, ...doc.data()})
                .toList();

            shifts.sort((a, b) {
              final aTime = a['shiftStartTime'] as Timestamp?;
              final bTime = b['shiftStartTime'] as Timestamp?;
              if (aTime == null || bTime == null) return 0;
              return aTime.compareTo(bTime);
            });

            return shifts;
          });
    } catch (e) {
      print('🔴 [WORKER SHIFT] Error streaming open shifts: $e');
      rethrow;
    }
  }

  /// PHASE 4: Worker Apply to Shift
  /// Check if already applied, then create application
  static Future<Map<String, dynamic>> applyToShiftLegacy({
    required String shiftId,
    required String restaurantId,
    required String workerName,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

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

      final appRef = await _firestore.collection('applications').add({
        'shiftId': shiftId,
        'restaurantId': restaurantId,
        'workerId': user.uid,
        'workerName': workerName,
        'status': 'applied',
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

      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } catch (e) {
      print('Error fetching worker applications: $e');
      rethrow;
    }
  }

  /// Stream worker's applications for realtime updates
  static Stream<List<Map<String, dynamic>>> streamWorkerApplications() {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      return _firestore
          .collection('applications')
          .where('workerId', isEqualTo: user.uid)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => {'id': doc.id, ...doc.data()})
                .toList(),
          );
    } catch (e) {
      print('Error streaming worker applications: $e');
      rethrow;
    }
  }

  /// Get applications for a specific shift (for detail view)
  static Future<List<Map<String, dynamic>>> getShiftApplications(
    String shiftId,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('applications')
          .where('shiftId', isEqualTo: shiftId)
          .get();

      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } catch (e) {
      print('Error fetching shift applications: $e');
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

      return {'id': doc.id, ...doc.data()!};
    } catch (e) {
      print('Error fetching shift details: $e');
      rethrow;
    }
  }

  /// Withdraw application
  static Future<void> withdrawApplication(String applicationId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      await _firestore.collection('applications').doc(applicationId).update({
        'status': 'withdrawn',
      });
    } catch (e) {
      print('Error withdrawing application: $e');
      rethrow;
    }
  }
}
