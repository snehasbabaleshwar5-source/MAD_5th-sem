import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/support_request_model.dart';
import '../models/donation_model.dart';
import '../models/audit_log_model.dart';
import '../models/user_model.dart';
import '../models/child_model.dart';
import '../models/screening_model.dart';

class FirestoreService extends ChangeNotifier {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal() {
    _initSampleData();
  }

  final List<SupportRequestModel> _requests = [];
  final List<DonationModel> _donations = [];
  final List<AuditLogModel> _auditLogs = [];
  final List<SaharaUser> _organizations = [];
  final List<ChildModel> _children = [];
  final List<ScreeningRecord> _screenings = [];

  List<SupportRequestModel> get allRequests => List.unmodifiable(_requests);
  List<DonationModel> get allDonations => List.unmodifiable(_donations);
  List<AuditLogModel> get allAuditLogs => List.unmodifiable(_auditLogs);
  List<SaharaUser> get allOrganizations => List.unmodifiable(_organizations);
  List<ChildModel> get allChildren => List.unmodifiable(_children);
  List<ScreeningRecord> get allScreenings => List.unmodifiable(_screenings);

  void _initSampleData() {
    // 1. Initial Organizations (NGOs)
    _organizations.addAll([
      SaharaUser(
        uid: 'user_ngo_01',
        email: 'ngo@sahara.org',
        displayName: 'Asha Children Care Trust',
        role: 'ngo',
        organizationName: 'Asha Children Care Shelter & Orphanage',
        registrationNumber: 'NGO-DEL-2018-84920',
        verificationStatus: 'verified',
        phoneNumber: '+91 98110 23456',
        createdAt: DateTime(2023, 1, 15),
      ),
      SaharaUser(
        uid: 'user_ngo_02',
        email: 'railway.haven@sahara.org',
        displayName: 'Railway Platform Safe Haven',
        role: 'ngo',
        organizationName: 'Railway Youth Transit Shelter',
        registrationNumber: 'NGO-MUM-2020-41092',
        verificationStatus: 'pending', // Pending Admin verification
        phoneNumber: '+91 98223 34455',
        createdAt: DateTime(2024, 2, 1),
      ),
      SaharaUser(
        uid: 'user_ngo_03',
        email: 'hope.girls@sahara.org',
        displayName: 'Hope Girls Protective Home',
        role: 'ngo',
        organizationName: 'Hope Juvenile Protective Home',
        registrationNumber: 'NGO-BLR-2019-90214',
        verificationStatus: 'verified',
        phoneNumber: '+91 98450 67890',
        createdAt: DateTime(2023, 6, 12),
      ),
    ]);

    // 2. Initial Sample Children (Strictly Pseudonymous per JJ Act Sec 74)
    _children.addAll([
      ChildModel(
        id: 'CHD-2026-1042',
        alias: 'Little Sparrow',
        ageGroup: '6-10 years',
        gender: 'Male',
        shelterLocation: 'Asha Children Care Shelter, Delhi',
        guardianConsent: true,
        childAssent: true,
        consentTimestamp: DateTime.now().subtract(const Duration(days: 4)),
        lastScreeningScore: 16,
        riskLevel: 'high',
        assignedCounsellor: 'Dr. Ananya Sharma (Clinical Psychologist)',
        educationStatus: 'Out of School',
        educationalNeed: 'Bridge Course Grade 3 Kit & Tuition',
        sponsorshipTarget: 6000.0,
        sponsorshipReceived: 4000.0,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        caseworkerNotes: ['Exhibits severe trauma triggers during night time', 'High emotional sensitivity'],
      ),
      ChildModel(
        id: 'CHD-2026-1088',
        alias: 'Brave Falcon',
        ageGroup: '11-14 years',
        gender: 'Male',
        shelterLocation: 'Asha Children Care Shelter, Delhi',
        guardianConsent: true,
        childAssent: true,
        consentTimestamp: DateTime.now().subtract(const Duration(days: 2)),
        lastScreeningScore: 10,
        riskLevel: 'moderate',
        assignedCounsellor: 'Dr. Ananya Sharma (Clinical Psychologist)',
        educationStatus: 'Remedial Bridge Course',
        educationalNeed: 'Secondary School Admission & Uniform',
        sponsorshipTarget: 8500.0,
        sponsorshipReceived: 3500.0,
        createdAt: DateTime.now().subtract(const Duration(days: 8)),
        caseworkerNotes: ['Responded positively to initial art session', 'Shows anxiety regarding future exams'],
      ),
      ChildModel(
        id: 'CHD-2026-1105',
        alias: 'Morning Daisy',
        ageGroup: '6-10 years',
        gender: 'Female',
        shelterLocation: 'Hope Juvenile Protective Home',
        guardianConsent: true,
        childAssent: true,
        consentTimestamp: DateTime.now().subtract(const Duration(days: 1)),
        lastScreeningScore: 4,
        riskLevel: 'low',
        educationStatus: 'Formal School',
        educationalNeed: 'Grade 4 Science & Drawing Supplies',
        sponsorshipTarget: 3000.0,
        sponsorshipReceived: 3000.0,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        caseworkerNotes: ['Well-adapted to shelter routine', 'Loves calm breathing exercises'],
      ),
      ChildModel(
        id: 'CHD-2026-1120',
        alias: 'Bright Comet',
        ageGroup: '15-18 years',
        gender: 'Female',
        shelterLocation: 'Asha Children Care Shelter, Delhi',
        guardianConsent: true,
        childAssent: false, // Assent pending
        consentTimestamp: DateTime.now(),
        riskLevel: 'pending',
        educationStatus: 'Remedial Bridge Course',
        educationalNeed: 'Vocational Computer Training & Books',
        sponsorshipTarget: 12000.0,
        sponsorshipReceived: 0.0,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        caseworkerNotes: ['Recently admitted to shelter', 'Awaiting child assent before screening questionnaire'],
      ),
    ]);

    // 3. Initial Sample Screening Records
    _screenings.addAll([
      ScreeningRecord(
        id: 'SCR-2026-001',
        childId: 'CHD-2026-1042',
        childAlias: 'Little Sparrow',
        screenedBy: 'Ramesh Gupta (Shelter Caseworker)',
        timestamp: DateTime.now().subtract(const Duration(days: 4)),
        responses: {0: 2, 1: 2, 2: 2, 3: 1, 4: 1, 5: 2, 6: 1, 7: 1, 8: 1, 9: 2, 10: 2},
        totalScore: 16,
        riskLevel: 'high',
        domainScores: {
          'Emotional': 4,
          'Stress & Anxiety': 4,
          'Sleep': 2,
          'Loneliness': 2,
          'Trauma': 4,
        },
        aiSummary:
            'Critical elevation detected across Emotional, Trauma Re-experiencing, and Severe Anxiety domains. High-risk classification flagged for immediate clinical intervention.',
        recommendedAction: 'Immediate Crisis Escalation & Tele-MANAS/Childline notification',
        isReferredToCounsellor: true,
        counsellorNotes: 'First counselling session completed. Grounding techniques and sleep hygiene introduced.',
        followUpDate: DateTime.now().add(const Duration(days: 3)),
      ),
      ScreeningRecord(
        id: 'SCR-2026-002',
        childId: 'CHD-2026-1088',
        childAlias: 'Brave Falcon',
        screenedBy: 'Ramesh Gupta (Shelter Caseworker)',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        responses: {0: 1, 1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1, 8: 0, 9: 1, 10: 1},
        totalScore: 10,
        riskLevel: 'moderate',
        domainScores: {
          'Emotional': 2,
          'Stress & Anxiety': 2,
          'Sleep': 1,
          'Loneliness': 1,
          'Trauma': 2,
        },
        aiSummary:
            'Moderate distress observed with recurring anxiety and sleep disturbance. Recommended for regular bi-weekly counselling sessions.',
        recommendedAction: 'Schedule Counsellor Session & Shelter Group Therapy',
        isReferredToCounsellor: true,
        counsellorNotes: 'Assigned for session on Friday. Will review educational stress.',
        followUpDate: DateTime.now().add(const Duration(days: 5)),
      ),
      ScreeningRecord(
        id: 'SCR-2026-003',
        childId: 'CHD-2026-1105',
        childAlias: 'Morning Daisy',
        screenedBy: 'Sunita Rao (Protective Home Caseworker)',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        responses: {0: 0, 1: 1, 2: 0, 3: 0, 4: 1, 5: 0, 6: 0, 7: 0, 8: 0, 9: 1, 10: 1},
        totalScore: 4,
        riskLevel: 'low',
        domainScores: {
          'Emotional': 0,
          'Stress & Anxiety': 1,
          'Sleep': 0,
          'Loneliness': 0,
          'Trauma': 1,
        },
        aiSummary:
            'Overall mental wellness within safe normative range. Demonstrates resilience, positive social engagement, and enthusiasm for games.',
        recommendedAction: 'Provide Emotional Support via AI Chatbot & Shelter Art Activities',
        isReferredToCounsellor: false,
        followUpDate: DateTime.now().add(const Duration(days: 30)),
      ),
    ]);

    // 4. Initial Support Requests
    _requests.addAll([
      SupportRequestModel(
        id: 'REQ-2026-001',
        organizationId: 'user_ngo_01',
        organizationName: 'Asha Children Care Shelter & Orphanage',
        category: 'Education',
        title: 'Bridge School Education Re-Enrollment',
        description:
            'Tuition fees, textbooks, notebooks, and school bags for 8 rescued children transitioning back into municipal formal school.',
        requiredAmount: 18000.0,
        fundedAmount: 12500.0,
        verificationStatus: 'verified',
        status: 'active',
        beneficiaryPseudonymId: 'CHD-2026-1042',
        createdAt: DateTime(2026, 1, 10),
      ),
      SupportRequestModel(
        id: 'REQ-2026-002',
        organizationId: 'user_ngo_01',
        organizationName: 'Asha Children Care Shelter & Orphanage',
        category: 'Healthcare',
        title: 'Pediatric Health Checkups & Nutritional Kits',
        description:
            'Comprehensive general health screening, vitamin supplementation, and dental triage kits for 25 shelter residents.',
        requiredAmount: 15000.0,
        fundedAmount: 15000.0,
        verificationStatus: 'verified',
        status: 'completed',
        createdAt: DateTime(2026, 1, 15),
      ),
      SupportRequestModel(
        id: 'REQ-2026-003',
        organizationId: 'user_ngo_03',
        organizationName: 'Hope Juvenile Protective Home',
        category: 'Clothing',
        title: 'Winter Warmth & Safe Footwear Support',
        description:
            'Thermals, warm jackets, socks, and durable shoes for 30 homeless young girls residing in government-recognized transit home.',
        requiredAmount: 22000.0,
        fundedAmount: 14000.0,
        verificationStatus: 'verified',
        status: 'active',
        beneficiaryPseudonymId: 'CHD-2026-1105',
        createdAt: DateTime(2026, 1, 20),
      ),
    ]);

    // 5. Initial Donations
    _donations.addAll([
      DonationModel(
        id: 'DON-2026-001',
        donorId: 'user_donor_01',
        donorName: 'Vikram Mehta',
        requestId: 'REQ-2026-001',
        requestTitle: 'Bridge School Education Re-Enrollment',
        organizationName: 'Asha Children Care Shelter & Orphanage',
        amount: 5000.0,
        transactionRef: 'TXN-UPI-984729182',
        status: 'completed',
        createdAt: DateTime(2026, 1, 12),
      ),
      DonationModel(
        id: 'DON-2026-002',
        donorId: 'user_donor_01',
        donorName: 'Vikram Mehta',
        requestId: 'REQ-2026-002',
        requestTitle: 'Pediatric Health Checkups & Nutritional Kits',
        organizationName: 'Asha Children Care Shelter & Orphanage',
        amount: 7500.0,
        transactionRef: 'TXN-UPI-382910471',
        status: 'completed',
        createdAt: DateTime(2026, 1, 16),
      ),
    ]);

    // 6. Initial Audit Logs
    _auditLogs.addAll([
      AuditLogModel(
        id: 'AUD-001',
        actorName: 'Asha Children Care Shelter',
        actorRole: 'ngo',
        action: 'CHILD_PROFILE_REGISTERED',
        details: 'Registered child profile under pseudonym "CHD-2026-1042"',
        timestamp: DateTime.now().subtract(const Duration(days: 10)),
      ),
      AuditLogModel(
        id: 'AUD-002',
        actorName: 'Ramesh Gupta',
        actorRole: 'ngo',
        action: 'MENTAL_HEALTH_SCREENED',
        details: 'Screening completed for CHD-2026-1042. Score: 16 (High Risk). Referred to Counsellor.',
        timestamp: DateTime.now().subtract(const Duration(days: 4)),
      ),
      AuditLogModel(
        id: 'AUD-003',
        actorName: 'Vikram Mehta',
        actorRole: 'donor',
        action: 'DONATION_PROCESSED',
        details: 'Contributed ₹5,000 for Educational Re-Enrollment (REQ-2026-001)',
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ]);
  }

  // ===========================================================================
  // CHILD PROFILE MANAGEMENT (JJ ACT SEC 74 COMPLIANT)
  // ===========================================================================

  ChildModel? getChildById(String id) {
    try {
      return _children.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<ChildModel> registerChild({
    required String alias,
    required String ageGroup,
    required String gender,
    required String shelterLocation,
    required String educationStatus,
    String? educationalNeed,
    double sponsorshipTarget = 0.0,
    String? initialNote,
  }) async {
    final year = DateTime.now().year;
    final randId = 1000 + _children.length + 1;
    final uniqueId = 'CHD-$year-$randId';

    final newChild = ChildModel(
      id: uniqueId,
      alias: alias,
      ageGroup: ageGroup,
      gender: gender,
      shelterLocation: shelterLocation,
      guardianConsent: false,
      childAssent: false,
      consentTimestamp: DateTime.now(),
      educationStatus: educationStatus,
      educationalNeed: educationalNeed,
      sponsorshipTarget: sponsorshipTarget,
      createdAt: DateTime.now(),
      caseworkerNotes: initialNote != null && initialNote.isNotEmpty ? [initialNote] : [],
    );

    _children.insert(0, newChild);

    _auditLogs.insert(
      0,
      AuditLogModel(
        id: 'AUD-${DateTime.now().millisecondsSinceEpoch}',
        actorName: shelterLocation,
        actorRole: 'ngo',
        action: 'CHILD_REGISTERED',
        details: 'Registered child profile under pseudonym $uniqueId ($alias)',
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
    return newChild;
  }

  Future<void> updateChildConsent({
    required String childId,
    required bool guardianConsent,
    required bool childAssent,
  }) async {
    final idx = _children.indexWhere((c) => c.id == childId);
    if (idx != -1) {
      _children[idx] = _children[idx].copyWith(
        guardianConsent: guardianConsent,
        childAssent: childAssent,
        consentTimestamp: DateTime.now(),
      );

      _auditLogs.insert(
        0,
        AuditLogModel(
          id: 'AUD-${DateTime.now().millisecondsSinceEpoch}',
          actorName: 'Caseworker',
          actorRole: 'ngo',
          action: 'CONSENT_ASSENT_UPDATED',
          details: 'Updated dual-gate consent for $childId: Guardian=$guardianConsent, ChildAssent=$childAssent',
          timestamp: DateTime.now(),
        ),
      );

      notifyListeners();
    }
  }

  // ===========================================================================
  // MENTAL HEALTH SCREENING & AI ANALYSIS WORKFLOWS
  // ===========================================================================

  Future<ScreeningRecord> saveScreeningRecord({
    required String childId,
    required String childAlias,
    required String screenedBy,
    required Map<int, int> responses,
    required int totalScore,
    required String riskLevel,
    required Map<String, int> domainScores,
    required String aiSummary,
    required String recommendedAction,
    required bool isReferredToCounsellor,
  }) async {
    final screeningId = 'SCR-${DateTime.now().year}-${_screenings.length + 101}';

    final record = ScreeningRecord(
      id: screeningId,
      childId: childId,
      childAlias: childAlias,
      screenedBy: screenedBy,
      timestamp: DateTime.now(),
      responses: responses,
      totalScore: totalScore,
      riskLevel: riskLevel,
      domainScores: domainScores,
      aiSummary: aiSummary,
      recommendedAction: recommendedAction,
      isReferredToCounsellor: isReferredToCounsellor,
      followUpDate: riskLevel == 'high'
          ? DateTime.now().add(const Duration(days: 3))
          : riskLevel == 'moderate'
              ? DateTime.now().add(const Duration(days: 7))
              : DateTime.now().add(const Duration(days: 30)),
    );

    _screenings.insert(0, record);

    // Update child record with latest score and risk level
    final childIdx = _children.indexWhere((c) => c.id == childId);
    if (childIdx != -1) {
      _children[childIdx] = _children[childIdx].copyWith(
        lastScreeningScore: totalScore,
        riskLevel: riskLevel,
        assignedCounsellor: isReferredToCounsellor ? 'Dr. Ananya Sharma (Counsellor)' : null,
      );
    }

    // Log for transparency
    _auditLogs.insert(
      0,
      AuditLogModel(
        id: 'AUD-${DateTime.now().millisecondsSinceEpoch}',
        actorName: screenedBy,
        actorRole: 'ngo',
        action: 'SCREENING_SAVED',
        details: 'Screening for $childId: Score $totalScore ($riskLevel risk). Action: $recommendedAction',
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
    return record;
  }

  List<ScreeningRecord> getCounsellorQueue() {
    return _screenings.where((s) => s.riskLevel == 'high' || s.riskLevel == 'moderate').toList();
  }

  Future<void> scheduleCounsellorSession({
    required String screeningId,
    required DateTime sessionDate,
    required String sessionNotes,
  }) async {
    final idx = _screenings.indexWhere((s) => s.id == screeningId);
    if (idx != -1) {
      final current = _screenings[idx];
      _screenings[idx] = ScreeningRecord(
        id: current.id,
        childId: current.childId,
        childAlias: current.childAlias,
        screenedBy: current.screenedBy,
        timestamp: current.timestamp,
        responses: current.responses,
        totalScore: current.totalScore,
        riskLevel: current.riskLevel,
        domainScores: current.domainScores,
        aiSummary: current.aiSummary,
        recommendedAction: current.recommendedAction,
        isReferredToCounsellor: true,
        counsellorNotes: sessionNotes,
        followUpDate: sessionDate,
      );

      _auditLogs.insert(
        0,
        AuditLogModel(
          id: 'AUD-${DateTime.now().millisecondsSinceEpoch}',
          actorName: 'Counsellor',
          actorRole: 'professional',
          action: 'COUNSELLING_SESSION_SCHEDULED',
          details: 'Scheduled intervention session for ${current.childId} on ${sessionDate.day}/${sessionDate.month}/${sessionDate.year}',
          timestamp: DateTime.now(),
        ),
      );

      notifyListeners();
    }
  }

  Future<void> addCaseworkerNote(String childId, String note) async {
    final idx = _children.indexWhere((c) => c.id == childId);
    if (idx != -1) {
      final updatedNotes = List<String>.from(_children[idx].caseworkerNotes)..add(note);
      _children[idx] = _children[idx].copyWith(caseworkerNotes: updatedNotes);
      notifyListeners();
    }
  }

  // ===========================================================================
  // NGO REQUESTS & DONOR CONTRIBUTIONS
  // ===========================================================================

  List<SupportRequestModel> getRequestsForOrganization(String orgId) {
    return _requests.where((r) => r.organizationId == orgId).toList();
  }

  List<SupportRequestModel> getVerifiedPublicRequests({String? category}) {
    if (category == null || category == 'All') {
      return _requests.where((r) => r.verificationStatus == 'verified').toList();
    }
    return _requests
        .where((r) => r.verificationStatus == 'verified' && r.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  List<DonationModel> getDonationsForDonor(String donorId) {
    return _donations.where((d) => d.donorId == donorId).toList();
  }

  Future<SupportRequestModel> createSupportRequest({
    required String organizationId,
    required String organizationName,
    required String category,
    required String title,
    required String description,
    required double requiredAmount,
    String? beneficiaryPseudonymId,
  }) async {
    final newId = 'REQ-${DateTime.now().year}-${_requests.length + 101}';

    final request = SupportRequestModel(
      id: newId,
      organizationId: organizationId,
      organizationName: organizationName,
      category: category,
      title: title,
      description: description,
      requiredAmount: requiredAmount,
      fundedAmount: 0.0,
      verificationStatus: 'pending',
      status: 'active',
      beneficiaryPseudonymId: beneficiaryPseudonymId,
      createdAt: DateTime.now(),
    );

    _requests.insert(0, request);

    _auditLogs.insert(
      0,
      AuditLogModel(
        id: 'AUD-${DateTime.now().millisecondsSinceEpoch}',
        actorName: organizationName,
        actorRole: 'ngo',
        action: 'REQUEST_SUBMITTED',
        details: 'Submitted request "$title" for ₹$requiredAmount (Pending Admin Verification)',
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
    return request;
  }

  Future<bool> processDonation({
    required String donorId,
    required String donorName,
    required String requestId,
    required double amount,
  }) async {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index == -1) return false;

    final target = _requests[index];
    final updatedFunded = target.fundedAmount + amount;
    final updatedStatus = updatedFunded >= target.requiredAmount ? 'completed' : target.status;

    _requests[index] = target.copyWith(
      fundedAmount: updatedFunded,
      status: updatedStatus,
    );

    final txnRef = 'TXN-UPI-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    _donations.insert(
      0,
      DonationModel(
        id: 'DON-${DateTime.now().millisecondsSinceEpoch}',
        donorId: donorId,
        donorName: donorName,
        requestId: requestId,
        requestTitle: target.title,
        organizationName: target.organizationName,
        amount: amount,
        transactionRef: txnRef,
        status: 'completed',
        createdAt: DateTime.now(),
      ),
    );

    _auditLogs.insert(
      0,
      AuditLogModel(
        id: 'AUD-${DateTime.now().millisecondsSinceEpoch}',
        actorName: donorName,
        actorRole: 'donor',
        action: 'DONATION_PROCESSED',
        details: 'Donated ₹$amount to "${target.title}" (Ref: $txnRef)',
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
    return true;
  }

  // ===========================================================================
  // ADMINISTRATOR APPROVALS & WORKFLOWS
  // ===========================================================================

  List<SaharaUser> getPendingNgoApprovals() {
    return _organizations.where((org) => org.verificationStatus == 'pending').toList();
  }

  List<SupportRequestModel> getPendingRequestApprovals() {
    return _requests.where((r) => r.verificationStatus == 'pending').toList();
  }

  Future<void> updateNgoVerification(String uid, bool approve) async {
    final idx = _organizations.indexWhere((o) => o.uid == uid);
    if (idx != -1) {
      final org = _organizations[idx];
      _organizations[idx] = org.copyWith(
        verificationStatus: approve ? 'verified' : 'rejected',
      );

      _auditLogs.insert(
        0,
        AuditLogModel(
          id: 'AUD-${DateTime.now().millisecondsSinceEpoch}',
          actorName: 'Administrator',
          actorRole: 'admin',
          action: approve ? 'NGO_VERIFICATION_APPROVED' : 'NGO_VERIFICATION_REJECTED',
          details: '${approve ? "Approved" : "Rejected"} NGO: ${org.organizationName ?? org.displayName}',
          timestamp: DateTime.now(),
        ),
      );

      notifyListeners();
    }
  }

  Future<void> updateRequestVerification(String requestId, bool approve) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx != -1) {
      final req = _requests[idx];
      _requests[idx] = req.copyWith(
        verificationStatus: approve ? 'verified' : 'rejected',
      );

      _auditLogs.insert(
        0,
        AuditLogModel(
          id: 'AUD-${DateTime.now().millisecondsSinceEpoch}',
          actorName: 'Administrator',
          actorRole: 'admin',
          action: approve ? 'REQUEST_VERIFIED_AND_PUBLISHED' : 'REQUEST_REJECTED',
          details: '${approve ? "Verified" : "Rejected"} request: "${req.title}"',
          timestamp: DateTime.now(),
        ),
      );

      notifyListeners();
    }
  }
}
