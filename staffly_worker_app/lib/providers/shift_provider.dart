import 'dart:async';
import 'package:flutter/material.dart';
import 'package:staffly_worker_app/services/shift_service.dart';

class ShiftProvider extends ChangeNotifier {
  // State variables
  List<Map<String, dynamic>> _openShifts = [];
  List<Map<String, dynamic>> _myApplications = [];
  List<Map<String, dynamic>> _jobHistory = [];
  List<Map<String, dynamic>> _acceptedShifts = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Map<String, dynamic>> get openShifts => _openShifts;
  List<Map<String, dynamic>> get myApplications => _myApplications;
  List<Map<String, dynamic>> get jobHistory => _jobHistory;
  List<Map<String, dynamic>> get acceptedShifts => _acceptedShifts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Stream subscriptions - stored for proper cleanup
  StreamSubscription<List<Map<String, dynamic>>>? _availableShiftsSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _jobHistorySubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _acceptedShiftsSubscription;

  /// Initialize and start listening to all streams
  void initializeStreams() {
    print('🟢 [SHIFT PROVIDER] Initializing streams...');
    listenToAvailableShifts();
    listenToJobHistory();
    listenToAcceptedShifts();
  }

  /// Listen to available shifts stream with proper subscription management
  void listenToAvailableShifts() {
    // Cancel existing subscription to avoid duplicates
    _availableShiftsSubscription?.cancel();

    // Guard: Only start listening if user is authenticated
    if (ShiftService.currentUser == null) {
      print(
        '⚠️  [SHIFT PROVIDER] ⚠️  Cannot initialize listeners - user not authenticated yet',
      );
      return;
    }

    print('🟢 [SHIFT PROVIDER] Starting to listen to available shifts...');

    _availableShiftsSubscription = ShiftService.getAvailableShifts().listen(
      (shifts) {
        print('🟢 [SHIFT PROVIDER] Received ${shifts.length} available shifts');
        _openShifts = shifts;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        print(
          '🔴 [SHIFT PROVIDER] Error listening to available shifts: $error',
        );
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  /// Listen to job history stream with proper subscription management
  void listenToJobHistory() {
    // Cancel existing subscription to avoid duplicates
    _jobHistorySubscription?.cancel();

    // Guard: Only start listening if user is authenticated
    if (ShiftService.currentUser == null) {
      print(
        '⚠️  [SHIFT PROVIDER] ⚠️  Cannot initialize listeners - user not authenticated yet',
      );
      return;
    }

    print('🟢 [SHIFT PROVIDER] Starting to listen to job history...');

    _jobHistorySubscription = ShiftService.getJobHistory().listen(
      (applications) {
        print(
          '🟢 [SHIFT PROVIDER] Received ${applications.length} job history items',
        );
        _jobHistory = applications;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        print('🔴 [SHIFT PROVIDER] Error listening to job history: $error');
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  /// Listen to accepted shifts stream with proper subscription management
  void listenToAcceptedShifts() {
    // Cancel existing subscription to avoid duplicates
    _acceptedShiftsSubscription?.cancel();

    // Guard: Only start listening if user is authenticated
    if (ShiftService.currentUser == null) {
      print(
        '⚠️  [SHIFT PROVIDER] ⚠️  Cannot initialize listeners - user not authenticated yet',
      );
      return;
    }

    print('🟢 [SHIFT PROVIDER] Starting to listen to accepted shifts...');

    _acceptedShiftsSubscription = ShiftService.getAcceptedShifts().listen(
      (applications) {
        print(
          '🟢 [SHIFT PROVIDER] Received ${applications.length} accepted shifts',
        );
        _acceptedShifts = applications;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        print('🔴 [SHIFT PROVIDER] Error listening to accepted shifts: $error');
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  /// Start all streams
  void startAllStreams() {
    initializeStreams();
  }

  /// Restart streams and clear error state (call after user logs in)
  void reinitializeStreams() {
    print('🟢 [SHIFT PROVIDER] Reinitializing streams after authentication...');
    _error = null; // Clear any previous errors
    stopAllStreams();
    initializeStreams();
    // Defer notification to avoid "setState during build" error
    Future.microtask(() => notifyListeners());
  }

  /// Stop all streams and cancel subscriptions
  void stopAllStreams() {
    print('🟢 [SHIFT PROVIDER] Stopping all streams...');
    _availableShiftsSubscription?.cancel();
    _jobHistorySubscription?.cancel();
    _acceptedShiftsSubscription?.cancel();
    print('🟢 [SHIFT PROVIDER] All streams stopped');
  }

  /// Fetch open shifts for browsing
  Future<void> fetchOpenShifts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _openShifts = await ShiftService.getOpenShifts();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Apply to a shift (new method)
  Future<bool> applyToShift(String shiftId) async {
    try {
      await ShiftService.applyToShift(shiftId);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Skip a shift (new method)
  Future<bool> skipShift(String shiftId) async {
    try {
      await ShiftService.skipShift(shiftId);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Fetch worker's applications
  Future<void> fetchMyApplications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _myApplications = await ShiftService.getWorkerApplications();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    print('🟢 [SHIFT PROVIDER] Disposing ShiftProvider...');
    stopAllStreams();
    super.dispose();
  }
}
