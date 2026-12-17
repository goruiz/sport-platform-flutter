import 'package:get_it/get_it.dart';
import 'package:sport_platform/core/routes/app_navigator.dart';
import 'package:sport_platform/core/services/session_expired_listener.dart';
import 'package:sport_platform/core/services/session_service.dart';
import 'package:sport_platform/core/theme/theme_preference_notifier.dart';
import 'package:sport_platform/core/routes/app_pages.dart';
import 'package:sport_platform/modules/admin/billing/data/providers/plan_access_notifier.dart';
import 'package:sport_platform/modules/courts/data/datasource/court_availability_service.dart';
import 'package:sport_platform/modules/courts/data/datasource/courts_service.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/datasource/league_matches_service.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/datasource/league_service.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/datasource/league_teams_event_service.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/datasource/standings_service.dart';
import 'package:sport_platform/modules/teams/data/datasource/teams_service.dart';
import 'package:sport_platform/modules/events/event_types/leagues/domain/repositories/i_league_matches_repository.dart';
import 'package:sport_platform/modules/events/event_types/leagues/domain/repositories/i_league_teams_repository.dart';
import 'package:sport_platform/modules/events/shared/data/datasource/championship_service.dart';
import 'package:sport_platform/modules/events/shared/data/datasource/events_catalog_service.dart';
import 'package:sport_platform/modules/events/shared/data/datasource/team_events_service.dart';
import 'package:sport_platform/modules/events/shared/data/providers/events_notifier.dart';
import 'package:sport_platform/modules/matches/data/datasource/match_attendance_service.dart';
import 'package:sport_platform/modules/matches/data/datasource/match_disputes_service.dart';
import 'package:sport_platform/modules/matches/data/datasource/match_events_service.dart';
import 'package:sport_platform/modules/matches/data/datasource/matches_service.dart';
import 'package:sport_platform/modules/events/shared/data/datasource/events_search_service.dart';
import 'package:sport_platform/modules/players/data/datasource/join_team_service.dart';
import 'package:sport_platform/modules/players/data/datasource/team_invitations_service.dart';
import 'package:sport_platform/modules/users/data/datasource/account_service.dart';
import 'package:sport_platform/modules/users/data/datasource/player_photo_service.dart';
import 'package:sport_platform/modules/users/data/providers/account_capabilities_notifier.dart';
import 'package:sport_platform/modules/users/presentation/providers/email_verification_notifier.dart';
import 'package:sport_platform/modules/players/presentation/providers/invitations_notifier.dart';
import 'package:sport_platform/modules/rankings/data/datasource/player_stats_service.dart';
import 'package:sport_platform/modules/sport_complexes/data/datasource/sport_complexes_service.dart';
import 'package:sport_platform/modules/teams/data/providers/active_team_notifier.dart';
import 'package:sport_platform/modules/users/data/datasource/user_profile_service.dart';
import 'package:sport_platform/modules/users/domain/repositories/i_user_profile_repository.dart';
import 'package:sport_platform/shared/services/session_expired_handler.dart';

final getIt = GetIt.instance;

const _leaguesNotifierName = 'leagues';

void setupServiceLocator() {
  // El aspecto elegido no depende de la sesión: sigue puesto al cerrarla, igual que el idioma.
  getIt.registerLazySingleton<ThemePreferenceNotifier>(() => ThemePreferenceNotifier());
  getIt.registerLazySingleton<SessionService>(
    () => SessionService(
      resetSessionScopedState: _resetSessionScopedServices,
      resetOrganizationScopedState: _resetOrganizationScopedServices,
    ),
  );
  getIt.registerLazySingleton<SessionExpiredListener>(
    () => SessionExpiredHandler(
      sessionService: getIt<SessionService>(),
      navigatorKey: AppNavigator.key,
      loginPageBuilder: AppPages.login,
    ),
  );

  getIt.registerLazySingleton<IUserProfileRepository>(() => UserProfileService());

  getIt.registerLazySingleton<ILeagueTeamsRepository>(() => LeagueTeamsEventService());
  getIt.registerLazySingleton<ILeagueMatchesRepository>(() => LeagueMatchesService());

  getIt.registerLazySingleton<StandingsService>(() => StandingsService());
  getIt.registerLazySingleton<TeamsService>(() => TeamsService());
  getIt.registerLazySingleton<PlayersService>(() => PlayersService());
  getIt.registerLazySingleton<CourtsService>(() => CourtsService());
  getIt.registerLazySingleton<CourtAvailabilityService>(() => CourtAvailabilityService());
  getIt.registerLazySingleton<SportComplexesService>(() => SportComplexesService());
  getIt.registerLazySingleton<EventsCatalogService>(() => EventsCatalogService());
  getIt.registerLazySingleton<ChampionshipService>(() => ChampionshipService());
  getIt.registerLazySingleton<MatchesService>(() => MatchesService());
  getIt.registerLazySingleton<MatchEventsService>(() => MatchEventsService());
  getIt.registerLazySingleton<MatchAttendanceService>(() => MatchAttendanceService());
  getIt.registerLazySingleton<MatchDisputesService>(() => MatchDisputesService());
  getIt.registerLazySingleton<PlayerStatsService>(() => PlayerStatsService());
  getIt.registerLazySingleton<TeamInvitationsService>(() => TeamInvitationsService());
  getIt.registerLazySingleton<InvitationsNotifier>(
    () => InvitationsNotifier(getIt<TeamInvitationsService>(), getIt<SessionService>()),
  );
  getIt.registerLazySingleton<ActiveTeamNotifier>(() => ActiveTeamNotifier());
  getIt.registerLazySingleton<AccountService>(() => AccountService());
  getIt.registerLazySingleton<PlayerPhotoService>(() => PlayerPhotoService());
  getIt.registerLazySingleton<EmailVerificationNotifier>(
    () => EmailVerificationNotifier(getIt<AccountService>()),
  );
  getIt.registerLazySingleton<AccountCapabilitiesNotifier>(
    () => AccountCapabilitiesNotifier(getIt<AccountService>()),
  );
  getIt.registerLazySingleton<PlanAccessNotifier>(() => PlanAccessNotifier());
  getIt.registerLazySingleton<JoinTeamService>(() => JoinTeamService());
  getIt.registerLazySingleton<EventsSearchService>(() => EventsSearchService());
  getIt.registerLazySingleton<TeamEventsService>(
    () => TeamEventsService(matchesService: getIt<MatchesService>()),
  );
  getIt.registerLazySingleton<EventsNotifier>(
    () => EventsNotifier(LeagueService()),
    instanceName: _leaguesNotifierName,
  );
}

/// Lo que el jugador ve depende de la organización de su cuenta: si cambia, lo que había en memoria ya no vale.
void _resetOrganizationScopedServices() {
  if (getIt.isRegistered<EventsNotifier>(instanceName: _leaguesNotifierName)) {
    getIt.resetLazySingleton<EventsNotifier>(instanceName: _leaguesNotifierName);
  }
}

/// Estado en memoria que pertenece al usuario de la sesión: no debe sobrevivir a ella
/// para que el siguiente usuario no vea datos del anterior.
void _resetSessionScopedServices() {
  _resetOrganizationScopedServices();
  if (getIt.isRegistered<InvitationsNotifier>()) {
    getIt.resetLazySingleton<InvitationsNotifier>();
  }
  // El equipo que veía el usuario que sale no le queda elegido al siguiente (tampoco lo guardado en el dispositivo).
  if (getIt.isRegistered<ActiveTeamNotifier>()) {
    getIt<ActiveTeamNotifier>().clear();
    getIt.resetLazySingleton<ActiveTeamNotifier>();
  }
  if (getIt.isRegistered<EmailVerificationNotifier>()) {
    getIt.resetLazySingleton<EmailVerificationNotifier>();
  }
  // Lo que el rol de la cuenta anterior le permitía no le toca al siguiente.
  if (getIt.isRegistered<AccountCapabilitiesNotifier>()) {
    getIt.resetLazySingleton<AccountCapabilitiesNotifier>();
  }
  // El plan de la organización anterior no le toca a la siguiente cuenta.
  if (getIt.isRegistered<PlanAccessNotifier>()) {
    getIt.resetLazySingleton<PlanAccessNotifier>();
  }
}
