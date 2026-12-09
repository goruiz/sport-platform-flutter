import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/categories/data/datasource/categories_service.dart';
import 'package:sport_platform/modules/admin/categories/data/datasource/category_teams_service.dart';
import 'package:sport_platform/modules/admin/categories/data/models/category_model.dart';
import 'package:sport_platform/modules/admin/categories/domain/category_list_rules.dart';
import 'package:sport_platform/modules/admin/shared/data/organization_names_service.dart';
import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// El estado de la pantalla de categorías: la lista, la búsqueda y las acciones de crear, editar y borrar. Se crea en el
/// `State` de la página (no vive en GetIt: nada de esto sobrevive a la pantalla).
class CategoriesNotifier extends ChangeNotifier {
  final CategoriesService _categories;
  final CategoryTeamsService _teams;
  final OrganizationNamesService _organizations;

  CategoriesNotifier({CategoriesService? categories, CategoryTeamsService? teams, OrganizationNamesService? organizations})
      : _categories = categories ?? CategoriesService(),
        _teams = teams ?? CategoryTeamsService(),
        _organizations = organizations ?? OrganizationNamesService();

  List<CategoryModel> _items = const [];
  List<TeamModel> _teamsOfAll = const [];
  Map<String, String> _organizationNames = const {};
  String _query = '';
  bool _isLoading = true;
  String? _errorKey;

  bool get isLoading => _isLoading;

  /// La clave del texto de por qué falló la lectura; null si no falló.
  String? get errorKey => _errorKey;
  String get query => _query;
  bool get hasAnyCategory => _items.isNotEmpty;
  List<TeamModel> get allTeams => _teamsOfAll;

  /// Las categorías que deja la búsqueda, separadas por administrador (para el propietario; un administrador de
  /// organización recibe del backend solo lo suyo y queda un único grupo).
  List<OrganizationGroup<CategoryModel>> get groups => groupByOrganization(
        items: filterCategories(_items, _query),
        organizationIdOf: (category) => category.organizationId,
        organizationNames: _organizationNames,
      );

  Map<String, int> get teamCounts => countTeamsByCategory(_teamsOfAll);

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      // Los equipos y los nombres solo decoran la lista: si fallan, la pantalla sigue sin ellos.
      final results = await Future.wait([_categories.getAll(), _readTeams(), _organizations.getNamesById()]);
      _items = results[0] as List<CategoryModel>;
      _teamsOfAll = results[1] as List<TeamModel>;
      _organizationNames = results[2] as Map<String, String>;
    } catch (error, stackTrace) {
      AppLogger.error('CategoriesNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_common_load_error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<TeamModel>> _readTeams() async {
    try {
      return await _teams.getAllTeams();
    } catch (error) {
      AppLogger.warning('CategoriesNotifier._readTeams', error);
      return const [];
    }
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  /// Crea la categoría y la agrega a la lista sin volver a leerla. Lanza el error de la petición para que la hoja lo explique.
  Future<CategoryModel> create(Map<String, dynamic> request) async {
    final created = await _categories.create(request);
    _items = [..._items, created];
    notifyListeners();
    return created;
  }

  Future<CategoryModel> update(String id, Map<String, dynamic> request) async {
    final updated = await _categories.update(id, request);
    _items = [for (final item in _items) item.id == id ? updated : item];
    notifyListeners();
    return updated;
  }

  Future<void> delete(String id) async {
    await _categories.delete(id);
    _items = _items.where((item) => item.id != id).toList();
    notifyListeners();
  }
}
