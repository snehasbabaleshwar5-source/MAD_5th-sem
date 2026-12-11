import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/screening_model.dart';
import '../../../services/firestore_service.dart';
import '../../../shared/widgets/sahara_card.dart';
import '../../support/screens/crisis_helpline_screen.dart';
import '../../support/screens/calm_corner_screen.dart';

class CounsellorDashboardScreen extends StatefulWidget {
  const CounsellorDashboardScreen({super.key});

  @override
  State<CounsellorDashboardScreen> createState() => _CounsellorDashboardScreenState();
}

class _CounsellorDashboardScreenState extends State<CounsellorDashboardScreen> {
  final FirestoreService _firestore = FirestoreService();

  @override
  void initState() {
    super.initState();
    _firestore.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    _firestore.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() {
    if (mounted) setState(() {});
  }

  void _showScheduleDialog(ScreeningRecord record) {
    final noteController = TextEditingController(text: record.counsellorNotes ?? '');
    DateTime selectedDate = record.followUpDate ?? DateTime.now().add(const Duration(days: 2));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.calendar_month_rounded, color: AppColors.secondaryIndigo),
              const SizedBox(width: 8),
              Text('Schedule Session: ${record.childAlias}', style: const TextStyle(fontSize: 16)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Child ID: ${record.childId}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
                const SizedBox(height: 12),
                const Text('Session Date & Time:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        const Icon(Icons.edit_calendar_rounded, size: 18, color: AppColors.secondaryIndigo),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Clinical Notes & Intervention Focus:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                TextField(
                  controller: noteController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Trauma grounding, sleep hygiene, peer group integration...',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondaryIndigo),
              onPressed: () async {
                await _firestore.scheduleCounsellorSession(
                  screeningId: record.id,
                  sessionDate: selectedDate,
                  sessionNotes: noteController.text.trim(),
                );
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.secondaryIndigo,
                      content: Text('Session scheduled for ${record.childAlias} on ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                    ),
                  );
                }
              },
              child: const Text('Confirm Schedule'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRecordDetailsDialog(ScreeningRecord record) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.analytics_rounded, color: AppColors.primaryTeal),
            const SizedBox(width: 8),
            Text('Assessment: ${record.childAlias}', style: const TextStyle(fontSize: 16)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Child ID: ${record.childId}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
              const SizedBox(height: 4),
              Text('Triage Score: ${record.totalScore} / 22 (${record.riskLevel.toUpperCase()} RISK)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: record.riskLevel == 'high'
                        ? AppColors.errorRed
                        : record.riskLevel == 'moderate'
                            ? AppColors.warningAmber
                            : AppColors.successGreen,
                  )),
              const SizedBox(height: 12),
              const Text('AI Clinical Summary:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(record.aiSummary, style: const TextStyle(fontSize: 12, height: 1.35)),
              const SizedBox(height: 12),
              const Text('Domain Risk Scores:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              ...record.domainScores.entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.key, style: const TextStyle(fontSize: 12)),
                        Text('${e.value}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )),
              if (record.counsellorNotes != null && record.counsellorNotes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Counsellor Progress Notes:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(record.counsellorNotes!, style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondaryIndigo),
            onPressed: () {
              Navigator.pop(ctx);
              _showScheduleDialog(record);
            },
            child: const Text('Schedule Session'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final queue = _firestore.getCounsellorQueue();
    final allScreenings = _firestore.allScreenings;
    final highCount = allScreenings.where((s) => s.riskLevel == 'high').length;
    final modCount = allScreenings.where((s) => s.riskLevel == 'moderate').length;
    final lowCount = allScreenings.where((s) => s.riskLevel == 'low').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryIndigo,
        title: const Text('Counsellor Clinical Dashboard'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.emergency_rounded, color: Colors.white),
            tooltip: 'Emergency Hotlines',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrisisHelplineScreen())),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Clinical Non-Diagnostic Disclaimer Banner
            SaharaCard(
              backgroundColor: AppColors.secondaryIndigo.withOpacity(0.08),
              border: Border.all(color: AppColors.secondaryIndigo.withOpacity(0.2)),
              child: Row(
                children: const [
                  Icon(Icons.psychology_rounded, color: AppColors.secondaryIndigo, size: 24),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Triage & Intervention Protocol: All assessments are AI-assisted screenings. Licensed psychological evaluation is required for clinical diagnosis and therapy formulation.',
                      style: TextStyle(fontSize: 11, color: AppColors.navyDark, height: 1.35, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // KPI Metrics Row
            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    label: 'High Priority',
                    count: '$highCount',
                    color: AppColors.errorRed,
                    icon: Icons.priority_high_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    label: 'Moderate',
                    count: '$modCount',
                    color: AppColors.warningAmber,
                    icon: Icons.hourglass_top_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    label: 'Low / Stable',
                    count: '$lowCount',
                    color: AppColors.successGreen,
                    icon: Icons.check_circle_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Triage Action Queue Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'ACTIVE CLINICAL TRIAGE QUEUE',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: AppColors.textMuted),
                ),
                Text(
                  '${queue.length} Children Needing Review',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.secondaryIndigo),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (queue.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Center(
                  child: Column(
                    children: const [
                      Icon(Icons.done_all_rounded, color: AppColors.successGreen, size: 36),
                      SizedBox(height: 8),
                      Text('No urgent cases in triage queue.', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              )
            else
              ...queue.map((record) {
                final isHigh = record.riskLevel == 'high';
                final color = isHigh ? AppColors.errorRed : AppColors.warningAmber;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SaharaCard(
                    padding: const EdgeInsets.all(14),
                    border: Border.all(color: color.withOpacity(0.3)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: color.withOpacity(0.12),
                              child: Icon(
                                isHigh ? Icons.warning_rounded : Icons.info_rounded,
                                color: color,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${record.childAlias} (${record.childId})',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                                  ),
                                  Text(
                                    'Score: ${record.totalScore}/22 • ${isHigh ? "High Risk" : "Moderate Risk"}',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                record.riskLevel.toUpperCase(),
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          record.aiSummary,
                          style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.35),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (record.counsellorNotes != null && record.counsellorNotes!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.note_alt_outlined, size: 14, color: AppColors.secondaryIndigo),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Note: ${record.counsellorNotes}',
                                    style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.remove_red_eye_rounded, size: 14),
                                label: const Text('View Assessment', style: TextStyle(fontSize: 11)),
                                onPressed: () => _showRecordDetailsDialog(record),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondaryIndigo),
                                icon: const Icon(Icons.calendar_month_rounded, size: 14),
                                label: const Text('Schedule', style: TextStyle(fontSize: 11)),
                                onPressed: () => _showScheduleDialog(record),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 16),

            // Quick Relaxation & Coping Access
            SaharaCard(
              backgroundColor: AppColors.tealSubtle,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryTeal,
                  child: Icon(Icons.spa_rounded, color: Colors.white, size: 20),
                ),
                title: const Text('Test Emotional Support (Calm Corner)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                subtitle: const Text('Interactive breathing circle & Sahara Mitra AI chatbot', style: TextStyle(fontSize: 11)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CalmCornerScreen(childAlias: 'Demo Child'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String count,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(count, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
              Icon(icon, size: 18, color: color),
            ],
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
