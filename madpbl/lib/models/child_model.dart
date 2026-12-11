class ChildModel {
  final String id; // Unique Pseudonymous ID e.g. CHD-2026-1042 (JJ Act Sec 74 compliant)
  final String alias; // Code name e.g. "Little Sparrow", "Brave Star"
  final String ageGroup; // '6-10 years', '11-14 years', '15-18 years'
  final String gender;
  final String shelterLocation;
  final bool guardianConsent;
  final bool childAssent;
  final DateTime consentTimestamp;
  final int? lastScreeningScore;
  final String riskLevel; // 'low', 'moderate', 'high', 'pending'
  final String? assignedCounsellor;
  final String educationStatus; // 'Out of School', 'Remedial Bridge Course', 'Formal School'
  final String? educationalNeed;
  final double sponsorshipTarget;
  final double sponsorshipReceived;
  final DateTime createdAt;
  final List<String> caseworkerNotes;

  const ChildModel({
    required this.id,
    required this.alias,
    required this.ageGroup,
    required this.gender,
    required this.shelterLocation,
    required this.guardianConsent,
    required this.childAssent,
    required this.consentTimestamp,
    this.lastScreeningScore,
    this.riskLevel = 'pending',
    this.assignedCounsellor,
    this.educationStatus = 'Remedial Bridge Course',
    this.educationalNeed,
    this.sponsorshipTarget = 0.0,
    this.sponsorshipReceived = 0.0,
    required this.createdAt,
    this.caseworkerNotes = const [],
  });

  bool get isScreened => lastScreeningScore != null;
  bool get hasConsent => guardianConsent && childAssent;

  ChildModel copyWith({
    String? id,
    String? alias,
    String? ageGroup,
    String? gender,
    String? shelterLocation,
    bool? guardianConsent,
    bool? childAssent,
    DateTime? consentTimestamp,
    int? lastScreeningScore,
    String? riskLevel,
    String? assignedCounsellor,
    String? educationStatus,
    String? educationalNeed,
    double? sponsorshipTarget,
    double? sponsorshipReceived,
    DateTime? createdAt,
    List<String>? caseworkerNotes,
  }) {
    return ChildModel(
      id: id ?? this.id,
      alias: alias ?? this.alias,
      ageGroup: ageGroup ?? this.ageGroup,
      gender: gender ?? this.gender,
      shelterLocation: shelterLocation ?? this.shelterLocation,
      guardianConsent: guardianConsent ?? this.guardianConsent,
      childAssent: childAssent ?? this.childAssent,
      consentTimestamp: consentTimestamp ?? this.consentTimestamp,
      lastScreeningScore: lastScreeningScore ?? this.lastScreeningScore,
      riskLevel: riskLevel ?? this.riskLevel,
      assignedCounsellor: assignedCounsellor ?? this.assignedCounsellor,
      educationStatus: educationStatus ?? this.educationStatus,
      educationalNeed: educationalNeed ?? this.educationalNeed,
      sponsorshipTarget: sponsorshipTarget ?? this.sponsorshipTarget,
      sponsorshipReceived: sponsorshipReceived ?? this.sponsorshipReceived,
      createdAt: createdAt ?? this.createdAt,
      caseworkerNotes: caseworkerNotes ?? this.caseworkerNotes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'alias': alias,
      'ageGroup': ageGroup,
      'gender': gender,
      'shelterLocation': shelterLocation,
      'guardianConsent': guardianConsent,
      'childAssent': childAssent,
      'consentTimestamp': consentTimestamp.toIso8601String(),
      'lastScreeningScore': lastScreeningScore,
      'riskLevel': riskLevel,
      'assignedCounsellor': assignedCounsellor,
      'educationStatus': educationStatus,
      'educationalNeed': educationalNeed,
      'sponsorshipTarget': sponsorshipTarget,
      'sponsorshipReceived': sponsorshipReceived,
      'createdAt': createdAt.toIso8601String(),
      'caseworkerNotes': caseworkerNotes,
    };
  }

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: json['id'] as String,
      alias: json['alias'] as String,
      ageGroup: json['ageGroup'] as String,
      gender: json['gender'] as String,
      shelterLocation: json['shelterLocation'] as String,
      guardianConsent: json['guardianConsent'] as bool? ?? false,
      childAssent: json['childAssent'] as bool? ?? false,
      consentTimestamp: DateTime.tryParse(json['consentTimestamp'] as String? ?? '') ?? DateTime.now(),
      lastScreeningScore: json['lastScreeningScore'] as int?,
      riskLevel: json['riskLevel'] as String? ?? 'pending',
      assignedCounsellor: json['assignedCounsellor'] as String?,
      educationStatus: json['educationStatus'] as String? ?? 'Remedial Bridge Course',
      educationalNeed: json['educationalNeed'] as String?,
      sponsorshipTarget: (json['sponsorshipTarget'] as num?)?.toDouble() ?? 0.0,
      sponsorshipReceived: (json['sponsorshipReceived'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      caseworkerNotes: (json['caseworkerNotes'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}
