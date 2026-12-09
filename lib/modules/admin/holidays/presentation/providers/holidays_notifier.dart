import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/holidays/data/datasource/holidays_service.dart';
import 'package:sport_platform/modules/admin/holidays/data/models/holiday_model.dart';
import 'package:sport_platform/modules/admin/holidays/domain/holiday_list_rules.dart';
import 'package:sport_platform/modules/admin/holidays/domain/holiday_scope.dart';
import 'package:sport_platform/modules/admin/holidays/domain/recurring_day.dart';
import 'package:sport_platform/modules/admin/shared/domain/pagination.dart';

/// El estado de la pantalla de descansos: la lista, la búsqueda, el alcance, la página y las acciones de crear, editar y
/// borrar. Se crea en el `State` de la página. El backend no pagina esta lista, así que se corta en el teléfono.
class HolidaysNotifier extends ChangeNotifier {
  final HolidaysService _service;

  /// «Hoy» se lee una vez al abrir la pantalla: lo que cuenta como próximo no cambia mientras está a la vista. [today] solo se
  /// pasa en las pruebas.
  final DateTime _today;

  HolidaysNotifier({HolidaysService? service, DateTime? today})
      : _service = service ?? HolidaysService(),
        _today = toUtcDay(today ?? DateTime.now());

  List<HolidayModel> _items = const [];
  String _query = '';
  HolidayScope _scope = HolidayScope.all;
  int _pageIndex = 0;
  bool _isLoading = true;
  String? _errorKey;

  bool get isLoading => _isLoading;

  /// La clave del texto de por qué falló la lectura; null si no falló.
  String? get errorKey => _errorKey;
  HolidayScope get scope => _scope;
  bool get hasAnyHoliday => _items.isNotEmpty;

  List<HolidayRow> get _allRows => [for (final holiday in _items) buildHolidayRow(holiday, _today)];
  List<HolidayRow> get _matching => arrangeHolidayRows(_allRows, query: _query, scope: _scope);

  /// Cuántos descansos da cada alcance con la búsqueda actual (el número de cada ficha).
  Map<HolidayScope, int> get scopeCounts => countRowsByScope(filterHolidayRows(_allRows, query: _query));

  int get total => _matching.length;
  int get pageIndex => clampPageIndex(_pageIndex, total, holidaysPageSize);

  /// Las filas de la página actual.
  List<HolidayRow> get pageRows => paginateItems(_matching, pageIndex: pageIndex, pageSize: holidaysPageSize);

  int get firstNumber => total == 0 ? 0 : pageIndex * holidaysPageSize + 1;
  int get lastNumber => total == 0 ? 0 : pageIndex * holidaysPageSize + pageRows.length;
  bool get hasPrevious => pageIndex > 0;
  bool get hasNext => pageIndex < lastPageIndexOf(total, holidaysPageSize);
  bool get needsPagination => total > holidaysPageSize;

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      _items = await _service.getAll();
    } catch (error, stackTrace) {
      AppLogger.error('HolidaysNotifier.load', error, stackTrace);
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

  void filterBy(HolidayScope scope) {
    _scope = scope;
    _pageIndex = 0;
    notifyListeners();
  }

  void nextPage() => _goTo(pageIndex + 1);

  void previousPage() => _goTo(pageIndex - 1);

  void _goTo(int index) {
    _pageIndex = clampPageIndex(index, total, holidaysPageSize);
    notifyListeners();
  }

  /// Crea el descanso y lo agrega a la lista sin volver a leerla. Lanza el error de la petición para que la hoja lo explique.
  Future<HolidayModel> create(Map<String, dynamic> request) async {
    final created = await _service.create(request);
    _items = [..._items, created];
    notifyListeners();
    return created;
  }

  Future<HolidayModel> update(String id, Map<String, dynamic> request) async {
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
