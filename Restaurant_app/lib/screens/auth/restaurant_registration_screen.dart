import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/app_theme.dart';
import '../../services/location_service.dart';

class RestaurantRegistrationScreen extends StatefulWidget {
  final String phoneNumber;
  final Function(String) onNavigate;

  const RestaurantRegistrationScreen({
    Key? key,
    required this.phoneNumber,
    required this.onNavigate,
  }) : super(key: key);

  @override
  State<RestaurantRegistrationScreen> createState() =>
      _RestaurantRegistrationScreenState();
}

class _RestaurantRegistrationScreenState
    extends State<RestaurantRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _restaurantNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _fssaiController = TextEditingController();

  TimeOfDay? _openingTime;
  TimeOfDay? _closingTime;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Initialize phone controller with the phone number passed from previous screen
    _phoneController.text = widget.phoneNumber;
  }

  @override
  void dispose() {
    _restaurantNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _fssaiController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(BuildContext context, bool isOpening) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isOpening) {
          _openingTime = picked;
        } else {
          _closingTime = picked;
        }
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return 'Select Time';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_openingTime == null || _closingTime == null) {
      setState(() {
        _errorMessage = 'Please select opening and closing times';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('❌ No authenticated user found');
      }

      print('🔵 ═══════════════════════════════════════════════════');
      print('🔵 START: Submitting restaurant registration');
      print('🔵 User UID: ${user.uid}');
      print('🔵 User Email: ${user.email}');
      print('🔵 Email is null: ${user.email == null}');
      print('🔵 Restaurant Name: ${_restaurantNameController.text}');
      print('🔵 Owner Name: ${_ownerNameController.text}');

      // Save to Firestore
      final restaurantData = {
        'uid': user.uid,
        'email': user.email ?? '',
        'restaurantName': _restaurantNameController.text.trim(),
        'ownerName': _ownerNameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'pincode': _pincodeController.text.trim(),
        'fssai': _fssaiController.text.trim(),
        'openingTime': _formatTimeOfDay(_openingTime!),
        'closingTime': _formatTimeOfDay(_closingTime!),
        'approved': false, // 📋 Set to false - waiting for admin approval
        'createdAt': FieldValue.serverTimestamp(),
      };

      print('🟢 Firestore Write Attempt - Collection: restaurants');
      print('🟢 Document ID: ${user.uid}');
      print('🟢 Data being written:');
      restaurantData.forEach((key, value) {
        print('🟢   $key: $value');
      });

      try {
        // Perform the Firestore write
        print('🟡 Starting Firestore write operation...');

        await FirebaseFirestore.instance
            .collection('restaurants')
            .doc(user.uid)
            .set(restaurantData)
            .timeout(
          Duration(seconds: 10),
          onTimeout: () {
            throw Exception(
                'Firestore write timeout - request took more than 10 seconds');
          },
        );

        print('🟢 ✅ Write operation completed WITHOUT errors!');
      } catch (writeError) {
        print('🔴 FIRESTORE WRITE FAILED!');
        print('🔴 Write Error Type: ${writeError.runtimeType}');
        print('🔴 Write Error: $writeError');
        rethrow; // Re-throw to outer catch block
      }

      // Verify the write by reading it back
      print('🟡 Verifying write by reading data back (500ms delay)...');
      await Future.delayed(Duration(milliseconds: 500));

      try {
        final verification = await FirebaseFirestore.instance
            .collection('restaurants')
            .doc(user.uid)
            .get();

        print('🟡 Read verification result. Exists: ${verification.exists}');

        if (verification.exists) {
          final savedData = verification.data();
          print('✅ ═══════════════════════════════════════════════════');
          print('✅ VERIFIED: Data was successfully saved to Firestore!');
          print('✅ Document found with UID: ${verification.id}');
          print('✅ Saved Data:');
          savedData?.forEach((key, value) {
            print('✅   $key: $value');
          });
          print('✅ ═══════════════════════════════════════════════════');
        } else {
          print('🔴 ═══════════════════════════════════════════════════');
          print('🔴 CRITICAL: Write said completed but READ FOUND NO DATA!');
          print('🔴 This indicates a Firestore security rule issue.');
          print('🔴 The document was not created or cannot be read back.');
          print('🔴 ═══════════════════════════════════════════════════');
          throw Exception(
              'VERIFICATION FAILED: Data was not found after write. '
              'Likely Firestore security rules are blocking the write. '
              'Check Firestore console for the staf-e55a4 project.');
        }
      } catch (readError) {
        print('🔴 VERIFICATION READ FAILED!');
        print('🔴 Read Error Type: ${readError.runtimeType}');
        print('🔴 Read Error: $readError');
        rethrow;
      }

      // Navigate to waiting screen only if verification passed
      if (mounted) {
        // Request location permission and save location
        final hasPermission =
            await LocationService.requestLocationPermission(context);

        if (hasPermission) {
          final position = await LocationService.getCurrentLocation();

          if (position != null) {
            await LocationService.saveRestaurantLocation(
              restaurantId: user.uid,
              latitude: position.latitude,
              longitude: position.longitude,
            );
          }
        }

        widget.onNavigate('waiting');
      }
    } catch (e, stackTrace) {
      print('🔴 ═══════════════════════════════════════════════════');
      print('🔴 ERROR: Registration submission FAILED!');
      print('🔴 Error Type: ${e.runtimeType}');
      print('🔴 Error message: $e');
      print('🔴 ');
      print('🔴 Stack trace:');
      print('🔴 $stackTrace');
      print('🔴 ═══════════════════════════════════════════════════');
      setState(() {
        _errorMessage = 'Failed to submit registration: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Restaurant Registration',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacing_xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete Your Profile',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppTheme.spacing_md),
                Text(
                  'Please provide your restaurant details',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.gray500,
                      ),
                ),
                const SizedBox(height: AppTheme.spacing_2xl),

                // Error message
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacing_md),
                    decoration: BoxDecoration(
                      color: AppTheme.warningRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.warningRed,
                          ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing_lg),
                ],

                // Restaurant Name
                _buildTextField(
                  controller: _restaurantNameController,
                  label: 'Restaurant Name',
                  hint: 'Enter restaurant name',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Restaurant name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spacing_lg),

                // Owner Name
                _buildTextField(
                  controller: _ownerNameController,
                  label: 'Owner Name',
                  hint: 'Enter owner name',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Owner name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spacing_lg),

                // Phone Number
                _buildTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  hint: 'Enter your phone number',
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Phone number is required';
                    }
                    if (value.replaceAll(RegExp(r'[^\d]'), '').length < 10) {
                      return 'Phone number must be at least 10 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spacing_lg),

                // Restaurant Address
                _buildTextField(
                  controller: _addressController,
                  label: 'Restaurant Address',
                  hint: 'Enter complete address',
                  maxLines: 2,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Address is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spacing_lg),

                // City
                _buildTextField(
                  controller: _cityController,
                  label: 'City',
                  hint: 'Enter city',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'City is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spacing_lg),

                // State
                _buildTextField(
                  controller: _stateController,
                  label: 'State',
                  hint: 'Enter state',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'State is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spacing_lg),

                // Pincode
                _buildTextField(
                  controller: _pincodeController,
                  label: 'Pincode',
                  hint: 'Enter pincode',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Pincode is required';
                    }
                    if (value.length != 6) {
                      return 'Pincode must be 6 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spacing_lg),

                // FSSAI License Number
                _buildTextField(
                  controller: _fssaiController,
                  label: 'FSSAI License Number',
                  hint: 'Enter FSSAI license number',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'FSSAI license number is required';
                    }
                    if (value.length != 14) {
                      return 'FSSAI license must be 14 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spacing_lg),

                // Opening Time
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Opening Time',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing_sm),
                    InkWell(
                      onTap: () => _selectTime(context, true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacing_lg,
                          vertical: AppTheme.spacing_md,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.gray50,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: AppTheme.gray200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatTimeOfDay(_openingTime),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: _openingTime == null
                                        ? AppTheme.gray400
                                        : AppTheme.darkText,
                                  ),
                            ),
                            const Icon(
                              Icons.access_time,
                              color: AppTheme.gray400,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacing_lg),

                // Closing Time
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Closing Time',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: AppTheme.spacing_sm),
                    InkWell(
                      onTap: () => _selectTime(context, false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacing_lg,
                          vertical: AppTheme.spacing_md,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.gray50,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: AppTheme.gray200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatTimeOfDay(_closingTime),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: _closingTime == null
                                        ? AppTheme.gray400
                                        : AppTheme.darkText,
                                  ),
                            ),
                            const Icon(
                              Icons.access_time,
                              color: AppTheme.gray400,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacing_3xl),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitRegistration,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTheme.spacing_lg,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Submit Registration',
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    TextEditingController? controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: AppTheme.spacing_sm),
        TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.gray400,
                ),
            filled: true,
            fillColor: enabled ? AppTheme.gray50 : AppTheme.gray100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              borderSide: const BorderSide(color: AppTheme.gray200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              borderSide: const BorderSide(color: AppTheme.gray200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              borderSide: const BorderSide(color: AppTheme.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              borderSide: const BorderSide(color: AppTheme.warningRed),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing_lg,
              vertical: AppTheme.spacing_md,
            ),
          ),
        ),
      ],
    );
  }
}
