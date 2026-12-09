import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/audit/data/datasource/audit_service.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_filters.dart';
import 'package:sport_platform/modules/admin/competition/data/datasource/competition_lists_service.dart';
import 'package:sport_platform/modules/admin/holidays/data/datasource/holidays_service.dart';
import 'package:sport_platform/modules/admin/home/domain/admin_dashboard_data.dart';
import 'package:sport_platform/modules/admin/settings/data/datasource/settings_service.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/datasource/complex_courts_service.dart';
import 'package:sport_platform/modules/admin/users/data/datasource/admin_users_service.dart';

/// Lee los mismos recursos administrables que componen el panel web. Los totales esenciales vienen de las listas que
/// ya usa Competición; fallos en los detalles secundarios no ocultan un resumen que sí se pudo cargar.
class AdminDashboardService {
  final CompetitionListsService _competition;
  final ComplexCourtsService _courts;
  final HolidaysService _holidays;
  final SettingsService _settings;
  final AuditService _audit;
  final AdminUsersService _users;

  AdminDashboardService({
    CompetitionListsService? competition,
    ComplexCourtsService? courts,
    HolidaysService? holidays,
    SettingsService? settings,
    AuditService? audit,
    AdminUsersService? users,
  })  : _competition = competition ?? CompetitionListsService(),
        _courts = courts ?? ComplexCourtsService(),
        _holidays = holidays ?? HolidaysService(),
        _settings = settings ?? SettingsService(),
        _audit = audit ?? AuditService(),
        _users = users ?? AdminUsersService();

  Future<AdminDashboardData> load() async {
    final (events, teams, matches) = await (_competition.getEvents(), _competition.getTeams(), _competition.getMatches()).wait;
    final (courts, holidays, settings, audit, users) = await (
      _optional('courts', _courts.getAll),
      _optional('holidays', _holidays.getAll),
      _optional('settings', _settings.get),
      _optional('audit', () => _audit.getPage(page: 0, size: 5, search: '', filters: AuditFilters.none)),
      _optional('users', () => _users.getCounts('')),
    ).wait;
    return AdminDashboardData(
      events: events,
      teams: teams,
      matches: matches,
      courts: courts,
      holidays: holidays,
      settings: settings,
      audit: audit,
      users: users,
    );
  }

  Future<T?> _optional<T>(String resource, Future<T> Function() read) async {
    try {
      return await read();
    } catch (error, stackTrace) {
      AppLogger.error('AdminDashboardService.$resource', error, stackTrace);
      return null;
    }
  }
}
