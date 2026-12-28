import 'package:flutter/foundation.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/utils/app_logger.dart';
import 'package:de_rebote/modules/admin/shared/data/organization_names_service.dart';
import 'package:de_rebote/modules/admin/shared/domain/organization_groups.dart';
import 'package:de_rebote/modules/admin/teams/data/datasource/admin_teams_service.dart';
import 'package:de_rebote/modules/admin/teams/data/datasource/team_categories_service.dart';
import 'package:de_rebote/modules/admin/teams/data/models/team_category_option.dart';
import 'package:de_rebote/modules/admin/teams/domain/team_list_rules.dart';
import 'package:de_rebote/modules/admin/teams/domain/team_status.dart';
import 'package:de_rebote/modules/teams/data/models/team_model.dart';

/// El estado de la pantalla de equipos: la lista, la búsqueda, los filtros y las acciones de crear, editar y borrar. Se crea
/// en el `State` de la página (no vive en GetIt: nada de esto sobrevive a la pantalla).
class TeamsNotifier extends ChangeNotifier {
  final AdminTeamsService _teams;
  final TeamCategoriesService _categories;
  final OrganizationNamesService _organizations;

  TeamsNotifier({AdminTeamsService? teams, TeamCategoriesService? categories, OrganizationNamesService? organizations})
      : _teams = teams ?? AdminTeamsService(),
        _categories = categories ?? TeamCategoriesService(),
        _organizations = organizations ?? OrganizationNamesService();

  List<TeamModel> _items = const [];
  List<TeamCategoryOption> _categoryOptions = const [];
  Map<String, String> _organizationNames = const {};
  String _query = '';
  TeamStatus? _statusFilter;
  String? _categoryFilter;
  bool _isLoading = true;
  String? _errorKey;

  bool get isLoading => _isLoading;

  /// La clave del texto de por qué falló la lectura; null si no falló.
  String? get errorKey => _errorKey;
  String get query => _query;
  TeamStatus? get statusFilter => _statusFilter;

  /// La categoría filtrada; null muestra todas.
  String? get categoryFilter => _categoryFilter;
  bool get hasAnyTeam => _items.isNotEmpty;
  bool get hasActiveFilters => _query.trim().isNotEmpty || _statusFilter != null || _categoryFilter != null;
  List<TeamCategoryOption> get categoryOptions => _categoryOptions;

  Map<String, String> get _categoryNames => {for (final category in _categoryOptions) category.id: category.name};

  /// El nombre de la categoría del equipo; null si no tiene o ya no existe.
  String? categoryNameOf(TeamModel team) => team.categoryId == null ? null : _categoryNames[team.categoryId];

  /// Cuántos equipos hay en cada estado (lo que anuncian las fichas del filtro).
  int countWithStatus(TeamStatus? status) =>
      status == null ? _items.length : _items.where((team) => TeamStatus.parse(team.status) == status).length;

  /// Los equipos que dejan la búsqueda y los filtros, separados por administrador (para el propietario; uno de organización
  /// recibe del backend solo lo suyo y queda un único grupo).
  List<OrganizationGroup<TeamModel>> get groups => groupByOrganization(
        items: filterTeams(_items, query: _query, status: _statusFilter, categoryId: _categoryFilter, categoryNames: _categoryNames),
        organizationIdOf: (team) => team.organizationId,
        organizationNames: _organizationNames,
      );

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      // Las categorías y los nombres solo decoran la lista: si fallan, la pantalla sigue sin ellos.
      final results = await Future.wait([_teams.getAll(), _readCategories(), _organizations.getNamesById()]);
      _items = results[0] as List<TeamModel>;
      _categoryOptions = results[1] as List<TeamCategoryOption>;
      _organizationNames = results[2] as Map<String, String>;
    } catch (error, stackTrace) {
      AppLogger.error('TeamsNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_common_load_error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<TeamCategoryOption>> _readCategories() async {
    try {
      return await _categories.getAll();
    } catch (error) {
      AppLogger.warning('TeamsNotifier._readCategories', error);
      return const [];
    }
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  void filterByStatus(TeamStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void filterByCategory(String? categoryId) {
    _categoryFilter = categoryId;
    notifyListeners();
  }

  /// Quita la búsqueda y los filtros, para que un equipo recién creado no quede oculto por ellos.
  void clearFilters() {
    _query = '';
    _statusFilter = null;
    _categoryFilter = null;
    notifyListeners();
  }

  /// Crea el equipo y lo agrega a la lista sin volver a leerla. Lanza el error de la petición para que la hoja lo explique.
  Future<TeamModel> create(Map<String, dynamic> request) async {
    final created = await _teams.create(request);
    _items = [..._items, created];
    notifyListeners();
    return created;
  }

  Future<TeamModel> update(String id, Map<String, dynamic> request) async {
    final updated = await _teams.update(id, request);
    final hadLockedTeams = _hasLockedTeams;
    _items = [for (final item in _items) item.id == id ? updated : item];
    notifyListeners();
    if (hadLockedTeams) await _rereadLocks();
    return updated;
  }

  Future<void> delete(String id) async {
    await _teams.delete(id);
    final hadLockedTeams = _hasLockedTeams;
    _items = _items.where((item) => item.id != id).toList();
    notifyListeners();
    if (hadLockedTeams) await _rereadLocks();
  }

  bool get _hasLockedTeams => _items.any((team) => team.isLockedByPlan);

  /// Cuál queda fuera del plan solo lo dice la lista, y cambia al borrar un equipo o desactivarlo. Se relee sin mostrar la
  /// carga; si falla, la acción ya se hizo y la lista se queda como está.
  Future<void> _rereadLocks() async {
    try {
      _items = await _teams.getAll();
      notifyListeners();
    } catch (error) {
      AppLogger.warning('TeamsNotifier._rereadLocks', error);
    }
  }
}
