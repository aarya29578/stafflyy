import 'package:cloud_firestore/cloud_firestore.dart';

class Application {
  final String id;
  final String workerId;
  final String shiftId;
  final String restaurantId;
  final String status; // applied, accepted, rejected, withdrawn
  final DateTime appliedAt;
  final String shiftRole;
  final Timestamp? shiftDate;
  final String shiftTime;
  final double payRate;

  Application({
    required this.id,
    required this.workerId,
    required this.shiftId,
    required this.restaurantId,
    required this.status,
    required this.appliedAt,
    required this.shiftRole,
    this.shiftDate,
    required this.shiftTime,
    required this.payRate,
  });

  /// Create from Firestore document
  factory Application.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate = DateTime.now();
    if (json['appliedAt'] is Timestamp) {
      parsedDate = (json['appliedAt'] as Timestamp).toDate();
    } else if (json['appliedAt'] is String) {
      parsedDate = DateTime.parse(json['appliedAt']);
    }

    return Application(
      id: json['id'] ?? '',
      workerId: json['workerId'] ?? '',
      shiftId: json['shiftId'] ?? '',
      restaurantId: json['restaurantId'] ?? '',
      status: json['status'] ?? 'applied',
      appliedAt: parsedDate,
      shiftRole: json['shiftRole'] ?? '',
      shiftDate: json['shiftDate'] as Timestamp?,
      shiftTime: json['shiftTime'] ?? '',
      payRate: json['payRate'] is num
          ? (json['payRate'] as num).toDouble()
          : double.tryParse(json['payRate']?.toString() ?? '') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workerId': workerId,
      'shiftId': shiftId,
      'restaurantId': restaurantId,
      'status': status,
      'appliedAt': appliedAt,
      'shiftRole': shiftRole,
      'shiftDate': shiftDate,
      'shiftTime': shiftTime,
      'payRate': payRate,
    };
  }

  Application copyWith({
    String? id,
    String? workerId,
    String? shiftId,
    String? restaurantId,
    String? status,
    DateTime? appliedAt,
    String? shiftRole,
    Timestamp? shiftDate,
    String? shiftTime,
    double? payRate,
  }) {
    return Application(
      id: id ?? this.id,
      workerId: workerId ?? this.workerId,
      shiftId: shiftId ?? this.shiftId,
      restaurantId: restaurantId ?? this.restaurantId,
      status: status ?? this.status,
      appliedAt: appliedAt ?? this.appliedAt,
      shiftRole: shiftRole ?? this.shiftRole,
      shiftDate: shiftDate ?? this.shiftDate,
      shiftTime: shiftTime ?? this.shiftTime,
      payRate: payRate ?? this.payRate,
    );
  }
}
