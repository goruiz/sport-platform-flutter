import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_status.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// Un equipo inactivo no recibe nada nuevo: ni inscripciones, ni invitaciones, ni código, ni jugadores (el backend lo rechaza
/// con `TEAM_INACTIVE`). Lo que ya tiene se queda como está.
bool isTeamInactive(TeamModel team) => TeamStatus.parse(team.status) == TeamStatus.inactive;

/// Los equipos que dejan la búsqueda (nombre y categoría, sin importar tildes ni mayúsculas) y los filtros de estado y
/// categoría, ordenados por nombre. Siempre devuelve una lista nueva: ordenar no toca la original.
List<TeamModel> filterTeams(
  List<TeamModel> teams, {
  String query = '',
  TeamStatus? status,
  String? categoryId,
  Map<String, String> categoryNames = const {},
}) {
  final matching = teams.where((team) {
    final categoryName = team.categoryId == null ? null : categoryNames[team.categoryId];
    if (!matchesSearch(query, [team.name, categoryName])) return false;
    if (status != null && TeamStatus.parse(team.status) != status) return false;
    return categoryId == null || team.categoryId == categoryId;
  }).toList();
  matching.sort((a, b) => foldForComparison(a.name).compareTo(foldForComparison(b.name)));
  return matching;
}
