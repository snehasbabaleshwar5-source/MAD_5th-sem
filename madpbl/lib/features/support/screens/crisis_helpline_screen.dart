import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/sahara_card.dart';

class CrisisHelplineScreen extends StatelessWidget {
  const CrisisHelplineScreen({super.key});

  void _callHelpline(BuildContext context, String name, String number) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.phone_in_talk_rounded, color: AppColors.errorRed),
            const SizedBox(width: 8),
            Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Direct Emergency Hotline: $number', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navyDark)),
            const SizedBox(height: 8),
            const Text(
              'Connecting to government-authorized child emergency responders. Operates 24x7, toll-free across all states.',
              style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorRed),
            icon: const Icon(Icons.call_rounded, size: 16),
            label: Text('Dial $number'),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.errorRed,
                  behavior: SnackBarBehavior.floating,
                  content: Text('Dialing $name ($number)...'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.errorRed,
        title: const Text('Immediate Support & Helplines'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // High Risk Alert Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.errorSubtle,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.errorRed.withOpacity(0.4), width: 1.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.emergency_rounded, color: AppColors.errorRed, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'High Risk Crisis Escalation Protocol',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.errorRed),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'This child requires immediate trauma-informed adult presence and professional psychological assessment. Follow the statutory emergency contacts below.',
                            style: TextStyle(fontSize: 12, color: AppColors.navyDark, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'NATIONAL EMERGENCY HOTLINES (24x7 TOLL-FREE)',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: AppColors.textMuted),
              ),
              const SizedBox(height: 10),

              _buildHelplineTile(
                context,
                title: 'Childline India (Ministry of WCD)',
                number: '1098',
                description: 'Emergency assistance, rescue, and shelter care for vulnerable & homeless children.',
                badge: 'Primary 24/7',
                color: AppColors.errorRed,
              ),
              const SizedBox(height: 10),

              _buildHelplineTile(
                context,
                title: 'Tele-MANAS (Govt of India)',
                number: '14416',
                description: 'Comprehensive mental health counseling in 20+ regional Indian languages.',
                badge: 'Govt Mental Health',
                color: AppColors.primaryTeal,
              ),
              const SizedBox(height: 10),

              _buildHelplineTile(
                context,
                title: 'KIRAN Mental Health Helpline',
                number: '1800-599-0019',
                description: 'Psychological first aid, crisis intervention, and distress management.',
                badge: 'Psychological Aid',
                color: AppColors.secondaryIndigo,
              ),
              const SizedBox(height: 10),

              _buildHelplineTile(
                context,
                title: 'National Commission for Protection of Child Rights',
                number: '1800-111-203',
                description: 'POCSO compliance and child rights violation reporting.',
                badge: 'Statutory Body',
                color: AppColors.navyDark,
              ),
              const SizedBox(height: 20),

              // Shelter Caseworker Protocol Checklist
              SaharaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.fact_check_rounded, color: AppColors.primaryTeal, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Caseworker De-escalation Checklist',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildChecklistRow('1. Keep the child accompanied by a trusted, gentle adult.'),
                    _buildChecklistRow('2. Move away from noisy areas to the quiet Calm Corner.'),
                    _buildChecklistRow('3. Offer water, a soft blanket, or drawing colors.'),
                    _buildChecklistRow('4. Notify shelter clinical psychologist Dr. Ananya immediately.'),
                    _buildChecklistRow('5. Update Child Welfare Committee (CWC) confidential diary.'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelplineTile(
    BuildContext context, {
    required String title,
    required String number,
    required String description,
    required String badge,
    required Color color,
  }) {
    return SaharaCard(
      padding: const EdgeInsets.all(14),
      border: Border.all(color: color.withOpacity(0.3)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(0.12),
            child: Icon(Icons.call_rounded, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(badge, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.3),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _callHelpline(context, title, number),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.phone_rounded, size: 14, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          'Call $number',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.primaryTeal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
