class AppConstants {
  static const String appName = 'SAHARA';
  static const String appFullName = 'Smart Assistance for Holistic Aid, Recovery and Advancement';
  static const String appTagline = 'Every Child Deserves a Better Tomorrow.';

  // User Roles
  static const String roleNgo = 'ngo';
  static const String roleDonor = 'donor';
  static const String roleAdmin = 'admin';
  static const String roleVolunteer = 'volunteer';
  static const String roleProfessional = 'professional';

  static const List<String> allRoles = [
    roleNgo,
    roleDonor,
    roleAdmin,
    roleVolunteer,
    roleProfessional,
  ];

  static String getRoleLabel(String role) {
    switch (role) {
      case roleNgo:
        return 'NGO / Orphanage';
      case roleDonor:
        return 'Donor / Contributor';
      case roleAdmin:
        return 'Platform Administrator';
      case roleVolunteer:
        return 'Community Volunteer';
      case roleProfessional:
        return 'Mental Health Professional';
      default:
        return 'User';
    }
  }

  // Emergency Hotlines
  static const String childlineIndia = '1098';
  static const String teleManas = '14416';
  static const String kiranHelpline = '1800-599-0019';

  // Legal & Ethical Disclaimers
  static const String legalDisclaimer =
      'Statutory Protection (Section 74, Juvenile Justice Act 2015 & POCSO): '
      'Strict pseudonymization is enforced. Real names and identifying biometric details of children are never published or exposed.';

  static const String clinicalDisclaimer =
      'Clinical Notice: Mental health screening is an experimental triage and prioritization support tool, '
      'NOT a psychiatric or medical diagnosis. Screenings must be evaluated by licensed mental health professionals.';
}
