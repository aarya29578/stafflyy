import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreDiagnostics {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  /// Simple direct test - bypass all the logic and just query Firestore directly
  static Future<void> runDiagnostics() async {
    print('\n' + '=' * 80);
    print('🔍 FIRESTORE DIAGNOSTICS STARTING');
    print('=' * 80);

    try {
      // Check authentication
      final user = _auth.currentUser;
      print('\n1️⃣  AUTHENTICATION CHECK');
      if (user == null) {
        print('❌ NO USER LOGGED IN');
        return;
      }
      print('✅ User logged in: ${user.uid}');
      print('   Email: ${user.email}');

      // Test 1: Simple collection read
      print('\n2️⃣  READING SHIFTS COLLECTION (NO FILTERS)');
      try {
        final snapshot = await _firestore.collection('shifts').get();
        print('✅ Query successful!');
        print('   Total documents: ${snapshot.docs.length}');

        if (snapshot.docs.isEmpty) {
          print('   ⚠️  COLLECTION IS EMPTY');
        } else {
          for (int i = 0; i < snapshot.docs.length; i++) {
            final doc = snapshot.docs[i];
            final data = doc.data();
            print('\n   Document $i:');
            print('     - ID: ${doc.id}');
            print('     - Role: ${data['role']}');
            print('     - Restaurant: ${data['restaurantName']}');
            print('     - Status: ${data['status']}');
            print('     - Start Time: ${data['shiftStartTime']}');
          }
        }
      } catch (e) {
        print('❌ ERROR reading shifts: $e');
        print('   This means Firestore rules are blocking read access');
      }

      // Test 2: Real-time listener
      print('\n3️⃣  TESTING REAL-TIME LISTENER');
      print('   Setting up snapshot listener...');

      _firestore
          .collection('shifts')
          .snapshots()
          .listen(
            (snapshot) {
              print('✅ Real-time listener received update');
              print('   Document count: ${snapshot.docs.length}');
            },
            onError: (error) {
              print('❌ Real-time listener error: $error');
            },
          );

      // Test 3: Try reading with timestamps
      print('\n4️⃣  CHECKING SHIFT FIELDS');
      try {
        final snapshot = await _firestore.collection('shifts').limit(1).get();
        if (snapshot.docs.isNotEmpty) {
          final doc = snapshot.docs.first;
          final allKeys = doc.data().keys.toList();
          print('✅ Available fields in shift document:');
          for (final key in allKeys) {
            print('   - $key: ${doc[key]}');
          }
        }
      } catch (e) {
        print('❌ Error: $e');
      }

      print('\n' + '=' * 80);
      print('🔍 DIAGNOSTICS COMPLETE');
      print('=' * 80 + '\n');
    } catch (e) {
      print('🔴 Unexpected error: $e');
      print('=' * 80 + '\n');
    }
  }
}
