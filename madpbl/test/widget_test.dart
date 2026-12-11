import 'package:flutter_test/flutter_test.dart';
import 'package:madpbl/main.dart';
import 'package:madpbl/core/constants/app_constants.dart';
import 'package:madpbl/services/auth_service.dart';
import 'package:madpbl/services/firestore_service.dart';

void main() {
  testWidgets('SAHARA App bootstraps properly with theme and splash', (WidgetTester tester) async {
    await tester.pumpWidget(const SaharaApp());
    expect(find.text(AppConstants.appName), findsOneWidget);
  });

  group('Phase 1 Tests: Authentication & Roles', () {
    test('AuthService authenticates pre-configured demo roles properly', () async {
      final auth = AuthService();

      // Test NGO Login
      final ngoUser = await auth.signIn('ngo@sahara.org', 'Sahara@2026');
      expect(ngoUser.role, equals(AppConstants.roleNgo));
      expect(ngoUser.isNgo, isTrue);
      expect(ngoUser.isVerified, isTrue);

      // Test Admin Login
      final adminUser = await auth.signIn('admin@sahara.org', 'Sahara@2026');
      expect(adminUser.role, equals(AppConstants.roleAdmin));
      expect(adminUser.isAdmin, isTrue);

      // Test Sign Out
      await auth.signOut();
      expect(auth.currentUser, isNull);
      expect(auth.isAuthenticated, isFalse);
    });
  });

  group('Phase 2 Tests: NGO, Donor & Admin Workflows', () {
    final firestore = FirestoreService();

    test('NGO can create a support request that starts in pending state', () async {
      final initialCount = firestore.allRequests.length;

      await firestore.createSupportRequest(
        organizationId: 'user_ngo_01',
        organizationName: 'Asha Children Care Shelter',
        category: 'Education',
        title: 'Bridge Course Science Kits',
        description: 'STEM experimental kits for 15 shelter students.',
        requiredAmount: 5000.0,
      );

      expect(firestore.allRequests.length, equals(initialCount + 1));
      final created = firestore.allRequests.first;
      expect(created.title, equals('Bridge Course Science Kits'));
      expect(created.verificationStatus, equals('pending')); // Requires Admin Approval
    });

    test('Donor can view verified requests and process a donation', () async {
      final verifiedRequests = firestore.getVerifiedPublicRequests();
      expect(verifiedRequests.isNotEmpty, isTrue);

      final target = verifiedRequests.first;
      final initialFunded = target.fundedAmount;

      final success = await firestore.processDonation(
        donorId: 'user_donor_01',
        donorName: 'Test Contributor',
        requestId: target.id,
        amount: 1000.0,
      );

      expect(success, isTrue);
      final updated = firestore.allRequests.firstWhere((r) => r.id == target.id);
      expect(updated.fundedAmount, equals(initialFunded + 1000.0));
    });

    test('Administrator can approve pending NGOs and pending support requests', () async {
      final pendingNgos = firestore.getPendingNgoApprovals();
      if (pendingNgos.isNotEmpty) {
        final targetOrg = pendingNgos.first;
        await firestore.updateNgoVerification(targetOrg.uid, true);

        final updatedOrg = firestore.allOrganizations.firstWhere((o) => o.uid == targetOrg.uid);
        expect(updatedOrg.verificationStatus, equals('verified'));
      }

      final pendingReqs = firestore.getPendingRequestApprovals();
      if (pendingReqs.isNotEmpty) {
        final targetReq = pendingReqs.first;
        await firestore.updateRequestVerification(targetReq.id, true);

        final updatedReq = firestore.allRequests.firstWhere((r) => r.id == targetReq.id);
        expect(updatedReq.verificationStatus, equals('verified'));
      }
    });
  });

  group('Methodology & Flowchart Tests: Screening, Consent & Clinical Referral', () {
    final firestore = FirestoreService();

    test('Methodology Step 2: Register child profile under pseudonymous ID (JJ Act Sec 74)', () async {
      final initialCount = firestore.allChildren.length;

      final newChild = await firestore.registerChild(
        alias: 'Silver Heron',
        ageGroup: '11-14 years',
        gender: 'Female',
        shelterLocation: 'Asha Children Care Shelter',
        educationStatus: 'Out of School',
        educationalNeed: 'Bridge Course Grade 5 Kit',
        sponsorshipTarget: 5000.0,
        initialNote: 'Trauma-informed intake completed.',
      );

      expect(firestore.allChildren.length, equals(initialCount + 1));
      expect(newChild.id.startsWith('CHD-'), isTrue);
      expect(newChild.hasConsent, isFalse);
    });

    test('Methodology Step 3: Dual-Gate Consent & Assent Protocol', () async {
      final child = firestore.allChildren.first;
      await firestore.updateChildConsent(
        childId: child.id,
        guardianConsent: true,
        childAssent: true,
      );

      final updated = firestore.getChildById(child.id);
      expect(updated?.hasConsent, isTrue);
      expect(updated?.guardianConsent, isTrue);
      expect(updated?.childAssent, isTrue);
    });

    test('Methodology Step 4 & 5: AI Screening Analysis and Risk Decision', () async {
      final child = firestore.allChildren.first;

      final screening = await firestore.saveScreeningRecord(
        childId: child.id,
        childAlias: child.alias,
        screenedBy: 'Authorized Caseworker',
        responses: {0: 2, 1: 2, 2: 2, 3: 1, 4: 1, 5: 2, 6: 1, 7: 1, 8: 1, 9: 2, 10: 2},
        totalScore: 16,
        riskLevel: 'high',
        domainScores: {'Emotional': 4, 'Trauma': 4, 'Stress': 4},
        aiSummary: 'Critical elevation detected across trauma domains.',
        recommendedAction: 'Immediate Crisis Escalation',
        isReferredToCounsellor: true,
      );

      expect(screening.riskLevel, equals('high'));
      expect(screening.isReferredToCounsellor, isTrue);

      final queue = firestore.getCounsellorQueue();
      expect(queue.any((s) => s.id == screening.id), isTrue);
    });

    test('Methodology Step 7: Counsellor can schedule intervention session', () async {
      final queue = firestore.getCounsellorQueue();
      expect(queue.isNotEmpty, isTrue);

      final targetScreening = queue.first;
      final sessionDate = DateTime.now().add(const Duration(days: 3));

      await firestore.scheduleCounsellorSession(
        screeningId: targetScreening.id,
        sessionDate: sessionDate,
        sessionNotes: 'Initial trauma-informed counseling session scheduled.',
      );

      final updatedScreening = firestore.allScreenings.firstWhere((s) => s.id == targetScreening.id);
      expect(updatedScreening.counsellorNotes, contains('trauma-informed'));
    });
  });
}
