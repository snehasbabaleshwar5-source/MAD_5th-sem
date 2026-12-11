import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../../services/auth_service.dart';
import '../../features/ngo/screens/ngo_dashboard_screen.dart';
import '../../features/counsellor/screens/counsellor_dashboard_screen.dart';
import '../../features/donor/screens/donor_dashboard_screen.dart';
import '../../features/volunteer/screens/volunteer_dashboard_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/authentication/screens/profile_screen.dart';

class RoleRouter extends StatefulWidget {
  const RoleRouter({super.key});

  @override
  State<RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<RoleRouter> {
  final AuthService _auth = AuthService();
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    _auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  Widget _getCurrentDashboard() {
    final role = _auth.currentUser?.role ?? AppConstants.roleNgo;

    switch (role) {
      case AppConstants.roleNgo:
        return const NgoDashboardScreen();
      case AppConstants.roleProfessional:
        return const CounsellorDashboardScreen();
      case AppConstants.roleDonor:
        return const DonorDashboardScreen();
      case AppConstants.roleVolunteer:
        return const VolunteerDashboardScreen();
      case AppConstants.roleAdmin:
        return const AdminDashboardScreen();
      default:
        return const NgoDashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _getCurrentDashboard(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: screens[_navIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (idx) => setState(() => _navIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Roles & Profile',
          ),
        ],
      ),
    );
  }
}
