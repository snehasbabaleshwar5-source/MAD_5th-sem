class ScreeningQuestion {
  final int id;
  final String domain;
  final String questionEn;
  final String questionHi;
  final List<ScreeningOption> options;

  const ScreeningQuestion({
    required this.id,
    required this.domain,
    required this.questionEn,
    required this.questionHi,
    required this.options,
  });
}

class ScreeningOption {
  final String labelEn;
  final String labelHi;
  final int score;
  final String emoji;

  const ScreeningOption({
    required this.labelEn,
    required this.labelHi,
    required this.score,
    required this.emoji,
  });
}

class ScreeningRecord {
  final String id;
  final String childId;
  final String childAlias;
  final String screenedBy;
  final DateTime timestamp;
  final Map<int, int> responses; // question index -> score (0, 1, 2)
  final int totalScore;
  final String riskLevel; // 'low', 'moderate', 'high'
  final Map<String, int> domainScores;
  final String aiSummary;
  final String recommendedAction;
  final bool isReferredToCounsellor;
  final String? counsellorNotes;
  final DateTime? followUpDate;
  final String clinicalDisclaimer;

  const ScreeningRecord({
    required this.id,
    required this.childId,
    required this.childAlias,
    required this.screenedBy,
    required this.timestamp,
    required this.responses,
    required this.totalScore,
    required this.riskLevel,
    required this.domainScores,
    required this.aiSummary,
    required this.recommendedAction,
    this.isReferredToCounsellor = false,
    this.counsellorNotes,
    this.followUpDate,
    this.clinicalDisclaimer =
        'Clinical Non-Diagnostic Disclaimer: This screening assessment is an AI-assisted preliminary triage and prioritization tool. It does NOT constitute a formal medical, psychological, or psychiatric diagnosis.',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'childId': childId,
      'childAlias': childAlias,
      'screenedBy': screenedBy,
      'timestamp': timestamp.toIso8601String(),
      'responses': responses.map((k, v) => MapEntry(k.toString(), v)),
      'totalScore': totalScore,
      'riskLevel': riskLevel,
      'domainScores': domainScores,
      'aiSummary': aiSummary,
      'recommendedAction': recommendedAction,
      'isReferredToCounsellor': isReferredToCounsellor,
      'counsellorNotes': counsellorNotes,
      'followUpDate': followUpDate?.toIso8601String(),
      'clinicalDisclaimer': clinicalDisclaimer,
    };
  }

  factory ScreeningRecord.fromJson(Map<String, dynamic> json) {
    final rawResponses = json['responses'] as Map<String, dynamic>? ?? {};
    final parsedResponses = <int, int>{};
    rawResponses.forEach((key, val) {
      parsedResponses[int.tryParse(key) ?? 0] = val as int? ?? 0;
    });

    final rawDomains = json['domainScores'] as Map<String, dynamic>? ?? {};
    final parsedDomains = <String, int>{};
    rawDomains.forEach((key, val) {
      parsedDomains[key] = val as int? ?? 0;
    });

    return ScreeningRecord(
      id: json['id'] as String,
      childId: json['childId'] as String,
      childAlias: json['childAlias'] as String? ?? 'Child',
      screenedBy: json['screenedBy'] as String? ?? 'NGO Caseworker',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      responses: parsedResponses,
      totalScore: json['totalScore'] as int? ?? 0,
      riskLevel: json['riskLevel'] as String? ?? 'low',
      domainScores: parsedDomains,
      aiSummary: json['aiSummary'] as String? ?? '',
      recommendedAction: json['recommendedAction'] as String? ?? '',
      isReferredToCounsellor: json['isReferredToCounsellor'] as bool? ?? false,
      counsellorNotes: json['counsellorNotes'] as String?,
      followUpDate: json['followUpDate'] != null ? DateTime.tryParse(json['followUpDate'] as String) : null,
      clinicalDisclaimer: json['clinicalDisclaimer'] as String? ??
          'Clinical Non-Diagnostic Disclaimer: This screening assessment is an AI-assisted preliminary triage and prioritization tool.',
    );
  }
}
