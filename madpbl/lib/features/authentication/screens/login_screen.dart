import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../services/auth_service.dart';
import '../../../shared/widgets/sahara_button.dart';
import '../../../shared/widgets/sahara_card.dart';
import '../../../core/routing/role_router.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController(text: 'ngo@sahara.org');
  final TextEditingController _passwordController = TextEditingController(text: 'Sahara@2026');

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedRole = AppConstants.roleNgo;

  final List<Map<String, dynamic>> _roles = [
    {
      'role': AppConstants.roleNgo,
      'label': 'NGO Worker',
      'icon': Icons.business_rounded,
      'email': 'ngo@sahara.org',
      'desc': 'Child intake, screening, shelter care & requests',
      'color': AppColors.primaryTeal,
    },
    {
      'role': AppConstants.roleProfessional,
      'label': 'Counsellor',
      'icon': Icons.psychology_rounded,
      'email': 'mentalhealth@sahara.org',
      'desc': 'Triage queue, psychological support & sessions',
      'color': AppColors.secondaryIndigo,
    },
    {
      'role': AppConstants.roleDonor,
      'label': 'Donor',
      'icon': Icons.favorite_rounded,
      'email': 'donor@sahara.org',
      'desc': 'Educational sponsorships & transparent giving',
      'color': AppColors.accentCoral,
    },
    {
      'role': AppConstants.roleVolunteer,
      'label': 'Volunteer',
      'icon': Icons.handshake_rounded,
      'email': 'volunteer@sahara.org',
      'desc': 'Community mentoring, tutoring & creative arts',
      'color': Color(0xFF0D9488),
    },
    {
      'role': AppConstants.roleAdmin,
      'label': 'Admin',
      'icon': Icons.admin_panel_settings_rounded,
      'email': 'admin@sahara.org',
      'desc': 'Verification, audit logs & compliance control',
      'color': AppColors.navyDark,
    },
  ];

  void _onRoleSelected(String role, String email) {
    setState(() {
      _selectedRole = role;
      _emailController.text = email;
      _passwordController.text = 'Sahara@2026';
      _errorMessage = null;
    });
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await AuthService().signIn(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primaryTeal,
            behavior: SnackBarBehavior.floating,
            content: Text('Welcome, ${user.displayName}! Logged in as ${AppConstants.getRoleLabel(user.role)}.'),
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RoleRouter()),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Invalid email or password. Please use the quick demo accounts above.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeRoleData = _roles.firstWhere(
      (r) => r['role'] == _selectedRole,
      orElse: () => _roles[0],
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),

                // Top Emblem & App Name
                Center(
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.tealLight, AppColors.primaryTeal],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryTeal.withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.volunteer_activism_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                const Text(
                  AppConstants.appName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.0,
                    color: AppColors.navyDark,
                  ),
                ),
                const SizedBox(height: 4),

                const Text(
                  'Select your concerned stakeholder role to sign in:',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
                const SizedBox(height: 20),

                // Role Selector Tabs / Cards
                const Text(
                  'CONCERNED PERSON ROLE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _roles.map((r) {
                      final isSelected = r['role'] == _selectedRole;
                      final Color cardColor = r['color'] as Color;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          onTap: () => _onRoleSelected(r['role'] as String, r['email'] as String),
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? cardColor.withOpacity(0.12) : AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? cardColor : AppColors.divider,
                                width: isSelected ? 2.0 : 1.0,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: cardColor.withOpacity(0.15),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  r['icon'] as IconData,
                                  size: 18,
                                  color: isSelected ? cardColor : AppColors.textMuted,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  r['label'] as String,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                    color: isSelected ? cardColor : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Selected Role Information Pill
                SaharaCard(
                  padding: const EdgeInsets.all(12),
                  backgroundColor: (activeRoleData['color'] as Color).withOpacity(0.08),
                  border: Border.all(color: (activeRoleData['color'] as Color).withOpacity(0.25)),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: (activeRoleData['color'] as Color).withOpacity(0.2),
                        child: Icon(activeRoleData['icon'] as IconData, size: 16, color: activeRoleData['color'] as Color),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Signing in as: ${activeRoleData['label']}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: activeRoleData['color'] as Color,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              activeRoleData['desc'] as String,
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: const Text('Demo Auto-filled', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Error Message Display
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.errorSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.errorRed.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: AppColors.errorRed, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(fontSize: 12, color: AppColors.errorRed, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Email Input
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Authorized Email',
                    hintText: 'e.g. ngo@sahara.org',
                    prefixIcon: Icon(Icons.email_outlined, size: 20),
                  ),
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 16),

                // Password Input
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        size: 20,
                        color: AppColors.textMuted,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: Validators.validatePassword,
                ),
                const SizedBox(height: 8),

                // Forgot Password link
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                      );
                    },
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryTeal),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Sign In Button
                SaharaButton(
                  text: 'Sign In to ${_roles.firstWhere((r) => r['role'] == _selectedRole)['label']} Portal',
                  icon: Icons.login_rounded,
                  isLoading: _isLoading,
                  onPressed: _handleLogin,
                ),
                const SizedBox(height: 16),

                // Register Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?", style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RegisterScreen()),
                        );
                      },
                      child: const Text(
                        'Register Organization',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Statutory Privacy Notice
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.shield_outlined, size: 14, color: AppColors.textMuted),
                        SizedBox(width: 6),
                        Text(
                          'JJ Act 2015 & POCSO Protected Portal',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
