import '../core/constants/app_constants.dart';

class SaharaUser {
  final String uid;
  final String email;
  final String displayName;
  final String role; // ngo, donor, admin, volunteer, professional
  final String? organizationName;
  final String? registrationNumber;
  final String verificationStatus; // verified, pending, rejected, not_applicable
  final String? licenseNumber; // For mental health professionals
  final List<String>? volunteerSkills; // For volunteers
  final String? phoneNumber;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  SaharaUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.organizationName,
    this.registrationNumber,
    this.verificationStatus = 'pending',
    this.licenseNumber,
    this.volunteerSkills,
    this.phoneNumber,
    required this.createdAt,
    this.lastLoginAt,
  });

  bool get isNgo => role == AppConstants.roleNgo;
  bool get isDonor => role == AppConstants.roleDonor;
  bool get isAdmin => role == AppConstants.roleAdmin;
  bool get isVolunteer => role == AppConstants.roleVolunteer;
  bool get isProfessional => role == AppConstants.roleProfessional;

  bool get isVerified => verificationStatus == 'verified';
  bool get isPendingVerification => verificationStatus == 'pending';

  factory SaharaUser.fromJson(Map<String, dynamic> json) {
    return SaharaUser(
      uid: json['uid'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String? ?? 'User',
      role: json['role'] as String? ?? AppConstants.roleDonor,
      organizationName: json['organizationName'] as String?,
      registrationNumber: json['registrationNumber'] as String?,
      verificationStatus: json['verificationStatus'] as String? ?? 'pending',
      licenseNumber: json['licenseNumber'] as String?,
      volunteerSkills: (json['volunteerSkills'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      phoneNumber: json['phoneNumber'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.tryParse(json['lastLoginAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'role': role,
      'organizationName': organizationName,
      'registrationNumber': registrationNumber,
      'verificationStatus': verificationStatus,
      'licenseNumber': licenseNumber,
      'volunteerSkills': volunteerSkills,
      'phoneNumber': phoneNumber,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
    };
  }

  SaharaUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? role,
    String? organizationName,
    String? registrationNumber,
    String? verificationStatus,
    String? licenseNumber,
    List<String>? volunteerSkills,
    String? phoneNumber,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return SaharaUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      organizationName: organizationName ?? this.organizationName,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      volunteerSkills: volunteerSkills ?? this.volunteerSkills,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}
