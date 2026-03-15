class Wallet {
  final String id;
  final String workerId;
  final double balance;
  final double totalEarnings;
  final double pendingEarnings;
  final List<PayoutMethod> payoutMethods;
  final List<Transaction> transactions;

  Wallet({
    required this.id,
    required this.workerId,
    required this.balance,
    required this.totalEarnings,
    required this.pendingEarnings,
    required this.payoutMethods,
    required this.transactions,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] ?? '',
      workerId: json['workerId'] ?? '',
      balance: (json['balance'] ?? 0.0).toDouble(),
      totalEarnings: (json['totalEarnings'] ?? 0.0).toDouble(),
      pendingEarnings: (json['pendingEarnings'] ?? 0.0).toDouble(),
      payoutMethods:
          (json['payoutMethods'] as List?)
              ?.map((e) => PayoutMethod.fromJson(e))
              .toList() ??
          [],
      transactions:
          (json['transactions'] as List?)
              ?.map((e) => Transaction.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workerId': workerId,
      'balance': balance,
      'totalEarnings': totalEarnings,
      'pendingEarnings': pendingEarnings,
      'payoutMethods': payoutMethods.map((e) => e.toJson()).toList(),
      'transactions': transactions.map((e) => e.toJson()).toList(),
    };
  }
}

class PayoutMethod {
  final String id;
  final String type; // bank, paypal
  final String accountName;
  final String accountNumber;
  final bool isDefault;
  final String status; // verified, pending

  PayoutMethod({
    required this.id,
    required this.type,
    required this.accountName,
    required this.accountNumber,
    required this.isDefault,
    required this.status,
  });

  factory PayoutMethod.fromJson(Map<String, dynamic> json) {
    return PayoutMethod(
      id: json['id'] ?? '',
      type: json['type'] ?? 'bank',
      accountName: json['accountName'] ?? '',
      accountNumber: json['accountNumber'] ?? '',
      isDefault: json['isDefault'] ?? false,
      status: json['status'] ?? 'verified',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'accountName': accountName,
      'accountNumber': accountNumber,
      'isDefault': isDefault,
      'status': status,
    };
  }
}

class Transaction {
  final String id;
  final double amount;
  final String type; // earning, payout, refund
  final String description;
  final DateTime date;
  final String status; // completed, pending

  Transaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.description,
    required this.date,
    required this.status,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      type: json['type'] ?? 'earning',
      description: json['description'] ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      status: json['status'] ?? 'completed',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'type': type,
      'description': description,
      'date': date.toIso8601String(),
      'status': status,
    };
  }
}
