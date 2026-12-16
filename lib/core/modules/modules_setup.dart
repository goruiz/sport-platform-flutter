import 'package:sport_platform/core/modules/module_registry.dart';
import 'package:sport_platform/core/modules/module_urls.dart';
import 'package:sport_platform/core/routes/app_pages.dart';
import 'package:sport_platform/modules/admin/audit/presentation/pages/admin_audit_page.dart';
import 'package:sport_platform/modules/admin/billing/presentation/pages/billing_page.dart';
import 'package:sport_platform/modules/admin/billing/presentation/pages/my_plan_page.dart';
import 'package:sport_platform/modules/admin/categories/presentation/pages/categories_page.dart';
import 'package:sport_platform/modules/admin/competition/presentation/pages/admin_matches_page.dart';
import 'package:sport_platform/modules/admin/competition/presentation/pages/admin_rankings_page.dart';
import 'package:sport_platform/modules/admin/competition/presentation/pages/admin_reports_page.dart';
import 'package:sport_platform/modules/admin/disputes/presentation/pages/admin_disputes_page.dart';
import 'package:sport_platform/modules/admin/event_formats/presentation/pages/event_formats_page.dart';
import 'package:sport_platform/modules/admin/events/presentation/pages/admin_events_page.dart';
import 'package:sport_platform/modules/admin/holidays/presentation/pages/holidays_page.dart';
import 'package:sport_platform/modules/admin/home/presentation/pages/admin_dashboard_page.dart';
import 'package:sport_platform/modules/admin/menus/presentation/pages/menus_page.dart';
import 'package:sport_platform/modules/admin/organizations/presentation/pages/organizations_page.dart';
import 'package:sport_platform/modules/admin/roles/presentation/pages/roles_page.dart';
import 'package:sport_platform/modules/admin/role_menus/presentation/pages/role_menus_page.dart';
import 'package:sport_platform/modules/admin/settings/presentation/pages/settings_page.dart';
import 'package:sport_platform/modules/admin/sport_complexes/presentation/pages/sport_complexes_page.dart'
    as admin_sport_complexes;
import 'package:sport_platform/modules/admin/teams/presentation/pages/teams_page.dart'
    as admin_teams;
import 'package:sport_platform/modules/admin/users/presentation/pages/admin_users_page.dart';
import 'package:sport_platform/modules/auth/presentation/pages/login_page.dart';
import 'package:sport_platform/modules/events/presentation/pages/events_page.dart';
import 'package:sport_platform/modules/home/presentation/pages/home_page.dart';
import 'package:sport_platform/modules/events/event_types/leagues/presentation/pages/leagues_page.dart';
import 'package:sport_platform/modules/matches/presentation/pages/matches_page.dart';
import 'package:sport_platform/modules/sport_complexes/presentation/pages/sport_complexes_page.dart';
import 'package:sport_platform/modules/teams/presentation/pages/teams_page.dart';
import 'package:sport_platform/modules/users/presentation/pages/complete_profile_page.dart';
import 'package:sport_platform/modules/users/presentation/pages/profile_page.dart';

/// Registers every application module in one place.
/// To add a new module: import its page and add one ModuleRegistry.register() line.
/// The URL must match the value stored in the menu.url column in the database.
void registerModules() {
  // Las pantallas a las que otros módulos navegan sin importarse entre sí (ver AppPages).
  AppPages.register(
    login: () => const LoginPage(),
    home: () => const HomePage(),
    completeProfile: ({required editing}) =>
        CompleteProfilePage(editing: editing),
  );

  ModuleRegistry.register(ModuleUrls.teams, (item) => TeamsPage(item: item));
  ModuleRegistry.register(ModuleUrls.events, (item) => EventsPage(item: item));
  ModuleRegistry.register(
    ModuleUrls.matches,
    (item) => MatchesPage(item: item),
  );
  ModuleRegistry.register(
    ModuleUrls.sportComplexes,
    (item) => SportComplexesPage(item: item),
  );
  // Las canchas ya no son una pantalla aparte: se ven dentro de su complejo. La URL sigue registrada por si el menú de la
  // cuenta aún trae «Canchas» (antes de aplicar la migración que la oculta).
  ModuleRegistry.register(
    ModuleUrls.courts,
    (item) => SportComplexesPage(item: item),
  );
  ModuleRegistry.register(
    ModuleUrls.profile,
    (item) => ProfilePage(item: item),
  );
  ModuleRegistry.register(
    ModuleUrls.leagues,
    (item) => LeaguesPage(item: item),
  );

  // El backend entrega estas opciones de menú solo a las cuentas que pueden gestionarlas.
  ModuleRegistry.registerAdmin(
    ModuleUrls.dashboard,
    (_) => const AdminDashboardPage(),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.users,
    (item) => AdminUsersPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.events,
    (item) => AdminEventsPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.matches,
    (item) => AdminMatchesPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.rankings,
    (item) => AdminRankingsPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.reports,
    (item) => AdminReportsPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.audit,
    (item) => AdminAuditPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.categories,
    (item) => CategoriesPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.eventFormats,
    (item) => EventFormatsPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.holidays,
    (item) => HolidaysPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.settings,
    (item) => SettingsPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.disputes,
    (item) => AdminDisputesPage(item: item),
  );
  ModuleRegistry.registerPlatformOwner(
    ModuleUrls.organizations,
    (item) => OrganizationsPage(item: item),
  );
  ModuleRegistry.registerPlatformOwner(
    ModuleUrls.roles,
    (item) => AdminRolesPage(item: item),
  );
  ModuleRegistry.registerPlatformOwner(
    ModuleUrls.menus,
    (item) => MenusPage(item: item),
  );
  ModuleRegistry.registerPlatformOwner(
    ModuleUrls.billing,
    (item) => BillingPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.myPlan,
    (item) => MyPlanPage(item: item),
  );
  ModuleRegistry.registerPlatformOwner(
    ModuleUrls.roleMenus,
    (item) => RoleMenusPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.teams,
    (item) => admin_teams.TeamsPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.sportComplexes,
    (item) => admin_sport_complexes.SportComplexesPage(item: item),
  );
  ModuleRegistry.registerAdmin(
    ModuleUrls.courts,
    (item) => admin_sport_complexes.SportComplexesPage(item: item),
  );
}
