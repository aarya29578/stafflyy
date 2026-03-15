class Shift {
  final String id;
  final String workerId;
  final String jobId;
  final DateTime startTime;
  final DateTime endTime;
  final String status; // scheduled, active, completed, cancelled
  final DateTime? clockInTime;
  final DateTime? clockOutTime;
  final double estimatedEarnings;
  final int breakTimeInMinutes;

  Shift({
    required this.id,
    required this.workerId,
    required this.jobId,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.clockInTime,
    this.clockOutTime,
    required this.estimatedEarnings,
    required this.breakTimeInMinutes,
  });

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      id: json['id'] ?? '',
      workerId: json['workerId'] ?? '',
      jobId: json['jobId'] ?? '',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'])
          : DateTime.now(),
      status: json['status'] ?? 'scheduled',
      clockInTime: json['clockInTime'] != null
          ? DateTime.parse(json['clockInTime'])
          : null,
      clockOutTime: json['clockOutTime'] != null
          ? DateTime.parse(json['clockOutTime'])
          : null,
      estimatedEarnings: json['estimatedEarnings'] is num
          ? (json['estimatedEarnings'] as num).toDouble()
          : double.tryParse(json['estimatedEarnings']?.toString() ?? '') ?? 0.0,
      breakTimeInMinutes: json['breakTimeInMinutes'] is int
          ? json['breakTimeInMinutes']
          : int.tryParse(json['breakTimeInMinutes']?.toString() ?? '') ?? 15,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workerId': workerId,
      'jobId': jobId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'status': status,
      'clockInTime': clockInTime?.toIso8601String(),
      'clockOutTime': clockOutTime?.toIso8601String(),
      'estimatedEarnings': estimatedEarnings,
      'breakTimeInMinutes': breakTimeInMinutes,
    };
  }
}
