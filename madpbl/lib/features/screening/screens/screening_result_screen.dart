import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/child_model.dart';
import '../../../services/firestore_service.dart';
import '../../../shared/widgets/sahara_button.dart';
import '../../../shared/widgets/sahara_card.dart';
import '../../support/screens/calm_corner_screen.dart';
import '../../support/screens/crisis_helpline_screen.dart';
import '../../counsellor/screens/counsellor_dashboard_screen.dart';

class ScreeningResultScreen extends StatefulWidget {
  final ChildModel child;
  final int totalScore;
  final String riskLevel;
  final Map<String, int> domainScores;
  final String aiSummary;
  final String recommendedAction;
  final Map<int, int> responses;

  const ScreeningResultScreen({
    super.key,
    required this.child,
    required this.totalScore,
    required this.riskLevel,
    required this.domainScores,
    required this.aiSummary,
    required this.recommendedAction,
    required this.responses,
  });

  @override
  State<ScreeningResultScreen> createState() => _ScreeningResultScreenState();
}

class _ScreeningResultScreenState extends State<ScreeningResultScreen> {
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    _saveRecordToDatabase();
  }

  Future<void> _saveRecordToDatabase() async {
    try {
      final firestore = FirestoreService();
      await firestore.saveScreeningRecord(
        childId: widget.child.id,
        childAlias: widget.child.alias,
        screenedBy: 'Authorized Shelter Caseworker',
        responses: widget.responses,
        totalScore: widget.totalScore,
        riskLevel: widget.riskLevel,
        domainScores: widget.domainScores,
        aiSummary: widget.aiSummary,
        recommendedAction: widget.recommendedAction,
        isReferredToCounsellor: widget.riskLevel != 'low',
      );
      if (mounted) setState(() => _isSaved = true);
    } catch (_) {}
  }

  Color _getRiskColor() {
    switch (widget.riskLevel) {
      case 'high':
        return AppColors.errorRed;
      case 'moderate':
        return AppColors.warningAmber;
      default:
        return AppColors.successGreen;
    }
  }

  IconData _getRiskIcon() {
    switch (widget.riskLevel) {
      case 'high':
        return Icons.warning_amber_rounded;
      case 'moderate':
        return Icons.info_outline_rounded;
      default:
        return Icons.sentiment_satisfied_alt_rounded;
    }
  }

  String _getRiskTitle() {
    switch (widget.riskLevel) {
      case 'high':
        return 'HIGH RISK (Immediate Action Required)';
      case 'moderate':
        return 'MODERATE RISK (Counsellor Referral)';
      default:
        return 'LOW RISK (Emotional Support & Wellness)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final riskColor = _getRiskColor();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AI Screening Assessment'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Risk Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: riskColor.withOpacity(0.4), width: 1.5),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: riskColor,
                          child: Icon(_getRiskIcon(), color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getRiskTitle(),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: riskColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Beneficiary: ${widget.child.id} ("${widget.child.alias}")',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.navyDark),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: riskColor.withOpacity(0.3)),
                          ),
                          child: Text(
                            'Score: ${widget.totalScore} / 22',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: riskColor),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // AI Clinical Summary
              SaharaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.auto_awesome_rounded, color: AppColors.secondaryIndigo, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'AI Behavioral & Psychological Observations',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.aiSummary,
                      style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.arrow_right_alt_rounded, color: AppColors.primaryTeal, size: 20),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Decision Protocol: ${widget.recommendedAction}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.navyDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Multi-Domain Breakdown Cards
              const Text(
                'DOMAIN RISK PROFILES',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.domainScores.entries.map((entry) {
                  final score = entry.value;
                  final isElevated = score >= 2;

                  return Container(
                    width: (MediaQuery.of(context).size.width - 40) / 2,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isElevated ? AppColors.errorSubtle : AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isElevated ? AppColors.errorRed.withOpacity(0.3) : AppColors.divider,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isElevated ? AppColors.errorRed : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isElevated ? AppColors.errorRed : AppColors.primaryTeal.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$score',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isElevated ? Colors.white : AppColors.primaryTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Non-Diagnostic Clinical Disclaimer (Statutory Safeguard)
              SaharaCard(
                backgroundColor: AppColors.warningSubtle,
                border: Border.all(color: AppColors.warningAmber.withOpacity(0.3)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.shield_outlined, color: Color(0xFF92400E), size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Clinical Disclaimer: This screening assessment is an AI-assisted preliminary triage and prioritization tool. It does NOT constitute a formal medical, psychological, or psychiatric diagnosis. All moderate and high-risk cases must be evaluated by a certified mental health professional.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF92400E), height: 1.35, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Decision Making Action Buttons (Branching as per Methodology Flowchart)
              if (widget.riskLevel == 'low') ...[
                SaharaButton(
                  text: 'Open AI-Powered Emotional Support (Calm Corner)',
                  icon: Icons.spa_rounded,
                  backgroundColor: AppColors.primaryTeal,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CalmCornerScreen(childAlias: widget.child.alias),
                      ),
                    );
                  },
                ),
              ] else if (widget.riskLevel == 'moderate') ...[
                SaharaButton(
                  text: 'Refer to Counsellor & Schedule Session',
                  icon: Icons.psychology_rounded,
                  backgroundColor: AppColors.secondaryIndigo,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CounsellorDashboardScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.spa_rounded, size: 18),
                  label: const Text('Also Access Calm Breathing Corner'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CalmCornerScreen(childAlias: widget.child.alias),
                      ),
                    );
                  },
                ),
              ] else ...[
                // High Risk: Immediate Crisis Support
                SaharaButton(
                  text: 'Immediate Crisis Support & Hotlines (1098)',
                  icon: Icons.emergency_rounded,
                  backgroundColor: AppColors.errorRed,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CrisisHelplineScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.medical_services_rounded, size: 18, color: AppColors.navyDark),
                  label: const Text('Open Counsellor Triage Queue'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CounsellorDashboardScreen(),
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 12),

              Center(
                child: Text(
                  _isSaved ? '✓ Screening results recorded in secure database' : 'Saving results...',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
