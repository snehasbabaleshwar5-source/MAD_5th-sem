import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/support_request_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';
import '../../../shared/widgets/sahara_card.dart';
import '../../../shared/widgets/sahara_button.dart';
import '../../authentication/screens/profile_screen.dart';

class DonorDashboardScreen extends StatefulWidget {
  const DonorDashboardScreen({super.key});

  @override
  State<DonorDashboardScreen> createState() => _DonorDashboardScreenState();
}

class _DonorDashboardScreenState extends State<DonorDashboardScreen> {
  final FirestoreService _firestore = FirestoreService();
  final AuthService _auth = AuthService();
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Education',
    'Healthcare',
    'Food',
    'Clothing',
    'Emergency',
  ];

  @override
  void initState() {
    super.initState();
    _firestore.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    _firestore.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() {
    if (mounted) setState(() {});
  }

  void _openDonationDialog(SupportRequestModel request) {
    double selectedAmount = 1000.0;
    final customCtrl = TextEditingController(text: '1000');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.volunteer_activism_rounded, color: AppColors.primaryTeal),
              SizedBox(width: 8),
              Text('Simulated Contribution', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                request.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                'By ${request.organizationName}',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),

              // Educational Simulation Disclaimer
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.warningSubtle,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.warningAmber.withOpacity(0.4)),
                ),
                child: const Text(
                  'DEMO SIMULATION: This transaction is simulated for research evaluation. No real payment gateway charge will occur.',
                  style: TextStyle(fontSize: 10, color: Color(0xFF78350F), fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 14),

              const Text('Select Contribution Amount:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [500.0, 1000.0, 2500.0].map((amt) {
                  final isSel = selectedAmount == amt;
                  return ChoiceChip(
                    label: Text('₹${amt.toInt()}'),
                    selected: isSel,
                    selectedColor: AppColors.primaryTeal,
                    labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.navyDark, fontWeight: FontWeight.bold),
                    onSelected: (_) {
                      setDialogState(() {
                        selectedAmount = amt;
                        customCtrl.text = amt.toInt().toString();
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: customCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Custom Amount (₹)',
                  prefixText: '₹ ',
                ),
                onChanged: (val) {
                  final parsed = double.tryParse(val);
                  if (parsed != null && parsed > 0) {
                    setDialogState(() => selectedAmount = parsed);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final user = _auth.currentUser;
                await _firestore.processDonation(
                  donorId: user?.uid ?? 'user_donor_01',
                  donorName: user?.displayName ?? 'Vikram & Meera Foundation',
                  requestId: request.id,
                  amount: selectedAmount,
                );

                Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.greenSoft,
                    content: Text('Donation of ₹${selectedAmount.toInt()} successfully processed & recorded!'),
                  ),
                );
              },
              child: const Text('Confirm Donation (Simulated)'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final publicRequests = _firestore.getVerifiedPublicRequests(
      category: _selectedCategory == 'All' ? null : _selectedCategory,
    );
    final myDonations = _firestore.getDonationsForDonor(user?.uid ?? 'user_donor_01');
    final totalGiven = myDonations.fold<double>(0.0, (acc, d) => acc + d.amount);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('SAHARA Donor Hub', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('Transparent & Verified Social Impact', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            tooltip: 'Profile & Role Switcher',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Donor Impact Summary
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('My Impact Mobilization', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.primaryTeal, borderRadius: BorderRadius.circular(10)),
                      child: const Text('100% Verified Aid', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('₹${totalGiven.toInt()}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 4),
                Text('Contributed across ${myDonations.length} verified child recovery causes.', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Privacy Protection Marker
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: const [
                Icon(Icons.shield_rounded, size: 16, color: AppColors.primaryTeal),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Confidentiality Guard: Donors contribute to verified causes without exposing sensitive child medical files or identities.',
                    style: TextStyle(fontSize: 11, color: AppColors.navySlate),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Category Filter Chips
          const Text('Browse Verified Requests', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.navyDark)),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                final isSel = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSel,
                    selectedColor: AppColors.primaryTeal,
                    labelStyle: TextStyle(
                      color: isSel ? Colors.white : AppColors.navyDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Public Verified Requests List
          if (publicRequests.isEmpty) ...[
            SaharaCard(
              padding: const EdgeInsets.all(24),
              child: const Center(
                child: Text('No verified requests in this category currently.', style: TextStyle(color: AppColors.textMuted)),
              ),
            ),
          ] else ...[
            ...publicRequests.map((r) => _buildPublicRequestCard(r)).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildPublicRequestCard(SupportRequestModel req) {
    final pct = (req.progressPercent * 100).toInt();

    return SaharaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      req.category.toUpperCase(),
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: const [
                      Icon(Icons.verified_rounded, size: 14, color: AppColors.primaryTeal),
                      SizedBox(width: 4),
                      Text('Admin Verified', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryTeal)),
                    ],
                  ),
                ],
              ),
              if (req.isFullyFunded)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.greenSubtle, borderRadius: BorderRadius.circular(10)),
                  child: const Text('100% Funded 🎉', style: TextStyle(color: AppColors.greenDark, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 8),

          Text(
            req.title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.navyDark),
          ),
          const SizedBox(height: 4),

          Text(
            'Organized by ${req.organizationName}',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          Text(
            req.description,
            style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4),
          ),
          const SizedBox(height: 14),

          // Progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Raised: ₹${req.fundedAmount.toInt()} of ₹${req.requiredAmount.toInt()}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              Text('Remaining: ₹${req.remainingAmount.toInt()}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: req.progressPercent,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(
                req.isFullyFunded ? AppColors.greenSoft : AppColors.primaryTeal,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Action Button
          if (!req.isFullyFunded)
            SaharaButton(
              label: 'Contribute Support ➔',
              icon: Icons.volunteer_activism_rounded,
              onPressed: () => _openDonationDialog(req),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.greenSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text('Cause Successfully Funded & Dispatched ✨',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.greenDark)),
              ),
            ),
        ],
      ),
    );
  }
}
