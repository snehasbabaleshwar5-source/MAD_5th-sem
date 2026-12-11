import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../services/auth_service.dart';
import '../../../shared/widgets/sahara_button.dart';
import '../../../shared/widgets/sahara_card.dart';
import '../../../core/routing/role_router.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedRole = AppConstants.roleNgo;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // Role-Specific Fields
  final TextEditingController _orgNameController = TextEditingController();
  final TextEditingController _regNumController = TextEditingController();
  final TextEditingController _licenseController = TextEditingController();

  final List<String> _selectedSkills = [];
  final List<String> _availableSkills = [
    'Math & Science Tutoring',
    'English Language Mentoring',
    'Creative Art & Craft',
    'Sports & Physical Activity',
    'Storytelling & Reading',
    'Shelter Logistics & Food Drive',
  ];

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await AuthService().registerUser(
        email: _emailController.text,
        password: _passwordController.text,
        displayName: _nameController.text,
        role: _selectedRole,
        organizationName: _selectedRole == AppConstants.roleNgo ? _orgNameController.text : null,
        registrationNumber: _selectedRole == AppConstants.roleNgo ? _regNumController.text : null,
        licenseNumber: _selectedRole == AppConstants.roleProfessional ? _licenseController.text : null,
        volunteerSkills: _selectedRole == AppConstants.roleVolunteer ? _selectedSkills : null,
        phoneNumber: _phoneController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primaryTeal,
            content: Text(
              user.isNgo
                  ? 'Registration submitted! Organization pending administrator verification.'
                  : 'Account created successfully! Welcome to SAHARA.',
            ),
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RoleRouter()),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Registration could not be completed. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Register with SAHARA'),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Role Selection Header
                const Text(
                  'Select Your Stakeholder Role',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navyDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Permissions and features are tailored to your authorized role',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),

                // Role Selector Horizontal Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: AppConstants.allRoles.map((role) {
                      final isSelected = _selectedRole == role;
                      final label = AppConstants.getRoleLabel(role);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: isSelected,
                          selectedColor: AppColors.primaryTeal,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.navyDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          onSelected: (_) => setState(() => _selectedRole = role),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // Role Notice Card
                if (_selectedRole == AppConstants.roleNgo) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warningSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.warningAmber.withOpacity(0.4)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(Icons.gavel_rounded, color: AppColors.warningAmber, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'NGO Safeguard Notice: To prevent fraudulent fundraising, NGO profiles require verification by the Platform Administrator before publishing support requests.',
                            style: TextStyle(fontSize: 11, color: Color(0xFF78350F), height: 1.3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Error Message Display
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.errorSubtle,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(fontSize: 12, color: AppColors.errorRed),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Common Information Section
                SaharaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Account Credentials',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: _selectedRole == AppConstants.roleNgo
                              ? 'Contact Person / Representative Name'
                              : 'Full Name',
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        validator: (v) => Validators.validateRequired(v, 'Name'),
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Official Email Address',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: Validators.validateEmail,
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Contact Phone Number',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) => Validators.validateRequired(v, 'Phone number'),
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password (min. 6 characters)',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: Validators.validatePassword,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Role-Specific Profile Details
                if (_selectedRole == AppConstants.roleNgo) ...[
                  SaharaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Organization & Legal Documentation',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _orgNameController,
                          decoration: const InputDecoration(
                            labelText: 'Registered NGO / Orphanage Name',
                            prefixIcon: Icon(Icons.apartment_rounded),
                          ),
                          validator: (v) => Validators.validateRequired(v, 'Organization Name'),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _regNumController,
                          decoration: const InputDecoration(
                            labelText: 'Registration / NGO Darpan Number',
                            prefixIcon: Icon(Icons.badge_outlined),
                            helperText: 'e.g. NGO-DEL-2018-84920 or Trust Deed No.',
                          ),
                          validator: (v) => Validators.validateRequired(v, 'Registration Number'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_selectedRole == AppConstants.roleProfessional) ...[
                  SaharaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Clinical Credentials & License',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _licenseController,
                          decoration: const InputDecoration(
                            labelText: 'Medical Council / RCI License ID',
                            prefixIcon: Icon(Icons.verified_rounded),
                            helperText: 'e.g. RCI-CLINICAL-PSY-4891',
                          ),
                          validator: (v) => Validators.validateRequired(v, 'License Number'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_selectedRole == AppConstants.roleVolunteer) ...[
                  SaharaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Volunteer Skills & Availability',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Select your support skills (All child interactions are supervised):',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _availableSkills.map((skill) {
                            final isSel = _selectedSkills.contains(skill);
                            return FilterChip(
                              label: Text(skill),
                              selected: isSel,
                              selectedColor: AppColors.tealSubtle,
                              checkmarkColor: AppColors.primaryTeal,
                              onSelected: (val) {
                                setState(() {
                                  if (val) {
                                    _selectedSkills.add(skill);
                                  } else {
                                    _selectedSkills.remove(skill);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Submit Registration Button
                SaharaButton(
                  label: 'Complete Registration ➔',
                  isLoading: _isLoading,
                  onPressed: _handleRegister,
                ),
                const SizedBox(height: 16),

                // Back to Login Link
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Already registered? Back to Login'),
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
