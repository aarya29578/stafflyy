import 'package:flutter/material.dart';
import 'package:staffly_worker_app/services/firestore_service.dart';
import 'package:staffly_worker_app/models/job.dart';

class JobProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Job> _jobs = [];
  Job? _selectedJob;
  bool _isLoading = false;
  String? _error;

  List<Job> get jobs => _jobs;
  Job? get selectedJob => _selectedJob;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchJobs() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _jobs = await _firestoreService.getAllJobs();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadJobDetails(String jobId) async {
    try {
      _selectedJob = await _firestoreService.getJob(jobId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearSelectedJob() {
    _selectedJob = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
