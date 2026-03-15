class JobApplication {
  final String id;
  final String workerId;
  final String jobId;
  final DateTime appliedAt;
  final String status; // pending, accepted, rejected
  final DateTime? acceptedAt;

  JobApplication({
    required this.id,
    required this.workerId,
    required this.jobId,
    required this.appliedAt,
    required this.status,
    this.acceptedAt,
  });

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    return JobApplication(
      id: json['id'] ?? '',
      workerId: json['workerId'] ?? '',
      jobId: json['jobId'] ?? '',
      appliedAt: json['appliedAt'] != null
          ? DateTime.parse(json['appliedAt'])
          : DateTime.now(),
      status: json['status'] ?? 'pending',
      acceptedAt: json['acceptedAt'] != null
          ? DateTime.parse(json['acceptedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workerId': workerId,
      'jobId': jobId,
      'appliedAt': appliedAt.toIso8601String(),
      'status': status,
      'acceptedAt': acceptedAt?.toIso8601String(),
    };
  }
}
