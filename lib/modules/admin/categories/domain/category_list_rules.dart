import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/categories/data/models/category_model.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// Las categorías que coinciden con [query] (nombre y descripción, sin importar tildes ni mayúsculas), ordenadas por nombre.
/// Siempre devuelve una lista nueva: ordenar no toca la original.
List<CategoryModel> filterCategories(List<CategoryModel> categories, String query) {
  final matching = categories.where((category) => matchesSearch(query, [category.name, category.description])).toList();
  matching.sort((a, b) => foldForComparison(a.name).compareTo(foldForComparison(b.name)));
  return matching;
}

/// Cuántos equipos juegan en cada categoría, por id de categoría. Un equipo sin categoría no cuenta en ninguna.
Map<String, int> countTeamsByCategory(List<TeamModel> teams) {
  final counts = <String, int>{};
  for (final team in teams) {
    final categoryId = team.categoryId;
    if (categoryId != null) counts[categoryId] = (counts[categoryId] ?? 0) + 1;
  }
  return counts;
}

/// Los equipos de una categoría: los activos primero y luego por nombre.
List<TeamModel> teamsOfCategory(List<TeamModel> teams, String categoryId) {
  final ofCategory = teams.where((team) => team.categoryId == categoryId).toList();
  ofCategory.sort((a, b) {
    final byStatus = _inactiveRank(a).compareTo(_inactiveRank(b));
    return byStatus != 0 ? byStatus : foldForComparison(a.name).compareTo(foldForComparison(b.name));
  });
  return ofCategory;
}

int _inactiveRank(TeamModel team) => team.status == 'INACTIVE' ? 1 : 0;
