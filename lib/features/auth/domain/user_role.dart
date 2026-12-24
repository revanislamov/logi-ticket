import '../../../l10n/app_localizations.dart';

/// Rollar. Adlar Firestore-dakı `role` dəyəri ilə eynidir.
enum UserRole {
  director,
  itLead,
  techLead,
  it,
  technician,
  sales;

  String label(AppLocalizations l) => switch (this) {
    director => l.roleDirector,
    itLead => l.roleItLead,
    techLead => l.roleTechLead,
    it => l.roleIt,
    technician => l.roleTechnician,
    sales => l.roleSales,
  };
}
