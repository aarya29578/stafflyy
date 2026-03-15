import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../core/theme/app_theme.dart';

class PostShiftsScreen extends StatefulWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const PostShiftsScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<PostShiftsScreen> createState() => _PostShiftsScreenState();
}

class _PostShiftsScreenState extends State<PostShiftsScreen> {
  final Map<String, dynamic> formData = {
    'role': '',
    'date': '',
    'startTime': '',
    'endTime': '',
    'payRate': '',
    'positions': '1',
    'requirements': '',
    'frequency': 'one-time',
  };

  final Map<String, bool> requirementCheckboxes = {
    'Qualified': false,
    'Punctual': false,
    'Experienced': false,
    'Professional': false,
  };

  String _restaurantAddress = '';
  String _restaurantName = '';

  @override
  void initState() {
    super.initState();
    _loadRestaurantData();
  }

  Future<void> _loadRestaurantData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('restaurants')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          final data = doc.data();
          setState(() {
            _restaurantAddress = data?['address'] ?? '';
            _restaurantName = data?['restaurantName'] ?? 'Your Restaurant';
          });
        }
      }
    } catch (e) {
      print('Error loading restaurant data: $e');
    }
  }

  Future<void> _handleSubmit() async {
    try {
      // Validate form
      if (formData['role'].isEmpty ||
          formData['date'].isEmpty ||
          formData['startTime'].isEmpty ||
          formData['endTime'].isEmpty ||
          formData['payRate'].isEmpty ||
          formData['positions'].isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields')),
        );
        return;
      }

      if (_restaurantAddress.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Restaurant address not found. Please update your profile.')),
        );
        return;
      }

      // Get current user
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('🔴 [SHIFT DEBUG] User not authenticated');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not authenticated')),
        );
        return;
      }

      print('🟢 [SHIFT DEBUG] User authenticated: ${user.uid}');

      // Show loading
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Posting shift...')),
        );
      }

      // Parse date and time to create shiftStartTime timestamp
      final dateTime =
          DateTime.parse('${formData['date']} ${formData['startTime']}:00');

      print('🟢 [SHIFT DEBUG] DateTime parsed: $dateTime');

      // Create shift document in Firestore
      print('🟢 [SHIFT DEBUG] Starting Firestore write...');
      print('🟢 [SHIFT DEBUG] Writing to collection: shifts');
      print('🟢 [SHIFT DEBUG] Shift data:');
      print('   - restaurantId: ${user.uid}');
      print('   - role: ${formData['role']}');
      print('   - date: ${formData['date']}');
      print('   - startTime: ${formData['startTime']}');
      print('   - endTime: ${formData['endTime']}');
      print('   - location: ${formData['location']}');
      print('   - payRate: ${double.tryParse(formData['payRate'])}');
      print('   - positionsAvailable: ${int.tryParse(formData['positions'])}');
      print('   - status: open');
      print('   - shiftStartTime: $dateTime');

      final shiftsRef = FirebaseFirestore.instance.collection('shifts');
      final docRef = await shiftsRef.add({
        'restaurantId': user.uid,
        'restaurantName': _restaurantName,
        'role': formData['role'],
        'date': formData['date'],
        'startTime': formData['startTime'],
        'endTime': formData['endTime'],
        'location': _restaurantAddress,
        'payRate': double.tryParse(formData['payRate']) ?? 0.0,
        'positionsAvailable': int.tryParse(formData['positions']) ?? 1,
        'positionsFilled': 0,
        'status': 'open',
        'totalApplications': 0,
        'shiftStartTime': Timestamp.fromDate(dateTime),
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('🟢 [SHIFT DEBUG] ✅ Shift created successfully!');
      print('🟢 [SHIFT DEBUG] Shift ID: ${docRef.id}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Shift posted successfully!')),
        );
        widget.onNavigate('applications');
      }
    } catch (e) {
      print('🔴 [SHIFT DEBUG] ❌ Error posting shift: $e');
      print('🔴 [SHIFT DEBUG] Error type: ${e.runtimeType}');
      if (e is FirebaseException) {
        print('🔴 [SHIFT DEBUG] Firebase Error Code: ${e.code}');
        print('🔴 [SHIFT DEBUG] Firebase Error Message: ${e.message}');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.gray50,
      body: Column(
        children: [
          // Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing_xl,
              vertical: AppTheme.spacing_2xl,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (widget.goBack != null) {
                      widget.goBack!();
                    } else {
                      widget.onNavigate('home');
                    }
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: Colors.transparent),
                    child: Icon(Icons.arrow_back,
                        size: 24, color: AppTheme.darkText),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing_md),
                Text(
                  'Post New Shift',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppTheme.darkText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),

          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacing_xl),
              child: Column(
                children: [
                  // Role
                  _buildFormField(
                    context,
                    'Role',
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                        border: Border.all(color: AppTheme.gray200),
                      ),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        underline: const SizedBox(),
                        value:
                            formData['role'].isEmpty ? null : formData['role'],
                        hint: const Text('Select role',
                            style: TextStyle(color: AppTheme.gray600)),
                        items: ['Waiter']
                            .map((role) => DropdownMenuItem(
                                  value: role,
                                  child: Text(role),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            formData['role'] = value ?? '';
                          });
                        },
                      ),
                    ),
                  ),

                  // Date
                  _buildFormField(
                    context,
                    'Date',
                    GestureDetector(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 90)),
                        );
                        if (date != null) {
                          setState(() {
                            formData['date'] =
                                '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppTheme.gray200),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXl),
                        ),
                        child: Center(
                          child: Text(
                            formData['date'].isEmpty
                                ? 'Select date'
                                : formData['date'],
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: formData['date'].isEmpty
                                      ? AppTheme.gray600
                                      : AppTheme.darkText,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Time Range
                  Row(
                    children: [
                      Expanded(
                        child: _buildFormField(
                          context,
                          'Start Time',
                          GestureDetector(
                            onTap: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                              );
                              if (time != null) {
                                setState(() {
                                  formData['startTime'] =
                                      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: AppTheme.gray200),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusXl),
                              ),
                              child: Center(
                                child: Text(
                                  formData['startTime'].isEmpty
                                      ? 'Select'
                                      : formData['startTime'],
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: formData['startTime'].isEmpty
                                            ? AppTheme.gray600
                                            : AppTheme.darkText,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacing_md),
                      Expanded(
                        child: _buildFormField(
                          context,
                          'End Time',
                          GestureDetector(
                            onTap: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                              );
                              if (time != null) {
                                setState(() {
                                  formData['endTime'] =
                                      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: AppTheme.gray200),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusXl),
                              ),
                              child: Center(
                                child: Text(
                                  formData['endTime'].isEmpty
                                      ? 'Select'
                                      : formData['endTime'],
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: formData['endTime'].isEmpty
                                            ? AppTheme.gray600
                                            : AppTheme.darkText,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Pay Rate
                  _buildFormField(
                    context,
                    'Pay Rate',
                    TextField(
                      keyboardType: TextInputType.number,
                      onChanged: (value) => formData['payRate'] = value,
                      decoration: InputDecoration(
                        hintText: 'Per hour',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXl),
                          borderSide: const BorderSide(color: AppTheme.gray200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXl),
                          borderSide: const BorderSide(color: AppTheme.gray200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXl),
                          borderSide: const BorderSide(
                              color: AppTheme.primary, width: 2),
                        ),
                        prefixIcon: const Icon(Icons.attach_money,
                            color: AppTheme.gray400, size: 20),
                      ),
                    ),
                  ),

                  // Number of Positions
                  _buildFormField(
                    context,
                    'Number of Positions',
                    TextField(
                      keyboardType: TextInputType.number,
                      onChanged: (value) => formData['positions'] = value,
                      decoration: InputDecoration(
                        hintText: 'e.g. 1',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXl),
                          borderSide: const BorderSide(color: AppTheme.gray200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXl),
                          borderSide: const BorderSide(color: AppTheme.gray200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXl),
                          borderSide: const BorderSide(
                              color: AppTheme.primary, width: 2),
                        ),
                        prefixIcon: const Icon(Icons.people,
                            color: AppTheme.gray400, size: 20),
                      ),
                    ),
                  ),

                  // Requirements
                  _buildFormField(
                    context,
                    'Requirements & Notes',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Checkboxes
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusXl),
                            border: Border.all(color: AppTheme.gray200),
                          ),
                          child: Column(
                            children:
                                requirementCheckboxes.keys.map((requirement) {
                              return CheckboxListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                title: Text(
                                  requirement,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.darkText,
                                  ),
                                ),
                                value: requirementCheckboxes[requirement],
                                activeColor: AppTheme.primary,
                                onChanged: (bool? value) {
                                  setState(() {
                                    requirementCheckboxes[requirement] =
                                        value ?? false;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Text field for additional notes
                        TextField(
                          maxLines: 3,
                          onChanged: (value) =>
                              formData['requirements'] = value,
                          decoration: InputDecoration(
                            hintText:
                                'Additional notes, special skills, dress code...',
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 16),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusXl),
                              borderSide:
                                  const BorderSide(color: AppTheme.gray200),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusXl),
                              borderSide:
                                  const BorderSide(color: AppTheme.gray200),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusXl),
                              borderSide: const BorderSide(
                                  color: AppTheme.primary, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Shift Frequency
                  _buildFormField(
                    context,
                    'Shift Frequency',
                    Column(
                      children: [
                        _buildFrequencyOption(
                          'One Time',
                          'Single shift',
                          'one-time',
                          formData['frequency'] == 'one-time',
                        ),
                        const SizedBox(height: 8),
                        _buildFrequencyOption(
                          'Recurring',
                          'Repeat weekly',
                          'recurring',
                          formData['frequency'] == 'recurring',
                        ),
                        const SizedBox(height: 8),
                        _buildFrequencyOption(
                          'Weekday',
                          'Monday to Friday',
                          'weekday',
                          formData['frequency'] == 'weekday',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // Post Button
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing_xl,
              vertical: AppTheme.spacing_md,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: GestureDetector(
              onTap: _handleSubmit,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'Post Shift',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormField(BuildContext context, String label, Widget field) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.darkText,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
          ),
          const SizedBox(height: 6),
          field,
        ],
      ),
    );
  }

  Widget _buildFrequencyOption(
    String title,
    String subtitle,
    String value,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          formData['frequency'] = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.gray200,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppTheme.primary : AppTheme.gray400,
                  width: 2,
                ),
                color: isSelected ? AppTheme.primary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textGray,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
