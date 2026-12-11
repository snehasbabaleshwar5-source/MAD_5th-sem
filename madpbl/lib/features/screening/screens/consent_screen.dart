import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/child_model.dart';
import '../../../services/firestore_service.dart';
import '../../../shared/widgets/sahara_button.dart';
import '../../../shared/widgets/sahara_card.dart';
import 'questionnaire_screen.dart';

class ConsentScreen extends StatefulWidget {
  final ChildModel child;

  const ConsentScreen({super.key, required this.child});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _guardianConsent = false;
  bool _childAssent = false;
  bool _understandsVoluntary = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _guardianConsent = widget.child.guardianConsent;
    _childAssent = widget.child.childAssent;
    _understandsVoluntary = _guardianConsent && _childAssent;
  }

  bool get _canProceed => _guardianConsent && _childAssent && _understandsVoluntary;

  Future<void> _handleConfirmAndProceed() async {
    if (!_canProceed) return;

    setState(() => _isSaving = true);

    try {
      final firestore = FirestoreService();
      await firestore.updateChildConsent(
        childId: widget.child.id,
        guardianConsent: _guardianConsent,
        childAssent: _childAssent,
      );

      final updatedChild = widget.child.copyWith(
        guardianConsent: _guardianConsent,
        childAssent: _childAssent,
        consentTimestamp: DateTime.now(),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => QuestionnaireScreen(child: updatedChild),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.errorRed,
            content: Text('Failed to update consent. Please try again.'),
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
        title: const Text('Consent & Assent Protocol'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Child Pseudonym Profile Banner
              SaharaCard(
                backgroundColor: AppColors.primaryTeal.withOpacity(0.08),
                border: Border.all(color: AppColors.primaryTeal.withOpacity(0.3)),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primaryTeal,
                      child: const Icon(Icons.shield_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Child ID: ${widget.child.id}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navyDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Alias: "${widget.child.alias}" • ${widget.child.ageGroup}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.child.shelterLocation,
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Flowchart Step Indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.secondaryIndigo.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.checklist_rtl_rounded, size: 18, color: AppColors.secondaryIndigo),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Methodology Step 2 & 3: Mandatory Dual-Gate Consent & Assent before screening',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.secondaryIndigo),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Gate 1: Guardian / Superintendent Consent
              SaharaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.verified_user_rounded, color: AppColors.primaryTeal, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Gate 1: Guardian / Shelter Consent',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'I, as the authorized Shelter Caseworker / Superintendent acting under Child Welfare Committee (CWC) guidelines, hereby authorize the administration of this standardized psychological wellness screening questionnaire for preliminary triage and emotional support.',
                      style: TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.35),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Guardian / Superintendent Consent Granted',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Authorized under JJ Act 2015 institutional care protocols', style: TextStyle(fontSize: 11)),
                      value: _guardianConsent,
                      activeColor: AppColors.primaryTeal,
                      onChanged: (val) => setState(() => _guardianConsent = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Gate 2: Child Assent
              SaharaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.child_care_rounded, color: AppColors.accentCoral, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Gate 2: Child Assent (Simple Language)',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accentCoral.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Child Script (Read aloud to child in Hindi/English):',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accentCoral),
                          ),
                          SizedBox(height: 6),
                          Text(
                            '"हम आपसे कुछ सवाल पूछना चाहते हैं ताकि जान सकें कि आप कैसा महसूस कर रहे हैं। यहाँ कोई गलत या सही जवाब नहीं है। अगर आपको किसी सवाल का जवाब नहीं देना, तो आप मना कर सकते हैं या कभी भी रुक सकते हैं।"',
                            style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.textPrimary, height: 1.3),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '"We want to ask you a few questions to see how you are feeling inside. There are no right or wrong answers. You can skip any question or stop whenever you want."',
                            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.textMuted, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Child Agreed & Given Voluntary Assent',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Child understands participation is voluntary without penalty', style: TextStyle(fontSize: 11)),
                      value: _childAssent,
                      activeColor: AppColors.accentCoral,
                      onChanged: (val) => setState(() => _childAssent = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Voluntary Understanding Check
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _understandsVoluntary,
                activeColor: AppColors.primaryTeal,
                title: const Text(
                  'I certify that this screening is conducted voluntarily in a quiet, safe, and trauma-informed shelter environment.',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
                onChanged: (val) => setState(() => _understandsVoluntary = val ?? false),
              ),
              const SizedBox(height: 16),

              // Unlock and Proceed Button
              SaharaButton(
                text: _canProceed ? 'Unlock & Start Mental Health Screening' : 'Requires Dual-Gate Consent to Unlock',
                icon: Icons.psychology_rounded,
                isLoading: _isSaving,
                onPressed: _canProceed ? _handleConfirmAndProceed : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
