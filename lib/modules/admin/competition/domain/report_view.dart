import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Las tres vistas de Reportes. Equipos y Usuarios se piden al servidor solo cuando se eligen.
enum ReportView {
  events(LocaleKeys.admin_competition_reports_view_events),
  teams(LocaleKeys.admin_competition_reports_view_teams),
  users(LocaleKeys.admin_competition_reports_view_users);

  const ReportView(this.label);

  final String label;
}
