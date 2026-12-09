import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/audit/data/datasource/audit_service.dart';
import 'package:sport_platform/modules/admin/audit/data/models/audit_entry_model.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_filters.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_rules.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/data/organization_names_service.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';

/// Un administrador entre los que el propietario puede elegir para leer solo su auditoría.
typedef AuditAdministrator = ({String id, String name});

/// El estado de la pantalla de auditoría: la página que se lee del servidor, la búsqueda y los filtros. Se crea en el `State`
/// de la página.
///
/// Cada lectura lleva un número de secuencia: si mientras llegaba una respuesta la persona ya pidió otra página o cambió un
/// filtro, la respuesta vieja se descarta y nunca pisa a la nueva.
class AuditNotifier extends ChangeNotifier {
  /// Filas por página: el tamaño por defecto del backend (`app.pagination.default-size`).
  static const int pageSize = 20;

  /// Lo que se espera después de la última tecla antes de buscar: escribir «ana perez» envía una sola petición.
  static const Duration searchPause = Duration(milliseconds: 300);

  final AuditService _audit;
  final OrganizationNamesService _organizations;

  /// Solo el propietario puede elegir un administrador (y leer `GET /organizations`).
  final bool isPlatformOwner;

  AuditNotifier({required this.isPlatformOwner, AuditService? audit, OrganizationNamesService? organizations})
    : _audit = audit ?? AuditService(),
      _organizations = organizations ?? OrganizationNamesService();

  int _pageIndex = 0;
  String _search = '';
  AuditFilters _filters = AuditFilters.none;
  PageResult<AuditEntryModel>? _page;
  bool _isLoading = true;
  AdminFailure? _loadFailure;

  /// El momento en que se leyó la página: todos los «hace 2 h» de la lista cuentan desde el mismo instante.
  DateTime _loadedAt = DateTime.now();
  List<AuditAdministrator> _administrators = const [];
  int _requestNumber = 0;
  Timer? _searchTimer;
  bool _isDisposed = false;

  int get pageIndex => _pageIndex;
  AuditFilters get filters => _filters;
  PageResult<AuditEntryModel>? get page => _page;
  bool get isLoading => _isLoading;

  /// Por qué falló la última lectura; null si no falló.
  AdminFailure? get loadFailure => _loadFailure;
  DateTime get loadedAt => _loadedAt;
  List<AuditAdministrator> get administrators => _administrators;
  bool get isDateRangeInverted => isAuditDateRangeInverted(_filters);
  bool get hasActiveFilters => hasActiveAuditFilters(_filters, _search);

  /// Lee la primera página y, para el propietario, los nombres de los administradores.
  Future<void> start() async {
    if (isPlatformOwner) unawaited(_loadAdministrators());
    await _loadPage();
  }

  /// Vuelve a leer la página en que se está.
  Future<void> reload() => _loadPage();

  /// Lo que se escribe se aplica cuando la persona deja de teclear y vuelve a la primera página.
  void search(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(searchPause, () => _applySearch(text.trim()));
  }

  void _applySearch(String term) {
    if (term == _search) return;
    _search = term;
    _pageIndex = 0;
    unawaited(_loadPage());
  }

  /// Un filtro cambia lo que contiene la lista, así que empieza otra vez por la primera página.
  void changeFilters(AuditFilters filters) {
    _filters = filters;
    _pageIndex = 0;
    unawaited(_loadPage());
  }

  /// Quita la búsqueda y todos los filtros.
  void clearFilters() {
    _searchTimer?.cancel();
    _search = '';
    _filters = AuditFilters.none;
    _pageIndex = 0;
    unawaited(_loadPage());
  }

  void goToPage(int pageIndex) {
    _pageIndex = pageIndex;
    unawaited(_loadPage());
  }

  /// Los nombres solo ponen nombre a las opciones: si la lectura falla, el filtro queda con «todos» y «del propietario».
  Future<void> _loadAdministrators() async {
    final names = await _organizations.getNamesById();
    final administrators = [for (final entry in names.entries) (id: entry.key, name: entry.value)]
      ..sort((a, b) => foldForComparison(a.name).compareTo(foldForComparison(b.name)));
    _administrators = administrators;
    _notify();
  }

  Future<void> _loadPage() async {
    // Un rango invertido no se envía: la pantalla lo avisa y la lista conserva lo que tenía.
    if (isDateRangeInverted) {
      _requestNumber++;
      _isLoading = false;
      _notify();
      return;
    }
    final request = ++_requestNumber;
    _isLoading = true;
    _loadFailure = null;
    _notify();
    try {
      final page = await _audit.getPage(page: _pageIndex, size: pageSize, search: _search, filters: _filters);
      if (request != _requestNumber) return;
      // La página en que se estaba ya no existe (la lista se encogió): se vuelve a la última que sí.
      if (page.content.isEmpty && page.page > 0) {
        _pageIndex = math.max(0, page.totalPages - 1);
        await _loadPage();
        return;
      }
      _loadedAt = DateTime.now();
      _page = page;
    } catch (error, stackTrace) {
      if (request != _requestNumber) return;
      AppLogger.error('AuditNotifier._loadPage', error, stackTrace);
      _page = null;
      _loadFailure = AdminFailure.of(error);
    }
    _isLoading = false;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
