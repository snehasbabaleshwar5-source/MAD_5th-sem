import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/user_model.dart';
import '../../../models/support_request_model.dart';
import '../../../models/child_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';
import '../../../shared/widgets/sahara_card.dart';
import '../../../shared/widgets/sahara_button.dart';
import '../../../shared/widgets/role_badge.dart';
import '../../authentication/screens/profile_screen.dart';
import '../../screening/screens/consent_screen.dart';
import '../../screening/screens/questionnaire_screen.dart';
import '../../support/screens/crisis_helpline_screen.dart';
import 'child_register_screen.dart';

class NgoDashboardScreen extends StatefulWidget {
  const NgoDashboardScreen({super.key});

  @override
  State<NgoDashboardScreen> createState() => _NgoDashboardScreenState();
}

class _NgoDashboardScreenState extends State<NgoDashboardScreen> with SingleTickerProviderStateMixin {
  final FirestoreService _firestore = FirestoreService();
  final AuthService _auth = AuthService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _firestore.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _firestore.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() {
    if (mounted) setState(() {});
  }

  void _openCreateRequestDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    String category = 'Education';

    final categories = ['Education', 'Healthcare', 'Food', 'Clothing', 'Shelter', 'Emergency'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Create Support Request',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Submitted requests undergo Administrator verification before public donor display.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'Aid Category'),
                items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setModalState(() => category = v ?? 'Education'),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Request Title',
                  hintText: 'e.g. School Books & Annual Exam Fees',
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Required Funding Amount (₹)',
                  prefixText: '₹ ',
                  hintText: 'e.g. 12000',
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Justification & Requirements Detail',
                  hintText: 'Detailed breakdown (e.g. School fees: ₹8000, Books: ₹4000)',
                ),
              ),
              const SizedBox(height: 20),

              SaharaButton(
                text: 'Submit for Admin Verification ➔',
                onPressed: () {
                  final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                  if (titleCtrl.text.trim().isEmpty || amt <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter a valid title and amount.')),
                    );
                    return;
                  }

                  final user = _auth.currentUser;
                  _firestore.createSupportRequest(
                    organizationId: user?.uid ?? 'user_ngo_01',
                    organizationName: user?.organizationName ?? 'Asha Children Care Shelter',
                    category: category,
                    title: titleCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    requiredAmount: amt,
                  );

                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.primaryTeal,
                      content: Text('Support request submitted for administrator verification!'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser ??
        SaharaUser(
          uid: 'user_ngo_01',
          email: 'ngo@sahara.org',
          displayName: 'Asha Children Care Trust',
          role: AppConstants.roleNgo,
          organizationName: 'Asha Children Care Shelter & Orphanage',
          registrationNumber: 'NGO-DEL-2018-84920',
          verificationStatus: 'verified',
          createdAt: DateTime.now(),
        );

    final requests = _firestore.getRequestsForOrganization(user.uid);
    final children = _firestore.allChildren;
    final totalFunds = requests.fold<double>(0.0, (acc, r) => acc + r.fundedAmount);
    final approvedCount = requests.where((r) => r.verificationStatus == 'verified').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.organizationName ?? user.displayName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const Text(
              'NGO / Orphanage Operations Portal',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.emergency_rounded, color: AppColors.errorRed),
            tooltip: 'Emergency Hotlines',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrisisHelplineScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            tooltip: 'Profile & Role Switcher',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryTeal,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.primaryTeal,
          tabs: [
            Tab(
              icon: const Icon(Icons.child_care_rounded, size: 20),
              text: 'Children (${children.length})',
            ),
            Tab(
              icon: const Icon(Icons.volunteer_activism_rounded, size: 20),
              text: 'Requests (${requests.length})',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Methodology Children & Screening Flow
          _buildChildrenTab(children, user.organizationName ?? 'Asha Children Care Shelter'),

          // Tab 2: Support Requests List
          _buildRequestsTab(requests, totalFunds, approvedCount),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryTeal,
        icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        label: const Text('Register Child', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChildRegisterScreen(
                shelterName: user.organizationName ?? 'Asha Children Care Shelter & Orphanage',
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChildrenTab(List<ChildModel> children, String shelterName) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Flowchart Methodology Guidance Card
        SaharaCard(
          backgroundColor: AppColors.tealSubtle,
          border: Border.all(color: AppColors.primaryTeal.withOpacity(0.3)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.account_tree_rounded, color: AppColors.primaryTeal, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Mental Health Screening & Support Methodology',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.tealDark),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                '1. Register Child Profile (Pseudonymous ID) ➔ 2. Obtain Guardian Consent & Child Assent ➔ 3. Conduct Age-Appropriate Questionnaire ➔ 4. AI Risk Assessment (Low/Mod/High) ➔ 5. Action (Chatbot / Counsellor / Crisis).',
                style: TextStyle(fontSize: 11, color: AppColors.textPrimary, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'REGISTERED SHELTER CHILDREN',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: AppColors.textMuted),
            ),
            Text('${children.length} Records', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryTeal)),
          ],
        ),
        const SizedBox(height: 10),

        if (children.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text('No children registered yet. Tap "Register Child" below.'),
            ),
          )
        else
          ...children.map((child) => _buildChildTile(child)).toList(),

        const SizedBox(height: 70), // Padding for FAB
      ],
    );
  }

  Widget _buildChildTile(ChildModel child) {
    final bool hasConsent = child.hasConsent;
    final bool isScreened = child.isScreened;

    Color riskColor = AppColors.textMuted;
    if (child.riskLevel == 'high') riskColor = AppColors.errorRed;
    if (child.riskLevel == 'moderate') riskColor = AppColors.warningAmber;
    if (child.riskLevel == 'low') riskColor = AppColors.successGreen;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SaharaCard(
        padding: const EdgeInsets.all(14),
        border: Border.all(
          color: isScreened ? riskColor.withOpacity(0.4) : AppColors.divider,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: isScreened ? riskColor.withOpacity(0.12) : AppColors.surfaceVariant,
                  child: Icon(
                    isScreened ? Icons.psychology_rounded : Icons.face_rounded,
                    color: isScreened ? riskColor : AppColors.textMuted,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            child.id,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              child.ageGroup,
                              style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Alias: "${child.alias}" • Gender: ${child.gender}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: riskColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: riskColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    isScreened ? '${child.riskLevel.toUpperCase()} RISK' : 'PENDING',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: riskColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Education & Needs
            Row(
              children: [
                const Icon(Icons.school_outlined, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Education: ${child.educationStatus} ${child.educationalNeed != null ? "(${child.educationalNeed})" : ""}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Action Buttons based on Flowchart State
            Row(
              children: [
                if (!hasConsent) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.secondaryIndigo,
                        side: const BorderSide(color: AppColors.secondaryIndigo),
                      ),
                      icon: const Icon(Icons.assignment_turned_in_rounded, size: 14),
                      label: const Text('Complete Consent / Assent', style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ConsentScreen(child: child)),
                        );
                      },
                    ),
                  ),
                ] else if (!isScreened) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal),
                      icon: const Icon(Icons.psychology_rounded, size: 14),
                      label: const Text('Start AI Screening', style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => QuestionnaireScreen(child: child)),
                        );
                      },
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.analytics_rounded, size: 14),
                      label: Text('Screened: ${child.lastScreeningScore}/22 (Retake)', style: const TextStyle(fontSize: 11)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => QuestionnaireScreen(child: child)),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestsTab(List<SupportRequestModel> requests, double totalFunds, int approvedCount) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                'Funds Received',
                '₹${totalFunds.toInt()}',
                Icons.volunteer_activism_rounded,
                AppColors.greenSoft,
                AppColors.greenSubtle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                'Approved Requests',
                '$approvedCount',
                Icons.check_circle_outline_rounded,
                AppColors.infoBlue,
                AppColors.infoSubtle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        SaharaButton(
          text: 'Create New Support Request for Donors',
          icon: Icons.add_circle_outline_rounded,
          onPressed: _openCreateRequestDialog,
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Active Support Requests', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.navyDark)),
            Text('${requests.length} Total', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ],
        ),
        const SizedBox(height: 12),

        if (requests.isEmpty) ...[
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No support requests submitted yet.'),
            ),
          ),
        ] else ...[
          ...requests.map((r) => _buildRequestCard(r)).toList(),
        ],
        const SizedBox(height: 60),
      ],
    );
  }

  Widget _buildMetricTile(String label, String value, IconData icon, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color)),
                Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(SupportRequestModel req) {
    final isVerified = req.verificationStatus == 'verified';
    final pct = (req.progressPercent * 100).toInt();

    return SaharaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  req.category.toUpperCase(),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isVerified ? AppColors.greenSubtle : AppColors.warningSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isVerified ? AppColors.greenSoft : AppColors.warningAmber),
                ),
                child: Text(
                  isVerified ? 'Verified & Public ✅' : 'Pending Verification ⏳',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isVerified ? AppColors.greenDark : AppColors.warningAmber,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Text(
            req.title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.navyDark),
          ),
          const SizedBox(height: 4),

          Text(
            req.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Funded: ₹${req.fundedAmount.toInt()} of ₹${req.requiredAmount.toInt()}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              Text('$pct%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryTeal)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: req.progressPercent,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
            ),
          ),
        ],
      ),
    );
  }
}
