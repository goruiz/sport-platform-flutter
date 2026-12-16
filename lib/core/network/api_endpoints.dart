import '../config/app_config.dart';

class ApiEndpoints {
  static String get baseUrl => AppConfig.baseUrl;

  // Auth
  static const String login = '/users/auth/login';
  static const String register = '/users/auth/register';
  static const String forgotPassword = '/users/auth/forgot-password';
  static const String resetPassword = '/users/auth/reset-password';
  static const String logout = '/users/auth/logout';
  static const String refreshToken = '/users/auth/refresh';
  static const String updateProfile = '/users/auth/update-profile';
  static const String changePassword = '/users/auth/change-password';
  static const String deleteAccount = '/users/auth/delete-account';
  static const String currentAccount = '/users/auth/me';
  static const String verifyEmail = '/users/auth/verify-email';
  static const String resendEmailVerification = '/users/auth/resend-verification';

  // Users
  static const String users = '/users';
  static String userById(String id) => '/users/$id';

  // Categories and organizations (gestión del administrador)
  static const String categories = '/categories';
  static String categoryById(String id) => '/categories/$id';
  static const String organizations = '/organizations';

  // Planes y pagos de los organizadores («Mi plan») y del propietario («Pagos y planes»)
  static const String billingMe = '/billing/me';
  static const String billingMyPayments = '/billing/me/payments';
  static const String billingPlans = '/billing/plans';
  static String billingPlan(String planCode) => '/billing/plans/$planCode';
  static const String billingOrganizations = '/billing/organizations';
  static const String billingPayments = '/billing/payments';
  static String billingAccessOverride(String organizationId) => '/billing/organizations/$organizationId/access-override';
  static String billingManualPayments(String organizationId) => '/billing/organizations/$organizationId/manual-payments';
  static String billingCoverageAdjustments(String organizationId) => '/billing/organizations/$organizationId/coverage-adjustments';

  // Teams
  static const String teams = '/teams';
  static String teamById(String id) => '/teams/$id';

  // Players
  static const String playersMe = '/players/me';
  static const String playersMePhoto = '/players/me/photo';
  static const String playersMeStats = '/players/me/stats';
  static const String playersAuthRegister = '/players/auth/register';
  static const String playersJoinByCode = '/players/join-by-code';
  /// Invita a alguien por su correo al equipo: si ya tiene cuenta le llega una invitación, y si no, el enlace para registrarse.
  /// El backend no dice cuál de las dos cosas pasó.
  static const String playersInviteRegister = '/players/invite-register';
  static String playersByTeam(String teamId) => '/players/by-team/$teamId';
  // Un jugador puede jugar en varios equipos (uno por organización): [teamId] dice de cuál sale.
  static String playerRemoveFromTeam(String id, {String? teamId}) =>
      '/players/$id/remove-from-team${teamId == null ? '' : '?teamId=$teamId'}';

  // Events
  static const String events = '/events';
  static const String eventsSearch = '/events/search';
  static String eventById(String id) => '/events/$id';
  static String eventsByType(String typeId) => '/events/by-event-type/$typeId';
  static String eventsByTypeAndUser(String typeId, String userId) =>
      '/events/by-event-type/$typeId/by-user/$userId';

  // Matches
  static String matchesByEvent(String eventId) => '/matches/by-event/$eventId';
  static const String matchesMine = '/matches/mine';
  static String matchesByCourt(String courtId) => '/matches/by-court/$courtId';
  static String matchAttendance(String matchId) => '/matches/$matchId/attendance';
  // Avisos de un problema con el resultado (disputas): los abre y ve el dirigente de equipo, los responde el organizador
  static String matchDisputes(String matchId) => '/matches/$matchId/disputes';

  // Match events (goals, assists, cards and fouls of a match): the app only reads them
  static String matchEventsByMatch(String matchId) =>
      '/match-events/by-match/$matchId';

  // Team invitations (answered by the invited person)
  static const String teamInvitationsMine = '/team-invitations/mine';
  static String teamInvitationAccept(String id) =>
      '/team-invitations/$id/accept';
  static String teamInvitationDecline(String id) =>
      '/team-invitations/$id/decline';

  // Teams-events
  static String teamsEventsByEvent(String eventId) =>
      '/teams-events/by-event/$eventId';
  static String teamsEventsById(String id) => '/teams-events/$id';

  // Courts
  static const String courts = '/courts';
  static String courtAvailability(String courtId) =>
      '/courts/$courtId/availability';

  // Sport Complexes
  static const String sportComplexes = '/sport-complexes';

  // Menu
  static const String menuForCurrentUser = '/menu/for-current-user';

  // Rankings
  static const String rankings = '/rankings';

  // Reports
  static const String reports = '/reports';

  // Leagues
  static const String leagues = '/ligas';
  static String leagueById(String id) => '/ligas/$id';

  // Standings
  static const String standings = '/events';
  static String standingsByEvent(String eventId) =>
      '/events/$eventId/standings';

  // Championship (phases, tables and knockout bracket according to the event's format)
  static String championshipByEvent(String eventId) =>
      '/events/$eventId/championship';

  // Campeonato y calendario automático de un evento (acciones del administrador)
  static String championshipNext(String eventId) => '/events/$eventId/championship/next';
  static String championshipDrawGroups(String eventId) => '/events/$eventId/championship/groups/draw';
  static String championshipAdvancingTeam(String eventId, String matchId) =>
      '/events/$eventId/championship/matches/$matchId/advancing-team';
  static String scheduleConfigByEvent(String eventId) => '/events/$eventId/schedule-config';
  static String scheduleGenerateByEvent(String eventId) => '/events/$eventId/schedule-config/generate';

  // Scorers, assists and cards of an event
  static String playerStatsByEvent(String eventId) =>
      '/events/$eventId/player-stats';

  // Roles, permissions and menu management (solo el propietario de la plataforma)
  static const String roles = '/roles';
  static String roleById(String id) => '/roles/$id';
  static const String permissions = '/permissions';
  static String permissionById(String id) => '/permissions/$id';
  static const String menuTree = '/menu';
  static String menuById(String id) => '/menu/$id';
  static const String menuReorder = '/menu/reorder';
  static const String rolesMenu = '/roles-menu';
  static String rolesMenuByRole(String roleId) => '/roles-menu/by-role/$roleId';

  // Gestión de equipos y jugadores (administrador)
  static String teamJoinCode(String teamId) => '/teams/$teamId/join-code';
  static String teamStats(String teamId) => '/teams/$teamId/stats';
  static String teamMatchesHistory(String teamId) => '/teams/$teamId/matches';
  static String teamPlayerStats(String teamId) => '/teams/$teamId/player-stats';
  static const String playersSearch = '/players/search';
  static const String playersInvite = '/players/invite';
  static String playerStatus(String id) => '/players/$id/status';
  static String playerCaptain(String id) => '/players/$id/captain';
  static String playerTeamAdmin(String id) => '/players/$id/team-admin';

  // Gestión de cuentas (pestañas de /users, suspensión, roles de cada cuenta y estadísticas del jugador)
  static const String usersCounts = '/users/counts';
  /// La lista paginada de una pestaña de usuarios (el último tramo de la ruta es el `apiPath` de la sección).
  static String usersBySection(String section) => '/users/$section';
  /// Cuántas cuentas de una pestaña tiene cada organización (solo el propietario); `admins` o `regular`.
  static String usersOrganizationCounts(String section) => '/users/$section/organization-counts';
  static String userSuspension(String id) => '/users/$id/suspension';
  static const String usersRoles = '/users-roles';
  static String usersRolesByUser(String userId) => '/users-roles/by-user/$userId';
  static String userRoleAssignmentById(String id) => '/users-roles/$id';
  static String playerTotals(String id) => '/players/$id/stats';

  // Catálogos del administrador: formatos de evento, descansos/feriados y organizaciones
  static const String eventFormats = '/event-formats';
  static String eventFormatById(String id) => '/event-formats/$id';
  static const String holidays = '/holidays';
  static String holidayById(String id) => '/holidays/$id';
  static String organizationById(String id) => '/organizations/$id';

  // Auditoría, configuración de los partidos y disputas (gestión del administrador)
  static const String audit = '/audit';
  static const String settings = '/settings';
  static const String adminDisputes = '/disputes';
  static const String adminDisputeCounts = '/disputes/counts';
  static String adminDisputeResolve(String id) => '/disputes/$id/resolve';
  static String eventMatchRules(String eventId) => '/events/$eventId/match-rules';

  // Gestión de eventos (administrador): lo que el avance de cada evento lee de todos a la vez y las inscripciones
  static const String matchesOfAllEvents = '/matches';
  static const String teamsEventsRegistrations = '/teams-events';

  // Partidos de un evento y sus eventos (goles, tarjetas, cambios): el administrador los crea, cambia y borra
  static const String matches = '/matches';
  static String matchById(String id) => '/matches/$id';
  static String matchPostpone(String id) => '/matches/$id/postpone';
  static String matchSuspend(String id) => '/matches/$id/suspend';
  static String matchReschedule(String id) => '/matches/$id/reschedule';
  static const String matchEvents = '/match-events';
  static String matchEventById(String id) => '/match-events/$id';

  // Complejos y canchas (gestión del administrador)
  static String sportComplexById(String id) => '/sport-complexes/$id';
  static String courtById(String id) => '/courts/$id';

  // Reportes de solo lectura del administrador (una línea por equipo y totales de cuentas)
  static const String teamsReport = '/teams/stats';
  static const String usersReport = '/users/report';
}
