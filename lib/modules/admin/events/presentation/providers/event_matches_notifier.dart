import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/events/data/datasource/event_match_lookups_service.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_holiday_model.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_team_registration_model.dart';
import 'package:sport_platform/modules/admin/events/domain/event_match_group.dart';
import 'package:sport_platform/modules/admin/events/domain/event_match_row.dart';
import 'package:sport_platform/modules/admin/events/domain/holiday_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/match_form_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/match_result_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/match_status_rules.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/domain/pagination.dart';
import 'package:sport_platform/modules/courts/data/datasource/courts_service.dart';
import 'package:sport_platform/modules/courts/data/models/court_model.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/matches/data/datasource/matches_service.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';

/// Una cancha como opción del formulario de partido: «Cancha 1 (Complejo Norte)».
typedef CourtOption = ({String id, String label});

/// Cómo terminó guardar todos los marcadores: cuántos entraron y de cuáles no se pudo (con su motivo, que la fila explica).
class ResultsSaveOutcome {
  final int saved;
  final int failed;

  const ResultsSaveOutcome({required this.saved, required this.failed});
}

/// El estado de la pestaña «Partidos» de un evento: la lista, sus filtros, los marcadores que se están escribiendo y las
/// acciones sobre cada partido. Se crea en el `State` del panel (no vive en GetIt).
///
/// Cada acción responde con el partido ya cambiado, así que la lista se actualiza en su sitio en vez de volver a leerse (y
/// parpadear): solo [load] y [reloadMatches] leen de nuevo.
class EventMatchesNotifier extends ChangeNotifier {
  /// Los partidos por página; la lista se corta en el teléfono porque el backend no pagina los de un evento.
  static const int pageSize = 10;

  /// Cada cuánto se vuelve a leer el reloj mientras la pestaña está abierta, para que un partido se desbloquee el minuto en
  /// que termina sin recargar nada.
  static const Duration clockRefreshPeriod = Duration(seconds: 30);

  final EventModel event;
  final MatchesService _matchesService;
  final EventMatchLookupsService _lookups;
  final CourtsService _courtsService;
  final DateTime Function() _clock;
  Timer? _clockTimer;

  EventMatchesNotifier({
    required this.event,
    EventMatchGroup? initialGroup,
    MatchesService? matches,
    EventMatchLookupsService? lookups,
    CourtsService? courts,
    DateTime Function()? clock,
  })  : _matchesService = matches ?? MatchesService(),
        _lookups = lookups ?? EventMatchLookupsService(),
        _courtsService = courts ?? CourtsService(),
        _clock = clock ?? DateTime.now,
        _selectedGroup = initialGroup ?? EventMatchGroup.all {
    _now = _clock();
    _clockTimer = Timer.periodic(clockRefreshPeriod, (_) => _refreshClock());
  }

  List<MatchModel> _matches = const [];
  List<EventTeamRegistration> _registeredTeams = const [];
  Map<String, String> _catalogTeamNames = const {};
  List<CourtModel> _courts = const [];
  List<EventHolidayModel> _holidays = const [];
  bool _penaltiesEnabled = false;

  bool _isLoading = true;
  String? _errorKey;

  String _query = '';
  EventMatchGroup _selectedGroup;
  int _pageIndex = 0;

  final Map<String, MatchResultDraft> _drafts = {};
  final Map<String, AdminFailure> _resultFailures = {};
  bool _isSavingResults = false;
  String? _busyMatchId;

  late DateTime _now;
  List<EventMatchRow>? _rowsCache;
  String _rowsCacheUnknownName = '';

  bool get isLoading => _isLoading;

  /// La clave del texto de por qué falló la lectura; null si no falló.
  String? get errorKey => _errorKey;
  String get query => _query;
  EventMatchGroup get selectedGroup => _selectedGroup;
  int get pageIndex => _pageIndex;
  bool get penaltiesEnabled => _penaltiesEnabled;
  bool get isSavingResults => _isSavingResults;

  /// El partido con una petición en curso: sus botones quedan deshabilitados hasta que el backend responda.
  String? get busyMatchId => _busyMatchId;
  List<EventTeamRegistration> get registeredTeams => _registeredTeams;
  List<EventHolidayModel> get holidays => _holidays;
  bool get hasAnyMatch => _matches.isNotEmpty;

  /// Se necesitan dos equipos para jugar un partido.
  static const int minTeamsToSchedule = 2;
  bool get canScheduleMatch => _registeredTeams.length >= minTeamsToSchedule;

  /// Los equipos inscritos se nombran por su inscripción y el resto por el catálogo (un partido puede sobrevivir a una inscripción).
  Map<String, String> get teamNamesById => {
        ..._catalogTeamNames,
        for (final team in _registeredTeams) team.teamId: team.teamName,
      };

  /// Las canchas para elegir en el formulario, con su complejo (el nombre de una cancha solo es único dentro de su complejo).
  List<CourtOption> get courtOptions => [
        for (final court in _courts) (id: court.id, label: formatCourtLabel(court.name, court.sportComplexName)),
      ];

  /// Las filas en orden cronológico. [unknownTeamName] es lo que se escribe de un equipo que ya no está en la lista.
  List<EventMatchRow> rows(String unknownTeamName) {
    final cached = _rowsCache;
    if (cached != null && _rowsCacheUnknownName == unknownTeamName) return cached;
    _rowsCacheUnknownName = unknownTeamName;
    return _rowsCache = buildEventMatchRows(
      _matches,
      EventMatchRowContext(
        teamNamesById: teamNamesById,
        courtLabelsById: {for (final court in _courts) court.id: formatCourtLabel(court.name, court.sportComplexName)},
        holidays: _holidays,
        now: _now,
        unknownTeamName: unknownTeamName,
      ),
    );
  }

  /// Cuántos partidos tiene cada grupo entre los que deja la búsqueda.
  Map<EventMatchGroup, int> groupCounts(String unknownTeamName) =>
      countMatchesByGroup(filterEventMatchRows(rows(unknownTeamName), query: _query));

  /// El grupo que se muestra (uno sin partidos vuelve a «Todos»).
  EventMatchGroup activeGroup(String unknownTeamName) => effectiveMatchGroup(_selectedGroup, groupCounts(unknownTeamName));

  List<EventMatchRow> visibleRows(String unknownTeamName) =>
      filterEventMatchRows(rows(unknownTeamName), query: _query, group: activeGroup(unknownTeamName));

  /// Las filas de la página que se muestra.
  List<EventMatchRow> pageRows(String unknownTeamName) {
    final visible = visibleRows(unknownTeamName);
    return paginateItems(visible, pageIndex: clampPageIndex(_pageIndex, visible.length, pageSize), pageSize: pageSize);
  }

  /// La página que se muestra, ya ajustada a una que existe (se borró la última fila de la última página).
  int effectivePageIndex(String unknownTeamName) => clampPageIndex(_pageIndex, visibleRows(unknownTeamName).length, pageSize);

  /// Partidos pendientes que caen en un feriado: el calendario se generó antes del feriado, o a mano.
  int get matchesOnHolidayCount => _matches.where(isPendingMatch).where((match) => holidayOn(match.matchDate, _holidays) != null).length;

  bool get hasPendingMatches => _matches.any(isPendingMatch);

  /// El evento tiene un campeonato: sus partidos los genera él, no el calendario automático.
  bool get isChampionshipManaged => event.hasChampionship;

  // --- Lectura -----------------------------------------------------------------------------------------------------------

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      // Los partidos, los inscritos, el catálogo y las canchas viajan juntos: la lista y el formulario necesitan todo. Los
      // feriados solo marcan partidos y las reglas solo suman las casillas de penales: sin ellos la lista funciona igual.
      final results = await (
        _matchesService.getByEvent(event.id),
        _lookups.getRegisteredTeams(event.id),
        _lookups.getTeams(),
        _courtsService.getAll(),
        _readHolidays(),
        _readPenaltiesEnabled(),
      ).wait;
      _matches = results.$1;
      _registeredTeams = results.$2;
      _catalogTeamNames = {for (final team in results.$3) team.id: team.name};
      _courts = results.$4;
      _holidays = results.$5;
      _penaltiesEnabled = results.$6;
      _now = _clock();
      _drafts.clear();
      _resultFailures.clear();
    } catch (error, stackTrace) {
      AppLogger.error('EventMatchesNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_event_matches_errors_load;
    } finally {
      _isLoading = false;
      _invalidate();
    }
  }

  Future<List<EventHolidayModel>> _readHolidays() async {
    try {
      return await _lookups.getHolidays();
    } catch (error) {
      AppLogger.warning('EventMatchesNotifier._readHolidays', error);
      return const [];
    }
  }

  Future<bool> _readPenaltiesEnabled() async {
    try {
      return await _lookups.getPenaltiesEnabled(event.id);
    } catch (error) {
      AppLogger.warning('EventMatchesNotifier._readPenaltiesEnabled', error);
      return false;
    }
  }

  /// Vuelve a leer solo los partidos (el calendario automático reemplaza los pendientes y su respuesta no los lista). Un fallo
  /// deja la lista como estaba y lanza el error para que quien llama lo explique.
  Future<void> reloadMatches() async {
    _matches = await _matchesService.getByEvent(event.id);
    _now = _clock();
    _invalidate();
  }

  void _refreshClock() {
    _now = _clock();
    _invalidate();
  }

  // --- Filtros y página --------------------------------------------------------------------------------------------------

  void search(String query) {
    _query = query;
    _pageIndex = 0;
    notifyListeners();
  }

  void selectGroup(EventMatchGroup group) {
    _selectedGroup = group;
    _pageIndex = 0;
    notifyListeners();
  }

  void goToPage(int pageIndex) {
    _pageIndex = pageIndex;
    notifyListeners();
  }

  // --- Marcadores que se están escribiendo ---------------------------------------------------------------------------------

  MatchResultDraft? draftOf(String matchId) => _drafts[matchId];

  /// Por qué falló guardar el marcador de un partido la última vez; null si no falló.
  AdminFailure? resultFailureOf(String matchId) => _resultFailures[matchId];

  /// Deja (o quita, con null) el borrador de un partido. Escribir de nuevo borra el motivo del fallo anterior.
  void setDraft(String matchId, MatchResultDraft? draft) {
    if (draft == null) {
      _drafts.remove(matchId);
    } else {
      _drafts[matchId] = draft;
    }
    _resultFailures.remove(matchId);
    notifyListeners();
  }

  /// Los borradores que se pueden guardar ahora (el partido terminó), en el orden de la lista.
  List<({MatchModel match, MatchResultDraft draft})> pendingResults(String unknownTeamName) => [
        for (final row in rows(unknownTeamName))
          if (row.canRecordResult && _drafts[row.match.id] != null) (match: row.match, draft: _drafts[row.match.id]!),
      ];

  /// Guarda todos los marcadores escritos. La API no tiene una operación masiva: envía los `PUT` uno tras otro, actualiza cada
  /// partido que sale bien y deja el borrador de los que fallan (con su motivo en la fila) para reintentar.
  Future<ResultsSaveOutcome> saveResults(String unknownTeamName) async {
    final pending = pendingResults(unknownTeamName);
    if (pending.isEmpty || _isSavingResults) return const ResultsSaveOutcome(saved: 0, failed: 0);
    _isSavingResults = true;
    _resultFailures.clear();
    notifyListeners();
    var saved = 0;
    try {
      for (final entry in pending) {
        _busyMatchId = entry.match.id;
        notifyListeners();
        if (await _saveResultOf(entry.match, entry.draft)) saved++;
      }
    } finally {
      _isSavingResults = false;
      _busyMatchId = null;
      _invalidate();
    }
    return ResultsSaveOutcome(saved: saved, failed: pending.length - saved);
  }

  Future<bool> _saveResultOf(MatchModel match, MatchResultDraft draft) async {
    try {
      final updated = await _matchesService.update(match.id, draft.toRequest());
      _putMatch(updated);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error('EventMatchesNotifier._saveResultOf', error, stackTrace);
      _resultFailures[match.id] = AdminFailure.of(error);
      return false;
    }
  }

  // --- Acciones sobre un partido -------------------------------------------------------------------------------------------

  /// Crea el partido y lo agrega a la lista. Lanza el error de la petición para que el formulario lo explique.
  Future<MatchModel> create(Map<String, dynamic> request) async {
    final created = await _matchesService.create(request);
    _putMatch(created);
    _invalidate();
    return created;
  }

  Future<MatchModel> update(String id, Map<String, dynamic> request) async {
    final updated = await _matchesService.update(id, request);
    _putMatch(updated);
    _invalidate();
    return updated;
  }

  Future<MatchModel> postpone(MatchModel match) => _change(match, () => _matchesService.postpone(match.id));

  Future<MatchModel> suspend(MatchModel match) => _change(match, () => _matchesService.suspend(match.id));

  Future<MatchModel> reschedule(MatchModel match, DateTime newDate) => _change(match, () => _matchesService.reschedule(match.id, newDate));

  Future<void> delete(MatchModel match) async {
    _busyMatchId = match.id;
    notifyListeners();
    try {
      await _matchesService.delete(match.id);
      _matches = _matches.where((current) => current.id != match.id).toList();
      _drafts.remove(match.id);
    } finally {
      _busyMatchId = null;
      _invalidate();
    }
  }

  /// Corre una petición que responde con el partido cambiado y lo pone en la lista; mientras tanto marca el partido ocupado.
  Future<MatchModel> _change(MatchModel match, Future<MatchModel> Function() request) async {
    _busyMatchId = match.id;
    notifyListeners();
    try {
      final changed = await request();
      _putMatch(changed);
      return changed;
    } finally {
      _busyMatchId = null;
      _invalidate();
    }
  }

  /// Reemplaza el partido si la lista lo tiene y, si no, lo agrega. Su borrador, si lo había, ya no tiene sentido.
  void _putMatch(MatchModel match) {
    _matches = _matches.any((current) => current.id == match.id)
        ? [for (final current in _matches) current.id == match.id ? match : current]
        : [..._matches, match];
    _drafts.remove(match.id);
    _resultFailures.remove(match.id);
  }

  void _invalidate() {
    _rowsCache = null;
    notifyListeners();
  }

  /// Los equipos que ofrece el formulario al crear (o al editar [matchToEdit]).
  List<MatchTeamOption> teamOptions(String unknownTeamName, {MatchModel? matchToEdit}) => buildMatchTeamOptions(
        registeredTeams: _registeredTeams,
        teamNamesById: teamNamesById,
        unknownTeamName: unknownTeamName,
        matchToEdit: matchToEdit,
      );

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }
}
