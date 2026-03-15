import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:staffly_worker_app/theme/app_theme.dart';
import 'package:staffly_worker_app/routes/app_routes.dart';
import 'package:staffly_worker_app/widgets/primary_button.dart';

/// Shown only to new users who have not yet completed their worker profile.
/// Existing users (profileCompleted == true) bypass this screen entirely.
class WorkerSetupScreen extends StatefulWidget {
  const WorkerSetupScreen({Key? key}) : super(key: key);

  @override
  State<WorkerSetupScreen> createState() => _WorkerSetupScreenState();
}

class _WorkerSetupScreenState extends State<WorkerSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  final _hobbiesController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _hobbiesController.dispose();
    super.dispose();
  }

  Future<void> _submitProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Not authenticated');

      // Parse comma-separated hobbies
      final hobbies = _hobbiesController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      await FirebaseFirestore.instance.collection('workers').doc(user.uid).set({
        'uid': user.uid,
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': user.email ?? '',
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'hobbies': hobbies,
        'profileCompleted': true,
        'profileImageUrl': user.photoURL ?? '',
        'rating': 0.0,
        'shiftsCompleted': 0,
        'status': 'offline',
        'isVerified': false,
        'bio': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        // Profile setup complete — clear entire stack so back never returns to auth flow
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving profile: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Complete Your Profile',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.secondary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tell us about yourself',
                  style: TextStyle(fontSize: 14, color: AppColors.subtle),
                ),
                const SizedBox(height: 28),

                // Full Name
                _buildLabel('Full Name'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    'Enter your full name',
                    Icons.person,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Name is required'
                      : null,
                ),
                const SizedBox(height: 20),

                // Phone Number
                _buildLabel('Phone Number'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration('+91 9876543210', Icons.phone),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Phone is required'
                      : null,
                ),
                const SizedBox(height: 20),

                // Address
                _buildLabel('Address'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _addressController,
                  maxLines: 1,
                  decoration: _inputDecoration(
                    'Enter your address',
                    Icons.location_on_outlined,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Address is required'
                      : null,
                ),
                const SizedBox(height: 20),

                // City
                _buildLabel('City'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _cityController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    'Your city',
                    Icons.location_city,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'City is required'
                      : null,
                ),
                const SizedBox(height: 20),

                // Hobbies
                _buildLabel('Hobbies'),
                const SizedBox(height: 4),
                Text(
                  'Separate multiple hobbies with commas',
                  style: TextStyle(fontSize: 11, color: AppColors.subtle),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _hobbiesController,
                  decoration: _inputDecoration(
                    'e.g. Cooking, Music, Sports',
                    Icons.star_outline,
                  ),
                ),
                const SizedBox(height: 40),

                // Submit Button
                PrimaryButton(
                  text: 'Save & Continue',
                  isLoading: _isLoading,
                  onPressed: _submitProfile,
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: AppColors.secondary,
        letterSpacing: 1.1,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      prefixIcon: Icon(icon, color: AppColors.subtle, size: 20),
    );
  }
}
