import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class PaymentHistoryScreen extends StatefulWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const PaymentHistoryScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final List<Map<String, dynamic>> _payments = [
    {
      'id': 1,
      'worker': 'Maria Santos',
      'avatar': 'MS',
      'role': 'Server',
      'date': 'Dec 24, 2024',
      'amount': 108,
      'status': 'Paid',
      'hours': 6,
    },
    {
      'id': 2,
      'worker': 'James Wilson',
      'avatar': 'JW',
      'role': 'Chef',
      'date': 'Dec 23, 2024',
      'amount': 160,
      'status': 'Paid',
      'hours': 8,
    },
    {
      'id': 3,
      'worker': 'Sarah Johnson',
      'avatar': 'SJ',
      'role': 'Bartender',
      'date': 'Dec 22, 2024',
      'amount': 144,
      'status': 'Paid',
      'hours': 8,
    },
    {
      'id': 4,
      'worker': 'Michael Chen',
      'avatar': 'MC',
      'role': 'Kitchen Staff',
      'date': 'Dec 21, 2024',
      'amount': 120,
      'status': 'Processing',
      'hours': 8,
    },
    {
      'id': 5,
      'worker': 'Emily Brown',
      'avatar': 'EB',
      'role': 'Server',
      'date': 'Dec 20, 2024',
      'amount': 90,
      'status': 'Paid',
      'hours': 5,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final totalPaid = _payments
        .where((p) => p['status'] == 'Paid')
        .fold(0, (sum, p) => sum + p['amount'] as int);

    return Scaffold(
      backgroundColor: AppTheme.gray50,
      body: Column(
        children: [
          // Header with back button and title
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing_xl,
              vertical: AppTheme.spacing_2xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (widget.goBack != null) {
                          widget.goBack!();
                        } else {
                          Navigator.pop(context);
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
                      'Payment History',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: AppTheme.darkText,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacing_xl),
                // Total Summary Card
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacing_xl),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primary,
                        const Color(0xFFD67635),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Paid This Month',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${totalPaid.toString()}',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 32,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_payments.length} transactions',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Payments List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing_xl,
                vertical: AppTheme.spacing_md,
              ),
              children: List.generate(
                _payments.length,
                (index) => Column(
                  children: [
                    _buildPaymentCard(_payments[index]),
                    if (index < _payments.length - 1)
                      const SizedBox(height: AppTheme.spacing_md),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(Map<String, dynamic> payment) {
    final isPaid = payment['status'] == 'Paid';

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing_md),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.gray200),
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primary,
                  const Color(0xFFD67635),
                ],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            ),
            child: Center(
              child: Text(
                payment['avatar'] as String,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacing_md),
          // Worker info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      payment['worker'] as String,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.darkText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      '\$${payment['amount']}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.darkText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${payment['role']} • ${payment['hours']}h',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.gray600,
                          ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isPaid
                            ? Colors.green.withOpacity(0.1)
                            : const Color(0xFFFFF4ED),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isPaid ? Icons.check_circle : Icons.access_time,
                            size: 12,
                            color: isPaid ? Colors.green : AppTheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            payment['status'] as String,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: isPaid ? Colors.green : Colors.black,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  payment['date'] as String,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.gray500,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
