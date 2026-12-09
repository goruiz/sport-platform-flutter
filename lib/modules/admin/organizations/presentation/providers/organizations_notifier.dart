import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/organizations/data/datasource/organizations_service.dart';
import 'package:sport_platform/modules/admin/organizations/data/models/organization_model.dart';
import 'package:sport_platform/modules/admin/organizations/domain/organization_rules.dart';
import 'package:sport_platform/modules/admin/shared/domain/pagination.dart';

/// El estado de la pantalla de organizaciones: la lista, la búsqueda, el filtro de estado, la página y las acciones de crear,
/// editar y borrar. Se crea en el `State` de la página. El backend no pagina esta lista, así que se corta en el teléfono.
class OrganizationsNotifier extends ChangeNotifier {
  final OrganizationsService _service;

  OrganizationsNotifier({OrganizationsService? service}) : _service = service ?? OrganizationsService();

  List<OrganizationModel> _items = const [];
  String _query = '';
  OrganizationStatusFilter _statusFilter = OrganizationStatusFilter.all;
  int _pageIndex = 0;
  bool _isLoading = true;
  String? _errorKey;

  bool get isLoading => _isLoading;

  /// La clave del texto de por qué falló la lectura; null si no falló.
  String? get errorKey => _errorKey;
  OrganizationStatusFilter get statusFilter => _statusFilter;
  bool get hasAnyOrganization => _items.isNotEmpty;

  List<OrganizationModel> get _matching => filterOrganizations(_items, query: _query, status: _statusFilter);

  /// Cuántas organizaciones da cada estado con la búsqueda actual (el número de cada ficha).
  Map<OrganizationStatusFilter, int> get statusCounts => countByStatus(filterOrganizations(_items, query: _query));

  int get total => _matching.length;
  int get pageIndex => clampPageIndex(_pageIndex, total, organizationsPageSize);

  /// Las organizaciones de la página actual.
  List<OrganizationModel> get pageItems => paginateItems(_matching, pageIndex: pageIndex, pageSize: organizationsPageSize);

  int get firstNumber => total == 0 ? 0 : pageIndex * organizationsPageSize + 1;
  int get lastNumber => total == 0 ? 0 : pageIndex * organizationsPageSize + pageItems.length;
  bool get hasPrevious => pageIndex > 0;
  bool get hasNext => pageIndex < lastPageIndexOf(total, organizationsPageSize);
  bool get needsPagination => total > organizationsPageSize;

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      _items = await _service.getAll();
    } catch (error, stackTrace) {
      AppLogger.error('OrganizationsNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_common_load_error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void search(String query) {
    _query = query;
    _pageIndex = 0;
    notifyListeners();
  }

  void filterByStatus(OrganizationStatusFilter filter) {
    _statusFilter = filter;
    _pageIndex = 0;
    notifyListeners();
  }

  void nextPage() => _goTo(pageIndex + 1);

  void previousPage() => _goTo(pageIndex - 1);

  void _goTo(int index) {
    _pageIndex = clampPageIndex(index, total, organizationsPageSize);
    notifyListeners();
  }

  /// Crea la organización y la agrega a la lista sin volver a leerla. Lanza el error de la petición para que la hoja lo explique.
  Future<OrganizationModel> create(Map<String, dynamic> request) async {
    final created = await _service.create(request);
    _items = [..._items, created];
    notifyListeners();
    return created;
  }

  Future<OrganizationModel> update(String id, Map<String, dynamic> request) async {
    final updated = await _service.update(id, request);
    _items = [for (final item in _items) item.id == id ? updated : item];
    notifyListeners();
    return updated;
  }

  Future<void> delete(String id) async {
    await _service.delete(id);
    _items = _items.where((item) => item.id != id).toList();
    notifyListeners();
  }
}
