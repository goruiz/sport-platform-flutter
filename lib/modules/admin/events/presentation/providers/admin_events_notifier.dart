import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/events/data/datasource/admin_events_service.dart';
import 'package:sport_platform/modules/admin/events/data/datasource/event_activity_service.dart';
import 'package:sport_platform/modules/admin/events/data/datasource/event_options_service.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_activity.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_format_option.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_venue.dart';
import 'package:sport_platform/modules/admin/events/domain/event_browse_models.dart';
import 'package:sport_platform/modules/admin/events/domain/event_browse_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/event_list_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/event_progress.dart';
import 'package:sport_platform/modules/admin/shared/data/organization_names_service.dart';
import 'package:sport_platform/modules/admin/shared/domain/pagination.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';

/// Cuántos eventos se dibujan por página en el último paso: una tarjeta ocupa mucho más que una fila.
const int eventsPageSize = 10;

/// Varios cambios seguidos (inscribir equipos uno tras otro) se vuelven a contar una sola vez, tanto tiempo después del último.
const Duration _activityReloadDelay = Duration(milliseconds: 600);

/// El estado de la pantalla de eventos: la lista recorrida de afuera hacia adentro (quién creó el evento, su tipo y los
/// eventos), la búsqueda y el filtro de estado, el avance de cada evento y las acciones de crear, editar y borrar. Se crea
/// en el `State` de la página; el espacio de trabajo de un evento lo comparte para leer su avance.
class AdminEventsNotifier extends ChangeNotifier {
  final AdminEventsService _events;
  final EventOptionsService _options;
  final EventActivityService _activityService;
  final OrganizationNamesService _organizations;
  final DateTime Function() _clock;

  /// Solo el propietario ve los eventos de varias organizaciones, así que solo él elige primero quién creó el evento.
  final bool hasCreatorStep;

  AdminEventsNotifier({
    AdminEventsService? events,
    EventOptionsService? options,
    EventActivityService? activity,
    OrganizationNamesService? organizations,
    bool? isPlatformOwner,
    DateTime Function()? clock,
  })  : _events = events ?? AdminEventsService(),
        _options = options ?? EventOptionsService(),
        _activityService = activity ?? EventActivityService(),
        _organizations = organizations ?? OrganizationNamesService(),
        hasCreatorStep = isPlatformOwner ?? UserSession.current?.isPlatformOwner == true,
        _clock = clock ?? DateTime.now;

  List<EventModel> _items = const [];
  List<EventFormatOption> _formats = const [];
  Map<String, String> _organizationNames = const {};

  /// Los complejos con sus canchas; null si no se pudieron leer (el formulario deja entonces esa sección fuera).
  List<EventVenue>? _venues;

  /// Los equipos y partidos de todos los eventos; null mientras no se leen o si no se pudieron leer.
  EventActivity? _activity;
  DateTime _activityReadAt = DateTime.now();
  int _activityLoadCounter = 0;
  Timer? _activityReloadTimer;
  bool _isDisposed = false;

  EventBrowseSelection _picked = EventBrowseSelection.empty;
  String _query = '';
  EventStatus? _statusFilter;
  int _pageIndex = 0;
  bool _isLoading = true;
  String? _errorKey;

  /// Hoy, leído una vez por carga: todos los «empieza en 5 días» de la pantalla se cuentan desde el mismo día.
  DateTime _today = DateTime.now();

  bool get isLoading => _isLoading;

  /// La clave del texto de por qué falló la lectura; null si no falló.
  String? get errorKey => _errorKey;
  List<EventModel> get events => _items;
  bool get hasAnyEvent => _items.isNotEmpty;
  List<EventFormatOption> get formats => _formats;
  List<EventVenue>? get venues => _venues;
  DateTime get today => _today;
  String get query => _query;
  EventStatus? get statusFilter => _statusFilter;
  bool get hasActiveFilters => _query.trim().isNotEmpty || _statusFilter != null;
  EventBrowseSelection get selection => resolveBrowseSelection(_items, _picked, hasCreatorStep: hasCreatorStep);
  EventBrowseLevel get level => getBrowseLevel(selection, hasCreatorStep: hasCreatorStep);

  List<EventModel> get _eventsInSelection => filterEventsBySelection(_items, selection);
  List<EventModel> get _matchingEvents => filterEvents(_eventsInSelection, query: _query, status: _statusFilter);

  /// Las opciones del paso en que está (organizaciones o tipos), ya acotadas por la búsqueda y el estado.
  List<EventGroup> get groups => switch (level) {
        EventBrowseLevel.creators => buildCreatorGroups(_matchingEvents, _organizationNames, awaitingResultsOf),
        EventBrowseLevel.types => buildTypeGroups(_matchingEvents, awaitingResultsOf),
        EventBrowseLevel.events => const [],
      };

  /// Los eventos del último paso, del más relevante al menos.
  List<EventModel> get sortedEvents => level == EventBrowseLevel.events ? ([..._matchingEvents]..sort(compareEventsByRelevance)) : const [];

  /// La página que se dibuja de [sortedEvents].
  List<EventModel> get pageOfEvents => paginateItems(sortedEvents, pageIndex: pageIndex, pageSize: eventsPageSize);
  int get pageIndex => clampPageIndex(_pageIndex, sortedEvents.length, eventsPageSize);

  /// El paso en que está no tiene nada que mostrar con la búsqueda y el estado elegidos.
  bool get hasNothingToShow => level == EventBrowseLevel.events ? sortedEvents.isEmpty : groups.isEmpty;

  /// Lo que cada ficha de estado mostraría al tocarla, para que se vea dónde están los eventos antes de elegir.
  EventStatusCounts get statusCounts => countEventsByStatus(_eventsInSelection, query: _query);

  /// El grupo elegido en cada paso, para rotular las migas.
  EventGroup? get selectedCreatorGroup =>
      buildCreatorGroups(_items, _organizationNames, (_) => 0).where((group) => group.key == selection.creatorKey).firstOrNull;
  EventGroup? get selectedTypeGroup =>
      buildTypeGroups(_eventsInSelection, (_) => 0).where((group) => group.key == selection.typeKey).firstOrNull;

  EventProgress? progressOf(EventModel event) {
    final activity = _activity;
    if (activity == null) return null;
    return buildEventProgress(
      event,
      activity.registrationsByEventId[event.id] ?? const [],
      activity.matchesByEventId[event.id] ?? const [],
      _activityReadAt,
    );
  }

  int awaitingResultsOf(EventModel event) => progressOf(event)?.awaitingResultCount ?? 0;

  /// La primera carga: los eventos y los formatos son obligatorios; los nombres de las organizaciones y los complejos solo
  /// decoran o completan el formulario, y el avance no se espera (las tarjetas salen y lo rellenan cuando llega).
  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    _notify();
    try {
      final results = await Future.wait([_events.getAll(), _options.getFormats(), _readOrganizationNames(), _readVenues()]);
      _items = results[0] as List<EventModel>;
      _formats = results[1] as List<EventFormatOption>;
      _organizationNames = results[2] as Map<String, String>;
      _venues = results[3] as List<EventVenue>?;
      _today = _clock();
    } catch (error, stackTrace) {
      AppLogger.error('AdminEventsNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_common_load_error;
    } finally {
      _isLoading = false;
      _notify();
    }
    if (_errorKey == null) unawaited(reloadActivity());
  }

  Future<Map<String, String>> _readOrganizationNames() async => hasCreatorStep ? _organizations.getNamesById() : const {};

  Future<List<EventVenue>?> _readVenues() async {
    try {
      return await _options.getVenues();
    } catch (error) {
      AppLogger.warning('AdminEventsNotifier._readVenues', error);
      return null;
    }
  }

  /// Vuelve a contar los equipos y partidos de cada evento. Una respuesta vieja nunca pisa a una más nueva.
  Future<void> reloadActivity() async {
    final loadId = ++_activityLoadCounter;
    final activity = await _activityService.load();
    if (loadId != _activityLoadCounter || _isDisposed) return;
    _activity = activity;
    _activityReadAt = _clock();
    notifyListeners();
  }

  /// Algo cambió dentro del espacio de trabajo: los números de las tarjetas se releen en un momento, no en cada toque.
  void scheduleActivityReload() {
    _activityReloadTimer?.cancel();
    _activityReloadTimer = Timer(_activityReloadDelay, () {
      _activityReloadTimer = null;
      unawaited(reloadActivity());
    });
  }

  void search(String query) {
    _query = query;
    _pageIndex = 0;
    _notify();
  }

  void setStatusFilter(EventStatus? status) {
    _statusFilter = status;
    _pageIndex = 0;
    _notify();
  }

  void clearFilters() {
    _query = '';
    _statusFilter = null;
    _pageIndex = 0;
    _notify();
  }

  /// Entra a un creador o a un tipo: el paso en que se está decide cuál de los dos es.
  void pickGroup(EventGroup group) {
    final creatorKey = selection.creatorKey;
    _picked = level == EventBrowseLevel.creators
        ? EventBrowseSelection(creatorKey: group.key)
        : EventBrowseSelection(creatorKey: creatorKey, typeKey: group.key);
    _pageIndex = 0;
    _notify();
  }

  void goToSelection(EventBrowseSelection target) {
    _picked = target;
    _pageIndex = 0;
    _notify();
  }

  /// Un paso hacia atrás; no hace nada en el primero.
  void goBack() {
    final previous = getPreviousSelection(selection);
    if (previous != null) goToSelection(previous);
  }

  void setPage(int pageIndex) {
    _pageIndex = pageIndex;
    _notify();
  }

  /// Abre la lista donde vive el evento, sin que una búsqueda o un filtro lo escondan (para cuando se acaba de crear).
  void focusOn(EventModel event) {
    _query = '';
    _statusFilter = null;
    _picked = getSelectionOfEvent(event, hasCreatorStep: hasCreatorStep);
    _pageIndex = 0;
    _notify();
  }

  /// Crea el evento y lo agrega a la lista sin volver a leerla. Lanza el error de la petición para que el formulario lo explique.
  Future<EventModel> create(Map<String, dynamic> request) async {
    final created = await _events.create(request);
    _items = [..._items, created];
    _notify();
    return created;
  }

  Future<EventModel> update(String id, Map<String, dynamic> request) async {
    final updated = await _events.update(id, request);
    _items = [for (final item in _items) item.id == id ? updated : item];
    _notify();
    return updated;
  }

  Future<void> delete(String id) async {
    await _events.delete(id);
    _items = _items.where((item) => item.id != id).toList();
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _activityReloadTimer?.cancel();
    super.dispose();
  }
}
