class DonationModel {
  final String id;
  final String donorId;
  final String donorName;
  final String requestId;
  final String requestTitle;
  final String organizationName;
  final double amount;
  final String transactionRef;
  final String status; // 'completed', 'pending'
  final DateTime createdAt;

  DonationModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.requestId,
    required this.requestTitle,
    required this.organizationName,
    required this.amount,
    required this.transactionRef,
    this.status = 'completed',
    required this.createdAt,
  });

  factory DonationModel.fromJson(Map<String, dynamic> json) {
    return DonationModel(
      id: json['id'] as String? ?? '',
      donorId: json['donorId'] as String? ?? '',
      donorName: json['donorName'] as String? ?? 'Anonymous Donor',
      requestId: json['requestId'] as String? ?? '',
      requestTitle: json['requestTitle'] as String? ?? 'General Support',
      organizationName: json['organizationName'] as String? ?? 'Verified Shelter',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      transactionRef: json['transactionRef'] as String? ?? 'TXN-0000',
      status: json['status'] as String? ?? 'completed',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'donorId': donorId,
      'donorName': donorName,
      'requestId': requestId,
      'requestTitle': requestTitle,
      'organizationName': organizationName,
      'amount': amount,
      'transactionRef': transactionRef,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
