class AuditLogModel {
  final String id;
  final String actorName;
  final String actorRole;
  final String action;
  final String details;
  final DateTime timestamp;

  AuditLogModel({
    required this.id,
    required this.actorName,
    required this.actorRole,
    required this.action,
    required this.details,
    required this.timestamp,
  });

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: json['id'] as String? ?? '',
      actorName: json['actorName'] as String? ?? 'System',
      actorRole: json['actorRole'] as String? ?? 'admin',
      action: json['action'] as String? ?? 'GENERAL_AUDIT',
      details: json['details'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'actorName': actorName,
      'actorRole': actorRole,
      'action': action,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
