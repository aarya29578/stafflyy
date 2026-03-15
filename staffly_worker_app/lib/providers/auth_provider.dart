import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:staffly_worker_app/services/auth_service.dart';
import 'package:staffly_worker_app/services/firestore_service.dart';
import 'package:staffly_worker_app/models/worker.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  User? _currentUser;
  Worker? _currentWorker;
  bool _isLoading = false;
  String? _error;
  String? _verificationId;

  User? get currentUser => _currentUser;
  Worker? get currentWorker => _currentWorker;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get pendingPhone => _pendingPhone;
  bool get isAuthenticated => _currentUser != null && _currentWorker != null;

  AuthProvider() {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? user) async {
    _currentUser = user;
    if (user != null) {
      await _loadWorkerData(user.uid);
    } else {
      _currentWorker = null;
    }
    notifyListeners();
  }

  Future<void> _loadWorkerData(String uid) async {
    try {
      _currentWorker = await _firestoreService.getWorker(uid);
    } catch (e) {
      _error = e.toString();
    }
  }

  String? _pendingPhone;

  // Send Phone OTP — bypassed (no Firebase billing required)
  Future<void> sendPhoneOTP(String phoneNumber) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Skip real SMS — store phone and use mock verificationId
    _pendingPhone = phoneNumber;
    _verificationId = 'mock';

    _isLoading = false;
    notifyListeners();
  }

  // Verify OTP — accept any 6-digit code (mock mode)
  Future<void> verifyOTP(String otp) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_verificationId == null) {
        throw Exception('Verification ID not set');
      }

      // Mock mode: sign in anonymously so currentUser is available
      final userCredential = await _authService.signInAnonymously();

      _currentUser = userCredential.user;

      if (_currentUser != null) {
        await _loadWorkerData(_currentUser!.uid);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Google Sign-In
  Future<void> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔵 Starting Google Sign-In...');
      final userCredential = await _authService.signInWithGoogle();
      print('🟢 Google Sign-In successful: ${userCredential.user?.email}');
      _currentUser = userCredential.user;

      if (_currentUser != null) {
        print('🔵 Checking worker profile for: ${_currentUser!.uid}');
        // Create or get worker profile
        final existingWorker = await _firestoreService.getWorker(
          _currentUser!.uid,
        );
        if (existingWorker == null) {
          // Create new worker
          print('🔵 Creating new worker profile...');
          final newWorker = Worker(
            id: _currentUser!.uid,
            name: _currentUser!.displayName ?? 'User',
            email: _currentUser!.email ?? '',
            phone: _currentUser!.phoneNumber ?? '',
            profileImageUrl: _currentUser!.photoURL ?? '',
            rating: 0.0,
            shiftsCompleted: 0,
            status: 'offline',
            isVerified: false,
            createdAt: DateTime.now(),
            bio: '',
            skills: [],
          );
          await _firestoreService.createWorker(_currentUser!.uid, newWorker);
          _currentWorker = newWorker;
          print('🟢 Worker profile created');
        } else {
          _currentWorker = existingWorker;
          print('🟢 Existing worker profile loaded');
        }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e, st) {
      print('🔴 Google Sign-In Error: $e');
      print('🔴 Stack trace: $st');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign Out
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _currentUser = null;
      _currentWorker = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update Worker Profile
  Future<void> updateWorkerProfile({
    String? name,
    String? bio,
    List<String>? skills,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_currentUser == null) throw Exception('No user logged in');

      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (bio != null) updates['bio'] = bio;
      if (skills != null) updates['skills'] = skills;

      await _firestoreService.updateWorker(_currentUser!.uid, updates);

      if (_currentWorker != null) {
        _currentWorker = Worker(
          id: _currentWorker!.id,
          name: name ?? _currentWorker!.name,
          email: _currentWorker!.email,
          phone: _currentWorker!.phone,
          profileImageUrl: _currentWorker!.profileImageUrl,
          rating: _currentWorker!.rating,
          shiftsCompleted: _currentWorker!.shiftsCompleted,
          status: _currentWorker!.status,
          isVerified: _currentWorker!.isVerified,
          createdAt: _currentWorker!.createdAt,
          bio: bio ?? _currentWorker!.bio,
          skills: skills ?? _currentWorker!.skills,
        );
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Toggle Online Status
  Future<void> toggleOnlineStatus(bool isOnline) async {
    try {
      if (_currentUser == null) throw Exception('No user logged in');

      await _firestoreService.updateWorkerStatus(
        _currentUser!.uid,
        isOnline ? 'online' : 'offline',
      );

      if (_currentWorker != null) {
        _currentWorker = Worker(
          id: _currentWorker!.id,
          name: _currentWorker!.name,
          email: _currentWorker!.email,
          phone: _currentWorker!.phone,
          profileImageUrl: _currentWorker!.profileImageUrl,
          rating: _currentWorker!.rating,
          shiftsCompleted: _currentWorker!.shiftsCompleted,
          status: isOnline ? 'online' : 'offline',
          isVerified: _currentWorker!.isVerified,
          createdAt: _currentWorker!.createdAt,
          bio: _currentWorker!.bio,
          skills: _currentWorker!.skills,
        );
      }

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.signOut();
      _currentUser = null;
      _currentWorker = null;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
