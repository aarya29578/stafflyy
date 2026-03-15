import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RestaurantService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Check restaurant registration status
  /// Returns:
  /// - 'not_registered' if no document exists
  /// - 'pending' if document exists but approved is false
  /// - 'approved' if document exists and approved is true
  static Future<String> checkRestaurantStatus() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user');
      }

      final doc =
          await _firestore.collection('restaurants').doc(user.uid).get();

      if (!doc.exists) {
        return 'not_registered';
      }

      final data = doc.data();
      if (data == null) {
        return 'not_registered';
      }

      final approved = data['approved'] as bool? ?? false;
      return approved ? 'approved' : 'pending';
    } catch (e) {
      throw Exception('Failed to check restaurant status: ${e.toString()}');
    }
  }

  /// Stream restaurant approval status for real-time updates
  static Stream<String> streamRestaurantStatus() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value('not_registered');
    }

    return _firestore
        .collection('restaurants')
        .doc(user.uid)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return 'not_registered';
      }

      final data = snapshot.data()!;
      final approved = data['approved'] as bool? ?? false;
      return approved ? 'approved' : 'pending';
    });
  }

  /// Get restaurant data for current user
  static Future<Map<String, dynamic>?> getRestaurantData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return null;
      }

      final doc =
          await _firestore.collection('restaurants').doc(user.uid).get();
      if (!doc.exists) {
        return null;
      }

      return doc.data();
    } catch (e) {
      throw Exception('Failed to get restaurant data: ${e.toString()}');
    }
  }

  /// Get all branches for the current restaurant
  static Future<List<Map<String, dynamic>>> getBranches() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final snapshot = await _firestore
          .collection('branches')
          .where('ownerId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } catch (e) {
      print('Error fetching branches: $e');
      rethrow;
    }
  }

  /// Stream branches for realtime updates
  static Stream<List<Map<String, dynamic>>> streamBranches() {
    try {
      final user = _auth.currentUser;
      print("🔍 BRANCH QUERY DEBUG:");
      print("  Current UID: ${user?.uid}");
      print("  User logged in: ${user != null}");

      if (user == null) {
        print("  ❌ ERROR: User not authenticated");
        throw Exception('User not authenticated');
      }

      print(
          "  ✅ Auth verified. Querying: collection('branches').where('ownerId', isEqualTo: ${user.uid})");

      // TEMPORARY: Test without orderBy to isolate permission vs index issue
      return _firestore
          .collection('branches')
          .where('ownerId', isEqualTo: user.uid)
          // .orderBy('createdAt', descending: true)  // COMMENTED OUT FOR TESTING
          .snapshots()
          .map((snapshot) {
        print("  📦 Query result: ${snapshot.docs.length} branches found");
        return snapshot.docs.map((doc) {
          print(
              "    - Branch: ${doc.id}, ownerId: ${doc.data()['ownerId']}, createdAt: ${doc.data()['createdAt']}");
          return {
            'id': doc.id,
            ...doc.data(),
          };
        }).toList();
      });
    } catch (e) {
      print('Error streaming branches: $e');
      rethrow;
    }
  }

  /// Get a single branch by ID
  static Future<Map<String, dynamic>?> getBranch(String branchId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final doc = await _firestore.collection('branches').doc(branchId).get();

      if (!doc.exists) {
        return null;
      }

      final data = doc.data()!;

      // Security check: ensure the branch belongs to the current user
      if (data['ownerId'] != user.uid) {
        throw Exception('Unauthorized access to branch');
      }

      return {
        'id': doc.id,
        ...data,
      };
    } catch (e) {
      print('Error fetching branch: $e');
      rethrow;
    }
  }

  /// Create a new branch (requires admin approval)
  static Future<String> createBranch({
    required String name,
    required String address,
    required String phone,
    required String city,
    required String state,
    required String pincode,
    required String openingTime,
    required String closingTime,
    required String status,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Get restaurant name for admin reference
      final restaurantDoc =
          await _firestore.collection('restaurants').doc(user.uid).get();
      final restaurantName =
          restaurantDoc.data()?['restaurantName'] ?? 'Unknown Restaurant';

      final docRef = await _firestore.collection('branches').add({
        'name': name,
        'address': address,
        'phone': phone,
        'city': city,
        'state': state,
        'pincode': pincode,
        'openingTime': openingTime,
        'closingTime': closingTime,
        'status': 'pending', // Always pending until admin approves
        'approvalStatus': 'pending',
        'staff': 0,
        'ownerId': user.uid,
        'restaurantName': restaurantName, // For admin panel display
        'createdAt': FieldValue.serverTimestamp(),
        'approvedAt': null,
        'approvedBy': null,
        'rejectionReason': null,
      });

      return docRef.id;
    } catch (e) {
      print('Error creating branch: $e');
      rethrow;
    }
  }

  /// Update an existing branch
  static Future<void> updateBranch({
    required String branchId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // First verify ownership
      final doc = await _firestore.collection('branches').doc(branchId).get();

      if (!doc.exists) {
        throw Exception('Branch not found');
      }

      final existingData = doc.data()!;
      if (existingData['ownerId'] != user.uid) {
        throw Exception('Unauthorized: You do not own this branch');
      }

      await _firestore.collection('branches').doc(branchId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating branch: $e');
      rethrow;
    }
  }

  /// Delete a branch
  static Future<void> deleteBranch(String branchId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // First verify ownership
      final doc = await _firestore.collection('branches').doc(branchId).get();

      if (!doc.exists) {
        throw Exception('Branch not found');
      }

      final data = doc.data()!;
      if (data['ownerId'] != user.uid) {
        throw Exception('Unauthorized: You do not own this branch');
      }

      await _firestore.collection('branches').doc(branchId).delete();
    } catch (e) {
      print('Error deleting branch: $e');
      rethrow;
    }
  }

  /// Get restaurant dashboard statistics
  static Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Get all restaurant shifts
      final shiftsSnapshot = await _firestore
          .collection('shifts')
          .where('restaurantId', isEqualTo: user.uid)
          .get();

      // Get open shifts count
      final openShifts = shiftsSnapshot.docs
          .where((doc) => doc.data()['status'] == 'open')
          .length;

      // Get active shifts count (shifts today or in progress)
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final todayStr =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final activeShifts = shiftsSnapshot.docs
          .where((doc) => doc.data()['date'] == todayStr)
          .length;

      // Calculate total positions and filled positions
      int totalPositions = 0;
      int filledPositions = 0;

      for (var doc in shiftsSnapshot.docs) {
        final data = doc.data();
        totalPositions += (data['positionsAvailable'] as int? ?? 0);
        filledPositions += (data['positionsFilled'] as int? ?? 0);
      }

      // Calculate fill rate
      double fillRate =
          totalPositions > 0 ? (filledPositions / totalPositions * 100) : 0.0;

      // Get pending applications count
      final applicationsSnapshot = await _firestore
          .collection('applications')
          .where('restaurantId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'pending')
          .get();

      final pendingApplications = applicationsSnapshot.docs.length;

      // Get active workers count (workers assigned to shifts)
      final activeWorkersSet = <String>{};
      for (var doc in shiftsSnapshot.docs) {
        final data = doc.data();
        if (data['assignedWorkers'] != null) {
          final workers = List<String>.from(data['assignedWorkers'] as List);
          activeWorkersSet.addAll(workers);
        }
      }

      return {
        'activeStaff': activeWorkersSet.length,
        'openShifts': openShifts,
        'activeShifts': activeShifts,
        'fillRate': fillRate.toStringAsFixed(0),
        'pendingApplications': pendingApplications,
      };
    } catch (e) {
      print('Error getting dashboard stats: $e');
      return {
        'activeStaff': 0,
        'openShifts': 0,
        'activeShifts': 0,
        'fillRate': '0',
        'pendingApplications': 0,
      };
    }
  }
}
