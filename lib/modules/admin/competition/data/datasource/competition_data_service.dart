import 'package:sport_platform/modules/admin/competition/data/datasource/competition_lists_service.dart';
import 'package:sport_platform/modules/admin/competition/data/models/competition_data.dart';
import 'package:sport_platform/modules/admin/competition/data/models/team_registration.dart';
import 'package:sport_platform/modules/admin/shared/data/organization_names_service.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// Lee lo que muestran Partidos, Rankings y Reportes. Los eventos siempre se leen y, si fallan, falla todo. Los equipos,
/// inscripciones y partidos solo se leen cuando la pantalla los cuenta. Los nombres de las organizaciones solo rotulan las
/// secciones del propietario: si no llegan, quedan sin nombre en vez de romper la pantalla.
class CompetitionDataService {
  final CompetitionListsService _lists;
  final OrganizationNamesService _organizations;

  CompetitionDataService({CompetitionListsService? lists, OrganizationNamesService? organizations})
      : _lists = lists ?? CompetitionListsService(),
        _organizations = organizations ?? OrganizationNamesService();

  Future<CompetitionData> load({required bool withActivity, required bool withOrganizations}) async {
    final (events, teams, registrations, matches, names) = await (
      _lists.getEvents(),
      withActivity ? _lists.getTeams() : Future.value(const <TeamModel>[]),
      withActivity ? _lists.getRegistrations() : Future.value(const <TeamRegistration>[]),
      withActivity ? _lists.getMatches() : Future.value(const <MatchModel>[]),
      withOrganizations ? _organizations.getNamesById() : Future.value(const <String, String>{}),
    ).wait;
    return CompetitionData(events: events, teams: teams, registrations: registrations, matches: matches, organizationNames: names);
  }
}
