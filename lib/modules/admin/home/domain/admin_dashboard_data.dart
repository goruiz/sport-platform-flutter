import 'package:sport_platform/modules/admin/audit/data/models/audit_entry_model.dart';
import 'package:sport_platform/modules/admin/holidays/data/models/holiday_model.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';
import 'package:sport_platform/modules/admin/settings/data/models/settings_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_court_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_counts_model.dart';
import 'package:sport_platform/modules/admin/competition/data/models/competition_event.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// Recursos usados por el panel. Eventos, equipos y partidos son esenciales; los demás adornan el resumen.
class AdminDashboardData {
  final List<CompetitionEvent> events;
  final List<TeamModel> teams;
  final List<MatchModel> matches;
  final List<HolidayModel>? holidays;
  final List<ComplexCourtModel>? courts;
  final SettingsModel? settings;
  final PageResult<AuditEntryModel>? audit;
  final UserCountsModel? users;

  const AdminDashboardData({
    required this.events,
    required this.teams,
    required this.matches,
    this.holidays,
    this.courts,
    this.settings,
    this.audit,
    this.users,
  });
}
