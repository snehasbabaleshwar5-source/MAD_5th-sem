import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

class RoleBadge extends StatelessWidget {
  final String role;
  final bool showIcon;

  const RoleBadge({
    super.key,
    required this.role,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    Color bgColor;
    IconData icon;
    String label = AppConstants.getRoleLabel(role);

    switch (role) {
      case AppConstants.roleNgo:
        color = AppColors.roleNgo;
        bgColor = AppColors.tealSubtle;
        icon = Icons.apartment_rounded;
        break;
      case AppConstants.roleDonor:
        color = AppColors.roleDonor;
        bgColor = AppColors.infoSubtle;
        icon = Icons.volunteer_activism_rounded;
        break;
      case AppConstants.roleAdmin:
        color = AppColors.roleAdmin;
        bgColor = const Color(0xFFEEF2FF);
        icon = Icons.admin_panel_settings_rounded;
        break;
      case AppConstants.roleVolunteer:
        color = AppColors.roleVolunteer;
        bgColor = AppColors.warningSubtle;
        icon = Icons.handshake_rounded;
        break;
      case AppConstants.roleProfessional:
        color = AppColors.roleProfessional;
        bgColor = AppColors.greenSubtle;
        icon = Icons.psychology_rounded;
        break;
      default:
        color = AppColors.navySlate;
        bgColor = AppColors.surfaceMuted;
        icon = Icons.person_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
