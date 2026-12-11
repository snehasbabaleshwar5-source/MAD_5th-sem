import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';
import '../../../shared/widgets/role_badge.dart';
import '../../../shared/widgets/sahara_button.dart';
import '../../../shared/widgets/sahara_card.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _auth = AuthService();

  void _onRoleSwitched(String role) {
    _auth.switchDemoRole(role);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryTeal,
        content: Text('Switched view to: ${AppConstants.getRoleLabel(role)}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _handleLogout() async {
    await _auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser ??
        SaharaUser(
          uid: 'demo_user',
          email: 'ngo@sahara.org',
          displayName: 'Asha Children Care Trust',
          role: AppConstants.roleNgo,
          organizationName: 'Asha Children Care Shelter & Orphanage',
          registrationNumber: 'NGO-DEL-2018-84920',
          verificationStatus: 'verified',
          createdAt: DateTime.now(),
        );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My SAHARA Profile'),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.errorRed),
            tooltip: 'Sign Out',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // User Header Card
            SaharaCard(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primaryTeal.withOpacity(0.12),
                    child: Text(
                      user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    user.displayName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),

                  Text(
                    user.email,
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RoleBadge(role: user.role),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: user.isVerified ? AppColors.greenSubtle : AppColors.warningSubtle,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: user.isVerified ? AppColors.greenSoft : AppColors.warningAmber,
                          ),
                        ),
                        child: Text(
                          user.isVerified ? 'Verified ✅' : 'Pending Verification ⏳',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: user.isVerified ? AppColors.greenDark : AppColors.warningAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Stakeholder Quick Role Switcher (For Evaluation & Demonstrations)
            SaharaCard(
              backgroundColor: AppColors.tealSubtle,
              border: Border.all(color: AppColors.primaryTeal.withOpacity(0.2)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.swap_horiz_rounded, color: AppColors.primaryTeal),
                      SizedBox(width: 8),
                      Text(
                        'Evaluation Role Switcher (Switch Stakeholder):',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.tealDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.allRoles.map((role) {
                      final isSelected = user.role == role;
                      final label = AppConstants.getRoleLabel(role);
                      return ChoiceChip(
                        label: Text(label),
                        selected: isSelected,
                        selectedColor: AppColors.primaryTeal,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.navyDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) => _onRoleSwitched(role),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Role Details & Permissions Card
            SaharaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Role Details & Permissions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  if (user.organizationName != null) ...[
                    _buildInfoRow('Organization', user.organizationName!),
                  ],
                  if (user.registrationNumber != null) ...[
                    _buildInfoRow('Registration / Darpan ID', user.registrationNumber!),
                  ],
                  if (user.licenseNumber != null) ...[
                    _buildInfoRow('Medical / Psychology License', user.licenseNumber!),
                  ],
                  if (user.volunteerSkills != null && user.volunteerSkills!.isNotEmpty) ...[
                    _buildInfoRow('Registered Skills', user.volunteerSkills!.join(', ')),
                  ],
                  _buildInfoRow('Account Created', '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}'),
                  _buildInfoRow('Role Level', AppConstants.getRoleLabel(user.role)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Legal & Safeguarding Notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Child Protection & Privacy Compliance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  SizedBox(height: 4),
                  Text(
                    'Complies with Juvenile Justice Act 2015 (Section 74). Child identities are pseudonymized. Sensitive mental health records are never accessible by donors or unauthorized volunteers.',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Sign Out Button
            SaharaButton(
              label: 'Sign Out',
              isOutlined: true,
              color: AppColors.errorRed,
              icon: Icons.logout_rounded,
              onPressed: _handleLogout,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
