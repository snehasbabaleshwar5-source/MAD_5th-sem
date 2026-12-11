import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/sahara_card.dart';
import '../../authentication/screens/profile_screen.dart';

class VolunteerDashboardScreen extends StatefulWidget {
  const VolunteerDashboardScreen({super.key});

  @override
  State<VolunteerDashboardScreen> createState() => _VolunteerDashboardScreenState();
}

class _VolunteerDashboardScreenState extends State<VolunteerDashboardScreen> {
  final List<Map<String, dynamic>> _opportunities = [
    {
      'id': 'VOL-001',
      'title': 'Math & Science Remedial Tutoring',
      'shelter': 'Asha Children Care Shelter & Orphanage',
      'schedule': 'Every Saturday, 10:00 AM - 12:00 PM',
      'slots': '3 Openings',
      'joined': false,
      'category': 'Education',
      'icon': Icons.calculate_rounded,
      'color': AppColors.primaryTeal,
    },
    {
      'id': 'VOL-002',
      'title': 'Weekend Art, Clay & Emotional Expression',
      'shelter': 'Railway Youth Transit Shelter',
      'schedule': 'Every Sunday, 3:00 PM - 5:00 PM',
      'slots': '2 Openings',
      'joined': true,
      'category': 'Creative Therapy',
      'icon': Icons.palette_rounded,
      'color': AppColors.secondaryIndigo,
    },
    {
      'id': 'VOL-003',
      'title': 'Library Book Reading & Story Circle',
      'shelter': 'Hope Juvenile Protective Home',
      'schedule': 'Wednesdays, 4:00 PM - 5:30 PM',
      'slots': '4 Openings',
      'joined': false,
      'category': 'Literacy',
      'icon': Icons.auto_stories_rounded,
      'color': AppColors.accentCoral,
    },
    {
      'id': 'VOL-004',
      'title': 'Outdoor Games & Sports Conditioning',
      'shelter': 'Asha Children Care Shelter & Orphanage',
      'schedule': 'Saturday Evenings, 4:30 PM - 6:00 PM',
      'slots': '5 Openings',
      'joined': false,
      'category': 'Physical Health',
      'icon': Icons.sports_soccer_rounded,
      'color': Color(0xFF0D9488),
    },
  ];

  void _toggleJoin(int index) {
    setState(() {
      _opportunities[index]['joined'] = !(_opportunities[index]['joined'] as bool);
    });

    final isJoined = _opportunities[index]['joined'] as bool;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isJoined ? AppColors.successGreen : AppColors.navyDark,
        behavior: SnackBarBehavior.floating,
        content: Text(
          isJoined
              ? 'Signed up for "${_opportunities[index]['title']}". Shelter coordinator notified!'
              : 'Withdrew from "${_opportunities[index]['title']}".',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeRegistrations = _opportunities.where((o) => o['joined'] as bool).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Volunteer Opportunities Hub'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Verified Badge & Protocol Card
            SaharaCard(
              backgroundColor: const Color(0xFFFEF3C7),
              border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.4)),
              child: Row(
                children: const [
                  Icon(Icons.shield_rounded, color: Color(0xFFB45309), size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'POCSO & Child Safeguarding Policy Active',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'All volunteer activities are strictly supervised by shelter caseworkers. Direct unsupervised or private digital contact with minors is prohibited.',
                          style: TextStyle(fontSize: 11, color: Color(0xFF78350F), height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Volunteer Engagement Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D9488).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Impact Portfolio',
                        style: TextStyle(fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$activeRegistrations Active Mentorship Programs',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Verified Volunteer', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'ACTIVE SHELTER VOLUNTEER ROLES',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: AppColors.textMuted),
            ),
            const SizedBox(height: 10),

            ..._opportunities.asMap().entries.map((entry) {
              final index = entry.key;
              final opp = entry.value;
              final isJoined = opp['joined'] as bool;
              final Color cardColor = opp['color'] as Color;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SaharaCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: cardColor.withOpacity(0.12),
                            child: Icon(opp['icon'] as IconData, color: cardColor, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  opp['title'] as String,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  opp['shelter'] as String,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.access_time_rounded, size: 13, color: AppColors.textMuted),
                                    const SizedBox(width: 4),
                                    Text(opp['schedule'] as String, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(opp['slots'] as String, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: isJoined
                            ? OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: AppColors.successGreen),
                                  foregroundColor: AppColors.successGreen,
                                ),
                                icon: const Icon(Icons.check_circle_rounded, size: 16),
                                label: const Text('Enrolled (Tap to Withdraw)'),
                                onPressed: () => _toggleJoin(index),
                              )
                            : ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: cardColor,
                                ),
                                icon: const Icon(Icons.add_task_rounded, size: 16),
                                label: const Text('Join This Mentorship Role'),
                                onPressed: () => _toggleJoin(index),
                              ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
