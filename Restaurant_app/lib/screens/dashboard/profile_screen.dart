import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_theme.dart';
import '../../services/restaurant_service.dart';

class ProfileScreen extends StatefulWidget {
  final Function(String) onNavigate;

  const ProfileScreen({Key? key, required this.onNavigate}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _restaurantData;
  String? _avatarInitials;
  String? _kycStatus; // 'pending' | 'approved' | 'rejected' | null

  @override
  void initState() {
    super.initState();
    _loadRestaurantData();
  }

  Future<void> _loadRestaurantData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      final data = await RestaurantService.getRestaurantData();

      String? kycStatus;
      if (user != null) {
        final kycSnap = await FirebaseFirestore.instance
            .collection('restaurant_kyc_submissions')
            .doc(user.uid)
            .get();
        if (kycSnap.exists) {
          kycStatus =
              (kycSnap.data() as Map<String, dynamic>)['status'] as String?;
        }
      }

      if (data != null) {
        setState(() {
          _restaurantData = data;
          _kycStatus = kycStatus;

          // Generate avatar initials from restaurant name
          String name = data['restaurantName'] ?? 'R';
          _avatarInitials = name.substring(0, 1).toUpperCase();
          if (name.split(' ').length > 1) {
            _avatarInitials =
                name.split(' ').map((e) => e[0]).take(2).join().toUpperCase();
          }

          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'No restaurant profile found';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading profile: $e';
        _isLoading = false;
      });
      print('Error loading restaurant data: $e');
    }
  }

  final List<Map<String, dynamic>> menuItems = [
    {
      'icon': Icons.business,
      'label': 'Branch Management',
      'screen': 'branch-management',
      'iconColor': Colors.blue,
      'bgColor': const Color(0xFFEFF6FF),
    },
    {
      'icon': Icons.bar_chart,
      'label': 'Analytics Dashboard',
      'screen': 'analytics',
      'iconColor': Colors.purple,
      'bgColor': const Color(0xFFF5F3FF),
    },
    {
      'icon': Icons.receipt_long,
      'label': 'Payment History',
      'screen': 'payment-history',
      'iconColor': Colors.green,
      'bgColor': const Color(0xFFF0FDF4),
    },
    {
      'icon': Icons.workspace_premium,
      'label': 'KYC Verification',
      'screen': 'kyc',
      'iconColor': Colors.orange,
      'bgColor': const Color(0xFFFFF7ED),
    },
    {
      'icon': Icons.settings,
      'label': 'Settings',
      'screen': 'settings',
      'iconColor': AppTheme.darkText,
      'bgColor': const Color(0xFFF3F4F6),
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Show loading indicator while fetching data
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.grey.shade50,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
              ),
              const SizedBox(height: 16),
              const Text('Loading your profile...'),
            ],
          ),
        ),
      );
    }

    // Show error message if profile couldn't be loaded
    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.grey.shade50,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(_errorMessage ?? 'Error loading profile'),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _loadRestaurantData();
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // ── Profile Header Section ─────────────────────────────────────
              Container(
                color: Colors.grey.shade50,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Avatar centered at top
                    Stack(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                              ),
                            ],
                            color: Colors.teal,
                          ),
                          child: Center(
                            child: Text(
                              _avatarInitials ?? 'R',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Name with edit icon (centered)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _restaurantData?['restaurantName'] ?? 'Restaurant',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.secondary,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => widget.onNavigate('edit-profile'),
                          child: const Icon(
                            Icons.edit,
                            color: AppTheme.primary,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _restaurantData?['restaurantType'] ?? '',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.gray600,
                          ),
                    ),
                    const SizedBox(height: 16),
                    // Stats row (two cards)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildStatCard(
                          _restaurantData?['restaurantType'] ?? 'N/A',
                          'Type',
                        ),
                        const SizedBox(width: 16),
                        _buildStatCard(
                          _kycStatus == 'approved'
                              ? 'Verified'
                              : _kycStatus == 'rejected'
                                  ? 'Rejected'
                                  : _kycStatus == 'pending'
                                      ? 'Pending'
                                      : 'N/A',
                          'KYC',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Info Card ────────────────────────────────────────────────
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.gray200),
                ),
                child: Column(
                  children: [
                    _buildInfoRow(
                      Icons.email_outlined,
                      'Email',
                      FirebaseAuth.instance.currentUser?.email ??
                          _restaurantData?['email'] ??
                          '–',
                    ),
                    _buildInfoRow(
                      Icons.phone_outlined,
                      'Phone',
                      _restaurantData?['phone'] ?? '–',
                    ),
                    _buildInfoRow(
                      Icons.location_city_outlined,
                      'City',
                      _restaurantData?['city'] ?? '–',
                    ),
                    _buildInfoRow(
                      Icons.location_on_outlined,
                      'Address',
                      _restaurantData?['address'] ?? 'Not provided',
                    ),
                  ],
                ),
              ),

              // ── Navigation Options ────────────────────────────────────────
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  children: [
                    ...menuItems.map(
                      (item) => _buildMenuItem(
                        item['icon'] as IconData,
                        item['label'] as String,
                        item['screen'] as String,
                        item['iconColor'] as Color,
                        item['bgColor'] as Color,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => widget.onNavigate('logout'),
                      child: _buildLogoutButton(),
                    ),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.gray200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.secondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.subtle),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.subtle),
          const SizedBox(width: 10),
          Text(
            '$label:',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.secondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, color: AppTheme.subtle),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, String screen,
      Color iconColor, Color bgColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => widget.onNavigate(screen),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.gray200),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(child: Icon(icon, size: 18, color: iconColor)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.secondary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, size: 18, color: AppTheme.subtle),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.gray200),
      ),
      child: const Row(
        children: [
          Text(
            'Log Out',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.red,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}
