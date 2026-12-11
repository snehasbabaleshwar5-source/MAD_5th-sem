import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/user_model.dart';
import '../../../models/support_request_model.dart';
import '../../../models/audit_log_model.dart';
import '../../../services/firestore_service.dart';
import '../../../shared/widgets/sahara_card.dart';
import '../../authentication/screens/profile_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  final FirestoreService _firestore = FirestoreService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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

  @override
  Widget build(BuildContext context) {
    final pendingNgos = _firestore.getPendingNgoApprovals();
    final pendingRequests = _firestore.getPendingRequestApprovals();
    final totalDonations = _firestore.allDonations.fold<double>(0.0, (acc, d) => acc + d.amount);
    final verifiedNgos = _firestore.allOrganizations.where((o) => o.verificationStatus == 'verified').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('SAHARA Governance Portal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('Administrator & Regulatory Oversight', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
        actions: [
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
            Tab(text: 'NGO Verification (${pendingNgos.length})'),
            Tab(text: 'Requests (${pendingRequests.length})'),
            const Tab(text: 'Audit Logs'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Platform KPI Metric Strip
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildAdminKpi(
                    'Verified NGOs',
                    '$verifiedNgos',
                    Icons.apartment_rounded,
                    AppColors.primaryTeal,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildAdminKpi(
                    'Pending Reviews',
                    '${pendingNgos.length + pendingRequests.length}',
                    Icons.hourglass_top_rounded,
                    AppColors.warningAmber,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildAdminKpi(
                    'Total Aid Mobilized',
                    '₹${totalDonations.toInt()}',
                    Icons.volunteer_activism_rounded,
                    AppColors.greenSoft,
                  ),
                ),
              ],
            ),
          ),

          // Tab Content Area
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // TAB 1: NGO VERIFICATION WORKFLOW
                _buildNgoVerificationTab(pendingNgos),

                // TAB 2: SUPPORT REQUEST APPROVALS
                _buildRequestApprovalsTab(pendingRequests),

                // TAB 3: SYSTEM AUDIT LOGS
                _buildAuditLogsTab(_firestore.allAuditLogs),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminKpi(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // TAB 1: NGO VERIFICATION
  Widget _buildNgoVerificationTab(List<SaharaUser> pendingNgos) {
    if (pendingNgos.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline_rounded, size: 48, color: AppColors.greenSoft),
              SizedBox(height: 12),
              Text('All NGO applications verified!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 4),
              Text('No pending organization registrations in the queue.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: pendingNgos.length,
      itemBuilder: (context, idx) {
        final org = pendingNgos[idx];
        return SaharaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      org.organizationName ?? org.displayName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.navyDark),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.warningSubtle, borderRadius: BorderRadius.circular(10)),
                    child: const Text('Pending Review', style: TextStyle(fontSize: 10, color: AppColors.warningAmber, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text('Registration / Darpan ID: ${org.registrationNumber ?? "N/A"}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              Text('Official Email: ${org.email} • Phone: ${org.phoneNumber ?? "N/A"}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.errorRed,
                        side: const BorderSide(color: AppColors.errorRed),
                      ),
                      onPressed: () => _firestore.updateNgoVerification(org.uid, false),
                      child: const Text('Reject ✕'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.greenSoft,
                      ),
                      onPressed: () => _firestore.updateNgoVerification(org.uid, true),
                      child: const Text('Approve & Verify ✓'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // TAB 2: REQUEST APPROVALS
  Widget _buildRequestApprovalsTab(List<SupportRequestModel> pendingRequests) {
    if (pendingRequests.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.done_all_rounded, size: 48, color: AppColors.primaryTeal),
              SizedBox(height: 12),
              Text('Support request queue clear!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 4),
              Text('All submitted aid requests have been reviewed.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: pendingRequests.length,
      itemBuilder: (context, idx) {
        final req = pendingRequests[idx];
        return SaharaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.primaryTeal.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                    child: Text(req.category.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryTeal)),
                  ),
                  Text('Required: ₹${req.requiredAmount.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.navyDark)),
                ],
              ),
              const SizedBox(height: 8),
              Text(req.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 2),
              Text('Submitted by: ${req.organizationName}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              const SizedBox(height: 6),
              Text(req.description, style: const TextStyle(fontSize: 12, color: Color(0xFF334155))),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.errorRed,
                        side: const BorderSide(color: AppColors.errorRed),
                      ),
                      onPressed: () => _firestore.updateRequestVerification(req.id, false),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                      ),
                      onPressed: () => _firestore.updateRequestVerification(req.id, true),
                      child: const Text('Publish to Donors ✓'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // TAB 3: AUDIT LOGS
  Widget _buildAuditLogsTab(List<AuditLogModel> logs) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: logs.length,
      itemBuilder: (context, idx) {
        final log = logs[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.history_rounded, size: 16, color: AppColors.navyDark),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(log.action, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryTeal)),
                        Text('${log.timestamp.day}/${log.timestamp.month} ${log.timestamp.hour}:${log.timestamp.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(log.details, style: const TextStyle(fontSize: 12, color: AppColors.navyDark)),
                    const SizedBox(height: 2),
                    Text('Actor: ${log.actorName} (${log.actorRole.toUpperCase()})', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
