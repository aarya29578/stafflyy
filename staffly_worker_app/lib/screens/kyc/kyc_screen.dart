import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';

// Helper: convert a raw FirebaseException or generic error to a user-friendly
// string that the UI can show without leaking internal details.
String _friendlyFirestoreError(Object e) {
  if (e is FirebaseException) {
    switch (e.code) {
      case 'permission-denied':
        return 'Verification is temporarily unavailable. Please try again later.';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'No internet connection. Please check your network and retry.';
      case 'unauthenticated':
        return 'Please log in again to view your verification status.';
      case 'not-found':
        return ''; // Treat as empty — the doc just doesn\'t exist yet.
      default:
        return 'Something went wrong. Please restart the app.';
    }
  }
  return 'Something went wrong. Please restart the app.';
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// WorkerKycScreen
//
// Reads ONLY:  kyc_configs/worker
// Writes ONLY: worker_kyc_submissions/{workerId}
//
// Never reads kyc_configs/restaurant.
// Never writes to restaurant_kyc_submissions.
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class KycScreen extends StatefulWidget {
  const KycScreen({Key? key}) : super(key: key);

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  bool _loading = true;
  bool _submitting = false;
  List<Map<String, dynamic>> _fields = [];
  Map<String, dynamic>? _existingSubmission;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, File?> _imageFiles = {};
  String? _error;

  StreamSubscription<DocumentSnapshot>? _fieldsSub;
  StreamSubscription<DocumentSnapshot>? _submissionSub;

  @override
  void initState() {
    super.initState();
    _startListeners();
  }

  @override
  void dispose() {
    _fieldsSub?.cancel();
    _submissionSub?.cancel();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _startListeners() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _error = 'Not logged in';
        _loading = false;
      });
      return;
    }

    bool firstFieldLoad = true;

    // Real-time listener on kyc_configs/worker — NEVER touches restaurant doc.
    _fieldsSub = FirebaseFirestore.instance
        .collection('kyc_configs')
        .doc('worker')
        .snapshots()
        .listen(
          (snap) {
            final List<Map<String, dynamic>> loadedFields = [];
            if (snap.exists) {
              final raw =
                  (snap.data() as Map<String, dynamic>)['fields']
                      as List<dynamic>? ??
                  [];
              for (final f in raw) {
                loadedFields.add(Map<String, dynamic>.from(f as Map));
              }
            }

            final newLabels = loadedFields
                .map((f) => f['label'] as String? ?? '')
                .toSet();
            final oldLabels = Set<String>.from(_controllers.keys);

            for (final label in oldLabels.difference(newLabels)) {
              _controllers[label]?.dispose();
              _controllers.remove(label);
              _imageFiles.remove(label);
            }
            for (final label in newLabels.difference(oldLabels)) {
              _controllers[label] = TextEditingController();
            }

            if (mounted) {
              setState(() {
                _fields = loadedFields;
                if (firstFieldLoad) {
                  _loading = false;
                  firstFieldLoad = false;
                }
              });
            }
          },
          onError: (e) {
            if (!mounted) return;
            final msg = _friendlyFirestoreError(e);
            if (msg.isEmpty) {
              // not-found → treat as empty fields, show "not configured yet"
              setState(() {
                _loading = false;
              });
            } else {
              setState(() {
                _error = msg;
                _loading = false;
              });
            }
          },
        );

    // Real-time listener on worker_kyc_submissions/{workerId}
    _submissionSub = FirebaseFirestore.instance
        .collection('worker_kyc_submissions')
        .doc(user.uid)
        .snapshots()
        .listen(
          (snap) {
            if (mounted) {
              setState(() {
                _existingSubmission = snap.exists
                    ? snap.data() as Map<String, dynamic>
                    : null;
              });
            }
          },
          onError: (e) {
            // Submission listener errors are non-fatal — worker can still submit.
            // Only log, do not crash UI.
            debugPrint('[KycScreen] submission listener error: $e');
          },
        );
  }

  Future<void> _pickImage(String label) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null && mounted) {
      setState(() {
        _imageFiles[label] = File(picked.path);
      });
    }
  }

  Future<String> _uploadImage(File file, String label, String uid) async {
    final ref = FirebaseStorage.instance.ref().child(
      'worker_kyc/$uid/${label.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }

  Future<void> _submitKYC() async {
    for (final f in _fields) {
      final label = f['label'] as String? ?? '';
      final required = f['required'] as bool? ?? false;
      final type = f['type'] as String? ?? 'text';
      if (required) {
        if (type == 'file' && _imageFiles[label] == null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Please upload: $label')));
          return;
        } else if (type != 'file' &&
            (_controllers[label]?.text.trim() ?? '').isEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Please fill in: $label')));
          return;
        }
      }
    }

    setState(() {
      _submitting = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Not logged in');

      final workerDoc = await FirebaseFirestore.instance
          .collection('workers')
          .doc(user.uid)
          .get();
      final workerName =
          workerDoc.data()?['name'] ??
          workerDoc.data()?['displayName'] ??
          'Unknown';

      final Map<String, dynamic> fieldValues = {};
      for (final f in _fields) {
        final label = f['label'] as String? ?? '';
        final type = f['type'] as String? ?? 'text';
        if (type == 'file') {
          final file = _imageFiles[label];
          fieldValues[label] = file != null
              ? await _uploadImage(file, label, user.uid)
              : '';
        } else {
          fieldValues[label] = _controllers[label]?.text.trim() ?? '';
        }
      }

      // Writes ONLY to worker_kyc_submissions — never touches restaurant collection.
      await FirebaseFirestore.instance
          .collection('worker_kyc_submissions')
          .doc(user.uid)
          .set({
            'workerId': user.uid,
            'workerName': workerName,
            'fields': fieldValues,
            'status': 'pending',
            'submittedAt': FieldValue.serverTimestamp(),
            'approvedAt': null,
            'rejectionReason': null,
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('KYC submitted! Awaiting admin review.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted)
        setState(() {
          _submitting = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('KYC Verification'),
        elevation: 0,
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.secondary,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _buildErrorView(_error!)
          : _buildBody(),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Verification Unavailable',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _error = null;
                  _loading = true;
                });
                _fieldsSub?.cancel();
                _submissionSub?.cancel();
                _startListeners();
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_existingSubmission != null) return _buildStatusView();
    if (_fields.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.assignment_outlined,
                size: 64,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 16),
              const Text(
                'KYC not configured yet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'The admin has not set up worker KYC fields yet. Please check back later.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      );
    }
    return _buildForm();
  }

  Widget _buildStatusView() {
    final status = (_existingSubmission!['status'] as String? ?? 'pending')
        .toLowerCase();
    final rejectionReason = _existingSubmission!['rejectionReason'] as String?;

    Color cardColor;
    IconData icon;
    String title;
    String subtitle;

    switch (status) {
      case 'approved':
        cardColor = Colors.green;
        icon = Icons.verified;
        title = 'KYC Approved';
        subtitle = 'Your identity has been verified.';
        break;
      case 'rejected':
        cardColor = Colors.red;
        icon = Icons.cancel;
        title = 'KYC Rejected';
        subtitle = rejectionReason ?? 'Your KYC was rejected. Contact support.';
        break;
      default:
        cardColor = Colors.orange;
        icon = Icons.hourglass_top;
        title = 'KYC Under Review';
        subtitle =
            'Your KYC is being reviewed. This usually takes 1–2 business days.';
    }

    final fields =
        _existingSubmission!['fields'] as Map<String, dynamic>? ?? {};

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [cardColor, cardColor.withOpacity(0.75)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 24, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (fields.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'Submitted Information',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: fields.entries.map((e) {
                final isUrl =
                    e.value is String &&
                    (e.value as String).startsWith('https://');
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.key,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (isUrl)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            e.value as String,
                            height: 160,
                            fit: BoxFit.cover,
                            loadingBuilder: (_, child, p) => p == null
                                ? child
                                : const SizedBox(
                                    height: 80,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                            errorBuilder: (_, __, ___) => const Text(
                              'Image unavailable',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        )
                      else
                        Text(
                          e.value?.toString() ?? '—',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        if (status == 'rejected') ...[
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) return;
              // Deletes only the worker's own submission — isolated collection.
              await FirebaseFirestore.instance
                  .collection('worker_kyc_submissions')
                  .doc(user.uid)
                  .delete();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Center(
              child: Text(
                'Resubmit KYC',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildForm() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.08),
            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Fill in all required fields. Your information is securely stored.',
                  style: TextStyle(fontSize: 13, color: Colors.black),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ..._fields.map((f) {
          final label = f['label'] as String? ?? '';
          final type = f['type'] as String? ?? 'text';
          final required = f['required'] as bool? ?? false;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    text: label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    children: required
                        ? const [
                            TextSpan(
                              text: ' *',
                              style: TextStyle(color: Colors.red),
                            ),
                          ]
                        : [],
                  ),
                ),
                const SizedBox(height: 6),
                if (type == 'file')
                  _buildImagePicker(label)
                else
                  TextField(
                    controller: _controllers[label],
                    keyboardType: type == 'number'
                        ? TextInputType.number
                        : TextInputType.text,
                    decoration: InputDecoration(
                      hintText: 'Enter $label',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _submitting ? null : _submitKYC,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: Colors.grey.shade300,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _submitting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Submit KYC',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
        ),
        const SizedBox(height: 48),
      ],
    );
  }

  Widget _buildImagePicker(String label) {
    final file = _imageFiles[label];
    return GestureDetector(
      onTap: () => _pickImage(label),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: file != null ? AppColors.primary : Colors.grey.shade300,
            width: file != null ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: file != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    Positioned.fill(child: Image.file(file, fit: BoxFit.cover)),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => setState(() => _imageFiles[label] = null),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Change',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 36,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to upload',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'JPG, PNG supported',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                ],
              ),
      ),
    );
  }
}
