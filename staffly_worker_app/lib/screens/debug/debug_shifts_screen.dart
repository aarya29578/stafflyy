import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:staffly_worker_app/services/shift_service.dart';

class DebugShiftsScreen extends StatefulWidget {
  const DebugShiftsScreen({Key? key}) : super(key: key);

  @override
  State<DebugShiftsScreen> createState() => _DebugShiftsScreenState();
}

class _DebugShiftsScreenState extends State<DebugShiftsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _debugOutput = '';
  bool _isLoading = false;

  void _log(String message) {
    print(message);
    setState(() {
      _debugOutput += '$message\n';
    });
  }

  void _clearLogs() {
    setState(() {
      _debugOutput = '';
    });
  }

  Future<void> _testAuthentication() async {
    _log('\n=== TESTING AUTHENTICATION ===');
    try {
      final user = _auth.currentUser;
      _log('✅ Current User: ${user?.uid ?? 'NOT LOGGED IN'}');
      _log('✅ Email: ${user?.email ?? 'N/A'}');
      _log('✅ Display Name: ${user?.displayName ?? 'N/A'}');
    } catch (e) {
      _log('❌ Auth Error: $e');
    }
  }

  Future<void> _testDirectQuery() async {
    _log('\n=== TESTING DIRECT QUERY (ALL SHIFTS) ===');
    try {
      final snapshot = await _firestore.collection('shifts').get();
      _log('✅ Query successful!');
      _log('📊 Total shifts in database: ${snapshot.docs.length}');

      if (snapshot.docs.isEmpty) {
        _log('⚠️  No shifts found in database');
      } else {
        for (var i = 0; i < snapshot.docs.length; i++) {
          final doc = snapshot.docs[i];
          final data = doc.data();
          _log('\n🔹 Shift $i:');
          _log('   ID: ${doc.id}');
          _log('   Role: ${data['role']}');
          _log('   Status: ${data['status']}');
          _log('   Restaurant: ${data['restaurantName']}');
          _log('   PayRate: ${data['payRate']}');
        }
      }
    } catch (e) {
      _log('❌ Query Error: $e');
      _log('   Error Type: ${e.runtimeType}');
    }
  }

  Future<void> _testFilteredQuery() async {
    _log('\n=== TESTING FILTERED QUERY (status=open) ===');
    try {
      final snapshot = await _firestore
          .collection('shifts')
          .where('status', isEqualTo: 'open')
          .get();
      _log('✅ Filtered query successful!');
      _log('📊 Open shifts: ${snapshot.docs.length}');

      if (snapshot.docs.isEmpty) {
        _log('⚠️  No open shifts found');
      } else {
        for (var i = 0; i < snapshot.docs.length; i++) {
          final doc = snapshot.docs[i];
          final data = doc.data();
          _log('   $i. ${data['role']} at ${data['restaurantName']}');
        }
      }
    } catch (e) {
      _log('❌ Filtered Query Error: $e');
    }
  }

  Future<void> _testApplications() async {
    _log('\n=== TESTING APPLICATIONS (for current user) ===');
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _log('❌ User not authenticated');
        return;
      }

      final snapshot = await _firestore
          .collection('applications')
          .where('workerId', isEqualTo: user.uid)
          .get();

      _log('✅ Applications query successful!');
      _log('📊 Worker applications: ${snapshot.docs.length}');

      if (snapshot.docs.isEmpty) {
        _log('✅ No applications (worker is new)');
      } else {
        for (var i = 0; i < snapshot.docs.length; i++) {
          final doc = snapshot.docs[i];
          _log('   $i. ${doc['shiftId']} - Status: ${doc['status']}');
        }
      }
    } catch (e) {
      _log('❌ Applications Query Error: $e');
    }
  }

  Future<void> _testSkippedShifts() async {
    _log('\n=== TESTING SKIPPED SHIFTS (for current user) ===');
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _log('❌ User not authenticated');
        return;
      }

      final snapshot = await _firestore
          .collection('skipped_shifts')
          .doc(user.uid)
          .collection('skipped')
          .get();

      _log('✅ Skipped shifts query successful!');
      _log('📊 Skipped shifts: ${snapshot.docs.length}');

      if (snapshot.docs.isEmpty) {
        _log('✅ No skipped shifts');
      } else {
        for (var i = 0; i < snapshot.docs.length; i++) {
          final doc = snapshot.docs[i];
          _log('   $i. ${doc.id}');
        }
      }
    } catch (e) {
      _log('❌ Skipped Shifts Query Error: $e');
    }
  }

  Future<void> _testShiftService() async {
    _log('\n=== TESTING SHIFT SERVICE ===');
    try {
      _log('⏳ Testing getAvailableShifts stream...');
      ShiftService.getAvailableShifts()
          .take(1) // Only take first emission
          .listen(
            (shifts) {
              _log('✅ Stream emitted successfully!');
              _log('📊 Available shifts: ${shifts.length}');
              for (var i = 0; i < shifts.length; i++) {
                _log(
                  '   $i. ${shifts[i]['role']} at ${shifts[i]['restaurantName']}',
                );
              }
            },
            onError: (error) {
              _log('❌ Stream Error: $error');
            },
          );
    } catch (e) {
      _log('❌ Shift Service Error: $e');
    }
  }

  Future<void> _runAllTests() async {
    _clearLogs();
    _log('🚀 STARTING ALL DIAGNOSTIC TESTS\n');

    setState(() => _isLoading = true);

    await _testAuthentication();
    await _testDirectQuery();
    await _testFilteredQuery();
    await _testApplications();
    await _testSkippedShifts();
    await _testShiftService();

    setState(() => _isLoading = false);
    _log('\n✅ ALL TESTS COMPLETED');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔧 Debug: Shifts & Queries'),
        backgroundColor: Colors.deepOrange,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Control Buttons
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testAuthentication,
                    icon: const Icon(Icons.verified_user),
                    label: const Text('Auth'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testDirectQuery,
                    icon: const Icon(Icons.search),
                    label: const Text('All Shifts'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testFilteredQuery,
                    icon: const Icon(Icons.filter_alt),
                    label: const Text('Open Only'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testApplications,
                    icon: const Icon(Icons.app_registration),
                    label: const Text('Apps'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testSkippedShifts,
                    icon: const Icon(Icons.skip_next),
                    label: const Text('Skipped'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testShiftService,
                    icon: const Icon(Icons.stream),
                    label: const Text('Stream'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _runAllTests,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('RUN ALL TESTS'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _clearLogs,
                    icon: const Icon(Icons.clear),
                    label: const Text('Clear'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Debug Output
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade700),
                ),
                padding: const EdgeInsets.all(12),
                constraints: const BoxConstraints(minHeight: 300),
                child: SelectableText(
                  _debugOutput.isEmpty
                      ? '📋 Click buttons to run tests...\n\nResults will appear here.'
                      : _debugOutput,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'Courier',
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Summary Card
              Card(
                color: Colors.orange.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '📍 What Each Test Does:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '• Auth: Check if worker is logged in\n'
                        '• All Shifts: Get ALL shifts (no filtering)\n'
                        '• Open Only: Get shifts with status=open\n'
                        '• Apps: Get shifts this worker applied to\n'
                        '• Skipped: Get shifts this worker skipped\n'
                        '• Stream: Test real-time listener\n'
                        '• RUN ALL: Execute all tests in sequence',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
