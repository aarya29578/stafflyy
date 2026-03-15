import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';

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
        return '';
      default:
        return 'Something went wrong. Please restart the app.';
    }
  }
  return 'Something went wrong. Please restart the app.';
}

class KYCScreen extends StatefulWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const KYCScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<KYCScreen> createState() => _KYCScreenState();
}

class _KYCScreenState extends State<KYCScreen> {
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

    // Real-time listener on kyc_configs/restaurant
    _fieldsSub = FirebaseFirestore.instance
        .collection('kyc_configs')
        .doc('restaurant')
        .snapshots()
        .listen((snap) {
      final List<Map<String, dynamic>> loadedFields = [];
      if (snap.exists) {
        final raw =
            (snap.data() as Map<String, dynamic>)['fields'] as List<dynamic>? ??
                [];
        for (final f in raw) {
          loadedFields.add(Map<String, dynamic>.from(f as Map));
        }
      }

      final newLabels =
          loadedFields.map((f) => f['label'] as String? ?? '').toSet();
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
    }, onError: (e) {
      if (!mounted) return;
      final msg = _friendlyFirestoreError(e);
      if (msg.isEmpty) {
        setState(() {
          _loading = false;
        });
      } else {
        setState(() {
          _error = msg;
          _loading = false;
        });
      }
    });

    // Real-time listener on restaurant_kyc_submissions submission document
    _submissionSub = FirebaseFirestore.instance
        .collection('restaurant_kyc_submissions')
        .doc(user.uid)
        .snapshots()
        .listen((snap) {
      if (mounted) {
        setState(() {
          _existingSubmission =
              snap.exists ? snap.data() as Map<String, dynamic> : null;
        });
      }
    });
  }

  Future<void> _pickImage(String label) async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null && mounted) {
      setState(() {
        _imageFiles[label] = File(picked.path);
      });
    }
  }

  Future<String> _uploadImage(File file, String label, String uid) async {
    final ref = FirebaseStorage.instance.ref().child(
        'kyc/$uid/${label.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.jpg');
    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }

  Future<void> _submitKYC() async {
    for (final f in _fields) {
      final label = f['label'] as String? ?? '';
      final required = f['required'] as bool? ?? false;
      final type = f['type'] as String? ?? 'text';
      if (required) {
        if (type == 'image' && _imageFiles[label] == null) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Please upload image for: $label')));
          return;
        } else if (type != 'image' &&
            (_controllers[label]?.text.trim() ?? '').isEmpty) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Please fill in: $label')));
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

      final restaurantDoc = await FirebaseFirestore.instance
          .collection('restaurants')
          .doc(user.uid)
          .get();
      final restaurantName =
          restaurantDoc.data()?['restaurantName'] ?? 'Unknown';

      final Map<String, dynamic> fieldValues = {};
      for (final f in _fields) {
        final label = f['label'] as String? ?? '';
        final type = f['type'] as String? ?? 'text';
        if (type == 'image') {
          final file = _imageFiles[label];
          fieldValues[label] =
              file != null ? await _uploadImage(file, label, user.uid) : '';
        } else {
          fieldValues[label] = _controllers[label]?.text.trim() ?? '';
        }
      }

      await FirebaseFirestore.instance
          .collection('restaurant_kyc_submissions')
          .doc(user.uid)
          .set({
        'restaurantId': user.uid,
        'restaurantName': restaurantName,
        'fields': fieldValues,
        'status': 'pending',
        'submittedAt': FieldValue.serverTimestamp(),
        'approvedAt': null,
        'rejectionReason': null,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('KYC submitted successfully! Awaiting admin review.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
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
      backgroundColor: AppTheme.gray50,
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing_xl,
                vertical: AppTheme.spacing_2xl),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (widget.goBack != null)
                      widget.goBack!();
                    else
                      Navigator.pop(context);
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: Colors.transparent),
                    child: const Icon(Icons.arrow_back,
                        size: 24, color: AppTheme.darkText),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing_md),
                Text('KYC Verification',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppTheme.darkText, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? _buildErrorView(_error!)
                    : _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_outlined, size: 64, color: AppTheme.gray300),
            const SizedBox(height: 16),
            const Text('Verification Unavailable',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.darkText)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppTheme.textGray)),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                setState(() {
                  _error = null;
                  _loading = true;
                });
                _fieldsSub?.cancel();
                _submissionSub?.cancel();
                _startListeners();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
                child: const Text('Retry',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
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
              Icon(Icons.assignment_outlined,
                  size: 64, color: AppTheme.gray300),
              const SizedBox(height: 16),
              const Text('KYC not configured yet',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkText)),
              const SizedBox(height: 8),
              const Text(
                  'The admin has not set up KYC fields yet. Please check back later.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppTheme.textGray)),
            ],
          ),
        ),
      );
    }
    return _buildForm();
  }

  Widget _buildStatusView() {
    final status =
        (_existingSubmission!['status'] as String? ?? 'pending').toLowerCase();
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
        subtitle = 'Your KYC has been verified by admin.';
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
            'Your KYC is being reviewed by admin. This usually takes 1-2 business days.';
    }

    final fields =
        _existingSubmission!['fields'] as Map<String, dynamic>? ?? {};

    return ListView(
      padding: const EdgeInsets.all(AppTheme.spacing_xl),
      children: [
        Container(
          padding: const EdgeInsets.all(AppTheme.spacing_xl),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [cardColor, cardColor.withOpacity(0.8)]),
            borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
                child: Icon(icon, size: 24, color: Colors.white),
              ),
              const SizedBox(width: AppTheme.spacing_md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.white.withOpacity(0.9))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spacing_xl),
        if (fields.isNotEmpty) ...[
          Text('Submitted Information',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.darkText, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppTheme.spacing_md),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacing_xl),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppTheme.gray200),
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: fields.entries.map((e) {
                final isUrl = e.value is String &&
                    (e.value as String).startsWith('https://');
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.key,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textGray,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      if (isUrl)
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          child: Image.network(e.value as String,
                              height: 160,
                              fit: BoxFit.cover,
                              loadingBuilder: (_, child, p) => p == null
                                  ? child
                                  : const SizedBox(
                                      height: 80,
                                      child: Center(
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2))),
                              errorBuilder: (_, __, ___) => const Text(
                                  'Image unavailable',
                                  style: TextStyle(color: Colors.red))),
                        )
                      else
                        Text(e.value?.toString() ?? '—',
                            style: const TextStyle(
                                fontSize: 15,
                                color: AppTheme.darkText,
                                fontWeight: FontWeight.w600)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        if (status == 'rejected') ...[
          const SizedBox(height: AppTheme.spacing_xl),
          GestureDetector(
            onTap: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) return;
              await FirebaseFirestore.instance
                  .collection('restaurant_kyc_submissions')
                  .doc(user.uid)
                  .delete();
            },
            child: Container(
              padding: const EdgeInsets.all(AppTheme.spacing_md),
              decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
              child: const Center(
                  child: Text('Resubmit KYC',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16))),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildForm() {
    return ListView(
      padding: const EdgeInsets.all(AppTheme.spacing_xl),
      children: [
        Container(
          padding: const EdgeInsets.all(AppTheme.spacing_md),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.08),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                      'Please fill in all required fields. Your information is securely stored.',
                      style: TextStyle(
                          fontSize: 13, color: Colors.blue.shade900))),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spacing_xl),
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
                        color: AppTheme.darkText),
                    children: required
                        ? const [
                            TextSpan(
                                text: ' *', style: TextStyle(color: Colors.red))
                          ]
                        : [],
                  ),
                ),
                const SizedBox(height: 6),
                if (type == 'image')
                  _buildImagePicker(label)
                else
                  TextField(
                    controller: _controllers[label],
                    keyboardType: type == 'number'
                        ? TextInputType.number
                        : type == 'date'
                            ? TextInputType.datetime
                            : TextInputType.text,
                    decoration: InputDecoration(
                      hintText: type == 'date' ? 'DD/MM/YYYY' : 'Enter $label',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 16),
                      border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXl),
                          borderSide:
                              const BorderSide(color: AppTheme.gray200)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXl),
                          borderSide:
                              const BorderSide(color: AppTheme.gray200)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXl),
                          borderSide: const BorderSide(
                              color: AppTheme.primary, width: 2)),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
        const SizedBox(height: AppTheme.spacing_md),
        GestureDetector(
          onTap: _submitting ? null : _submitKYC,
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spacing_md),
            decoration: BoxDecoration(
              color: _submitting ? AppTheme.gray300 : AppTheme.primary,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            ),
            child: Center(
              child: _submitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Submit KYC',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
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
              color: file != null ? AppTheme.primary : AppTheme.gray200,
              width: file != null ? 2 : 1),
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        ),
        child: file != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusXl),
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
                              shape: BoxShape.circle),
                          child: const Icon(Icons.close,
                              color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(20)),
                        child: const Text('Change',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_upload_outlined,
                      size: 36, color: AppTheme.gray300),
                  const SizedBox(height: 8),
                  const Text('Tap to upload image',
                      style: TextStyle(fontSize: 14, color: AppTheme.textGray)),
                  const SizedBox(height: 4),
                  const Text('JPG, PNG supported',
                      style: TextStyle(fontSize: 12, color: AppTheme.gray300)),
                ],
              ),
      ),
    );
  }
}
