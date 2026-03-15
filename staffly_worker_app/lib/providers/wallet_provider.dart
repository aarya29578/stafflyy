import 'package:flutter/material.dart';
import 'package:staffly_worker_app/models/wallet.dart';

class WalletProvider extends ChangeNotifier {
  Wallet? _wallet;
  bool _isLoading = false;
  String? _error;

  Wallet? get wallet => _wallet;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Mock wallet for demonstration
  void initializeMockWallet(String workerId) {
    _wallet = Wallet(
      id: workerId,
      workerId: workerId,
      balance: 84.50,
      totalEarnings: 2350.00,
      pendingEarnings: 150.00,
      payoutMethods: [
        PayoutMethod(
          id: '1',
          type: 'bank',
          accountName: 'Bank •••• 1234',
          accountNumber: '****1234',
          isDefault: true,
          status: 'verified',
        ),
        PayoutMethod(
          id: '2',
          type: 'paypal',
          accountName: 'PayPal',
          accountNumber: 'alex@example.com',
          isDefault: false,
          status: 'verified',
        ),
      ],
      transactions: [
        Transaction(
          id: '1',
          amount: 42.50,
          type: 'payout',
          description: 'Instant Payout - Paid to Bank',
          date: DateTime.now().subtract(const Duration(days: 1)),
          status: 'completed',
        ),
        Transaction(
          id: '2',
          amount: 168.00,
          type: 'payout',
          description: 'Weekly Payout - Paid to PayPal',
          date: DateTime.now().subtract(const Duration(days: 7)),
          status: 'completed',
        ),
      ],
    );
    notifyListeners();
  }

  void addPayoutMethod(PayoutMethod method) {
    if (_wallet != null) {
      _wallet!.payoutMethods.add(method);
      notifyListeners();
    }
  }

  void removePayoutMethod(String methodId) {
    if (_wallet != null) {
      _wallet!.payoutMethods.removeWhere((method) => method.id == methodId);
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
