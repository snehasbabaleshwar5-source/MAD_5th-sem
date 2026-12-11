import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/child_model.dart';
import '../../../services/firestore_service.dart';
import '../../../shared/widgets/sahara_button.dart';
import '../../../shared/widgets/sahara_card.dart';
import '../../screening/screens/consent_screen.dart';

class ChildRegisterScreen extends StatefulWidget {
  final String shelterName;

  const ChildRegisterScreen({
    super.key,
    this.shelterName = 'Asha Children Care Shelter & Orphanage',
  });

  @override
  State<ChildRegisterScreen> createState() => _ChildRegisterScreenState();
}

class _ChildRegisterScreenState extends State<ChildRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _aliasController = TextEditingController();
  final _needController = TextEditingController();
  final _targetController = TextEditingController();
  final _notesController = TextEditingController();

  String _ageGroup = '6-10 years';
  String _gender = 'Male';
  String _educationStatus = 'Out of School';
  bool _isSaving = false;

  final List<String> _ageGroups = ['6-10 years', '11-14 years', '15-18 years'];
  final List<String> _genders = ['Male', 'Female', 'Other', 'Undisclosed'];
  final List<String> _eduStatuses = [
    'Out of School',
    'Remedial Bridge Course',
    'Formal School Enrolled',
    'Vocational Training',
  ];

  @override
  void dispose() {
    _aliasController.dispose();
    _needController.dispose();
    _targetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleRegisterChild() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final firestore = FirestoreService();
      final targetAmount = double.tryParse(_targetController.text.trim()) ?? 0.0;

      final registeredChild = await firestore.registerChild(
        alias: _aliasController.text.trim(),
        ageGroup: _ageGroup,
        gender: _gender,
        shelterLocation: widget.shelterName,
        educationStatus: _educationStatus,
        educationalNeed: _needController.text.trim().isNotEmpty ? _needController.text.trim() : null,
        sponsorshipTarget: targetAmount,
        initialNote: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primaryTeal,
            behavior: SnackBarBehavior.floating,
            content: Text('Registered child profile with ID ${registeredChild.id}'),
          ),
        );

        // Advance to Step 3 of Flowchart: Consent & Assent
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ConsentScreen(child: registeredChild),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.errorRed,
            content: Text('Failed to register child profile. Please check inputs.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Register Child Profile'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Statutory Privacy Safeguard Header
                SaharaCard(
                  backgroundColor: AppColors.tealSubtle,
                  border: Border.all(color: AppColors.primaryTeal.withOpacity(0.3)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.privacy_tip_rounded, color: AppColors.primaryTeal, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'JJ Act 2015 (Section 74) Pseudonymization Protocol',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.tealDark,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Do NOT enter the child\'s real legal name. Enter a protective alias or code name (e.g. "Brave Star"). A unique ID (CHD-YYYY-XXXX) will be generated automatically.',
                              style: TextStyle(fontSize: 11, color: AppColors.textPrimary, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Alias / Code Name
                const Text(
                  'Child Pseudonym / Alias *',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _aliasController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Little Sparrow, Brave Falcon, Blue Sky',
                    prefixIcon: Icon(Icons.face_retouching_natural_rounded, size: 20),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please provide a protective alias/code name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Age Group & Gender Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Age Group *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _ageGroup,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                            items: _ageGroups.map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(fontSize: 13)))).toList(),
                            onChanged: (val) => setState(() => _ageGroup = val!),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Gender *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _gender,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                            items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(fontSize: 13)))).toList(),
                            onChanged: (val) => setState(() => _gender = val!),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Shelter Location
                const Text(
                  'Shelter / Institutional Home',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_city_rounded, size: 18, color: AppColors.textMuted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.shelterName,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Educational Status
                const Text(
                  'Educational Status *',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _educationStatus,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.school_rounded, size: 20),
                  ),
                  items: _eduStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                  onChanged: (val) => setState(() => _educationStatus = val!),
                ),
                const SizedBox(height: 16),

                // Educational Recovery Need
                const Text(
                  'Educational Support Need',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _needController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Remedial Bridge Course Tuition & Science Kit',
                    prefixIcon: Icon(Icons.menu_book_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 16),

                // Sponsorship Target Amount
                const Text(
                  'Estimated Educational Sponsorship Needed (₹)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _targetController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'e.g. 5000',
                    prefixIcon: Icon(Icons.currency_rupee_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 16),

                // Caseworker Observation Notes
                const Text(
                  'Caseworker Initial Notes (Confidential)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Observations regarding trauma triggers, communication comfort, or sleep habits...',
                  ),
                ),
                const SizedBox(height: 24),

                // Submit Button
                SaharaButton(
                  text: 'Save Profile & Proceed to Consent / Assent',
                  icon: Icons.arrow_forward_rounded,
                  isLoading: _isSaving,
                  onPressed: _handleRegisterChild,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
