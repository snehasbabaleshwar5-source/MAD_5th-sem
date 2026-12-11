class SupportRequestModel {
  final String id;
  final String organizationId;
  final String organizationName;
  final String category; // Education, Healthcare, Food, Clothing, Shelter, Emergency
  final String title;
  final String description;
  final double requiredAmount;
  final double fundedAmount;
  final String verificationStatus; // verified, pending, rejected
  final String status; // active, completed, closed
  final String? beneficiaryPseudonymId;
  final DateTime createdAt;

  SupportRequestModel({
    required this.id,
    required this.organizationId,
    required this.organizationName,
    required this.category,
    required this.title,
    required this.description,
    required this.requiredAmount,
    required this.fundedAmount,
    required this.verificationStatus,
    this.status = 'active',
    this.beneficiaryPseudonymId,
    required this.createdAt,
  });

  double get remainingAmount => (requiredAmount - fundedAmount).clamp(0.0, requiredAmount);
  double get progressPercent => requiredAmount > 0 ? (fundedAmount / requiredAmount).clamp(0.0, 1.0) : 0.0;
  bool get isFullyFunded => fundedAmount >= requiredAmount;
  bool get isVerified => verificationStatus == 'verified';

  factory SupportRequestModel.fromJson(Map<String, dynamic> json) {
    return SupportRequestModel(
      id: json['id'] as String? ?? '',
      organizationId: json['organizationId'] as String? ?? '',
      organizationName: json['organizationName'] as String? ?? 'Verified NGO Care',
      category: json['category'] as String? ?? 'Education',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      requiredAmount: (json['requiredAmount'] as num?)?.toDouble() ?? 0.0,
      fundedAmount: (json['fundedAmount'] as num?)?.toDouble() ?? 0.0,
      verificationStatus: json['verificationStatus'] as String? ?? 'pending',
      status: json['status'] as String? ?? 'active',
      beneficiaryPseudonymId: json['beneficiaryPseudonymId'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'category': category,
      'title': title,
      'description': description,
      'requiredAmount': requiredAmount,
      'fundedAmount': fundedAmount,
      'verificationStatus': verificationStatus,
      'status': status,
      'beneficiaryPseudonymId': beneficiaryPseudonymId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  SupportRequestModel copyWith({
    String? id,
    String? organizationId,
    String? organizationName,
    String? category,
    String? title,
    String? description,
    double? requiredAmount,
    double? fundedAmount,
    String? verificationStatus,
    String? status,
    String? beneficiaryPseudonymId,
    DateTime? createdAt,
  }) {
    return SupportRequestModel(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      organizationName: organizationName ?? this.organizationName,
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      requiredAmount: requiredAmount ?? this.requiredAmount,
      fundedAmount: fundedAmount ?? this.fundedAmount,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      status: status ?? this.status,
      beneficiaryPseudonymId: beneficiaryPseudonymId ?? this.beneficiaryPseudonymId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
