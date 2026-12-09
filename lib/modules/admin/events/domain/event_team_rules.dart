import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_registration.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// El valor de `status` de un equipo que se apagó en la pantalla de equipos.
const String inactiveTeamStatus = 'INACTIVE';

/// Un equipo inactivo no recibe nada nuevo: no se inscribe en un evento (el backend también lo rechaza).
bool isTeamInactive(TeamModel team) => team.status?.trim().toUpperCase() == inactiveTeamStatus;

/// Las inscripciones por nombre de equipo; devuelve una copia para no reordenar el estado de donde vienen.
List<EventRegistration> sortRegistrationsByTeamName(List<EventRegistration> registrations) =>
    [...registrations]..sort((a, b) => foldForComparison(a.teamName).compareTo(foldForComparison(b.teamName)));

/// Los equipos que aún se pueden inscribir (activos y que no están en el evento) y cuyo nombre contiene [query], por nombre.
/// Los inactivos no se ofrecen: [countInactiveTeamsNotRegistered] dice cuántos quedan fuera.
List<TeamModel> listAvailableTeams(List<TeamModel> teams, List<EventRegistration> registrations, String query) {
  final registeredTeamIds = {for (final registration in registrations) registration.teamId};
  final available = [
    for (final team in teams)
      if (!registeredTeamIds.contains(team.id) && !isTeamInactive(team) && matchesSearch(query, [team.name])) team,
  ];
  available.sort((a, b) => foldForComparison(a.name).compareTo(foldForComparison(b.name)));
  return available;
}

/// Cuántos equipos inactivos no están en el evento: los que habría que reactivar para inscribirlos.
int countInactiveTeamsNotRegistered(List<TeamModel> teams, List<EventRegistration> registrations) {
  final registeredTeamIds = {for (final registration in registrations) registration.teamId};
  return teams.where((team) => isTeamInactive(team) && !registeredTeamIds.contains(team.id)).length;
}

/// Por qué la lista de equipos que se pueden agregar está vacía (o null si no lo está).
enum EventTeamEmptyReason { noTeamsExist, noSearchMatches, onlyInactiveLeft, allRegistered }

EventTeamEmptyReason? getAvailableTeamsEmptyReason(List<TeamModel> teams, List<EventRegistration> registrations, String query) {
  if (listAvailableTeams(teams, registrations, query).isNotEmpty) return null;
  if (teams.isEmpty) return EventTeamEmptyReason.noTeamsExist;
  if (listAvailableTeams(teams, registrations, '').isNotEmpty) return EventTeamEmptyReason.noSearchMatches;
  return countInactiveTeamsNotRegistered(teams, registrations) > 0 ? EventTeamEmptyReason.onlyInactiveLeft : EventTeamEmptyReason.allRegistered;
}
