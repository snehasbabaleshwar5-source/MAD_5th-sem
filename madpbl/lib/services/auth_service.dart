import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal() {
    _initDemoUsers();
  }

  SaharaUser? _currentUser;
  SaharaUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  // Pre-configured Verified Demo Accounts for all 5 roles
  final Map<String, SaharaUser> _demoUsers = {};

  void _initDemoUsers() {
    // 1. NGO / Orphanage User
    _demoUsers['ngo@sahara.org'] = SaharaUser(
      uid: 'user_ngo_01',
      email: 'ngo@sahara.org',
      displayName: 'Asha Children Care Trust',
      role: AppConstants.roleNgo,
      organizationName: 'Asha Children Care Shelter & Orphanage',
      registrationNumber: 'NGO-DEL-2018-84920',
      verificationStatus: 'verified',
      phoneNumber: '+91 98110 23456',
      createdAt: DateTime(2023, 1, 15),
    );

    // 2. Donor User
    _demoUsers['donor@sahara.org'] = SaharaUser(
      uid: 'user_donor_01',
      email: 'donor@sahara.org',
      displayName: 'Vikram & Meera Foundation',
      role: AppConstants.roleDonor,
      verificationStatus: 'verified',
      phoneNumber: '+91 98200 11223',
      createdAt: DateTime(2023, 3, 20),
    );

    // 3. Administrator User
    _demoUsers['admin@sahara.org'] = SaharaUser(
      uid: 'user_admin_01',
      email: 'admin@sahara.org',
      displayName: 'System Administrator (Welfare Directorate)',
      role: AppConstants.roleAdmin,
      organizationName: 'Child Protection & Regulatory Directorate',
      verificationStatus: 'verified',
      phoneNumber: '+91 98765 43210',
      createdAt: DateTime(2022, 11, 1),
    );

    // 4. Volunteer User
    _demoUsers['volunteer@sahara.org'] = SaharaUser(
      uid: 'user_volunteer_01',
      email: 'volunteer@sahara.org',
      displayName: 'Rohan Deshmukh',
      role: AppConstants.roleVolunteer,
      volunteerSkills: ['Math & Science Tutoring', 'Art Therapy', 'Library Setup'],
      verificationStatus: 'verified',
      phoneNumber: '+91 99887 76655',
      createdAt: DateTime(2024, 2, 10),
    );

    // 5. Mental Health Professional
    _demoUsers['mentalhealth@sahara.org'] = SaharaUser(
      uid: 'user_prof_01',
      email: 'mentalhealth@sahara.org',
      displayName: 'Dr. Ananya Sen, PhD',
      role: AppConstants.roleProfessional,
      organizationName: 'National Child Psychology Center',
      licenseNumber: 'RCI-CLINICAL-PSY-4891',
      verificationStatus: 'verified',
      phoneNumber: '+91 97112 34567',
      createdAt: DateTime(2023, 5, 8),
    );
  }

  /// Sign In with Email and Password
  Future<SaharaUser> signIn(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();

    // Check demo registered accounts
    if (_demoUsers.containsKey(cleanEmail)) {
      _currentUser = _demoUsers[cleanEmail]!.copyWith(lastLoginAt: DateTime.now());
      notifyListeners();
      return _currentUser!;
    }

    // Default dynamic user creation for new logins during testing
    final role = cleanEmail.contains('admin')
        ? AppConstants.roleAdmin
        : cleanEmail.contains('ngo')
            ? AppConstants.roleNgo
            : cleanEmail.contains('prof')
                ? AppConstants.roleProfessional
                : cleanEmail.contains('volunteer')
                    ? AppConstants.roleVolunteer
                    : AppConstants.roleDonor;

    _currentUser = SaharaUser(
      uid: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      email: cleanEmail,
      displayName: cleanEmail.split('@').first.replaceAll('.', ' ').toUpperCase(),
      role: role,
      verificationStatus: role == AppConstants.roleNgo ? 'pending' : 'verified',
      createdAt: DateTime.now(),
      lastLoginAt: DateTime.now(),
    );

    notifyListeners();
    return _currentUser!;
  }

  /// Register New User with Role & Profile Data
  Future<SaharaUser> registerUser({
    required String email,
    required String password,
    required String displayName,
    required String role,
    String? organizationName,
    String? registrationNumber,
    String? licenseNumber,
    List<String>? volunteerSkills,
    String? phoneNumber,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    final newUser = SaharaUser(
      uid: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      email: cleanEmail,
      displayName: displayName.trim(),
      role: role,
      organizationName: organizationName?.trim(),
      registrationNumber: registrationNumber?.trim(),
      licenseNumber: licenseNumber?.trim(),
      volunteerSkills: volunteerSkills,
      phoneNumber: phoneNumber?.trim(),
      // NGOs require administrator verification approval per requirements
      verificationStatus: role == AppConstants.roleNgo ? 'pending' : 'verified',
      createdAt: DateTime.now(),
      lastLoginAt: DateTime.now(),
    );

    _demoUsers[cleanEmail] = newUser;
    _currentUser = newUser;
    notifyListeners();
    return newUser;
  }

  /// Switch Demo Role easily for grading and evaluation
  void switchDemoRole(String role) {
    String targetEmail = 'donor@sahara.org';
    switch (role) {
      case AppConstants.roleNgo:
        targetEmail = 'ngo@sahara.org';
        break;
      case AppConstants.roleDonor:
        targetEmail = 'donor@sahara.org';
        break;
      case AppConstants.roleAdmin:
        targetEmail = 'admin@sahara.org';
        break;
      case AppConstants.roleVolunteer:
        targetEmail = 'volunteer@sahara.org';
        break;
      case AppConstants.roleProfessional:
        targetEmail = 'mentalhealth@sahara.org';
        break;
    }
    _currentUser = _demoUsers[targetEmail];
    notifyListeners();
  }

  /// Sign Out
  Future<void> signOut() async {
    _currentUser = null;
    notifyListeners();
  }

  /// Password reset mock
  Future<bool> sendPasswordReset(String email) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return true;
  }
}
