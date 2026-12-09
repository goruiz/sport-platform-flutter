import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/event_formats/data/datasource/event_formats_service.dart';
import 'package:sport_platform/modules/admin/event_formats/data/models/event_format_model.dart';
import 'package:sport_platform/modules/admin/event_formats/domain/event_format_list_rules.dart';
import 'package:sport_platform/modules/admin/shared/domain/pagination.dart';

/// El estado de la pantalla de formatos de evento: la lista, la búsqueda, la página y las acciones de crear, editar y borrar.
/// Se crea en el `State` de la página. El backend no pagina este catálogo, así que la lista se corta en el teléfono.
class EventFormatsNotifier extends ChangeNotifier {
  final EventFormatsService _service;

  EventFormatsNotifier({EventFormatsService? service}) : _service = service ?? EventFormatsService();

  List<EventFormatModel> _items = const [];
  String _query = '';
  int _pageIndex = 0;
  bool _isLoading = true;
  String? _errorKey;

  bool get isLoading => _isLoading;

  /// La clave del texto de por qué falló la lectura; null si no falló.
  String? get errorKey => _errorKey;
  bool get hasAnyFormat => _items.isNotEmpty;

  List<EventFormatModel> get _matching => filterEventFormats(_items, _query);

  int get total => _matching.length;
  int get pageIndex => clampPageIndex(_pageIndex, total, eventFormatsPageSize);

  /// Los formatos de la página actual.
  List<EventFormatModel> get pageItems => paginateItems(_matching, pageIndex: pageIndex, pageSize: eventFormatsPageSize);

  int get firstNumber => total == 0 ? 0 : pageIndex * eventFormatsPageSize + 1;
  int get lastNumber => total == 0 ? 0 : pageIndex * eventFormatsPageSize + pageItems.length;
  bool get hasPrevious => pageIndex > 0;
  bool get hasNext => pageIndex < lastPageIndexOf(total, eventFormatsPageSize);

  /// La barra de páginas solo hace falta cuando la lista no cabe en una.
  bool get needsPagination => total > eventFormatsPageSize;

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      _items = await _service.getAll();
    } catch (error, stackTrace) {
      AppLogger.error('EventFormatsNotifier.load', error, stackTrace);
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

  void nextPage() => _goTo(pageIndex + 1);

  void previousPage() => _goTo(pageIndex - 1);

  void _goTo(int index) {
    _pageIndex = clampPageIndex(index, total, eventFormatsPageSize);
    notifyListeners();
  }

  /// Crea el formato y lo agrega a la lista sin volver a leerla. Lanza el error de la petición para que la hoja lo explique.
  Future<EventFormatModel> create(Map<String, dynamic> request) async {
    final created = await _service.create(request);
    _items = [..._items, created];
    notifyListeners();
    return created;
  }

  Future<EventFormatModel> update(String id, Map<String, dynamic> request) async {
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
