import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/events/data/datasource/event_schedule_service.dart';
import 'package:sport_platform/modules/admin/events/data/models/schedule_config_model.dart';
import 'package:sport_platform/modules/admin/events/data/models/schedule_holiday_model.dart';
import 'package:sport_platform/modules/courts/data/datasource/courts_service.dart';
import 'package:sport_platform/modules/courts/data/models/court_model.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/datasource/league_teams_event_service.dart';
import 'package:sport_platform/modules/matches/data/datasource/matches_service.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';

/// El estado del calendario automático de un evento: lo que el formulario necesita saber (la configuración guardada, las
/// canchas, los feriados y, si se va a generar, los equipos inscritos y los partidos) y el guardado y la generación. Se crea en
/// el `State` del panel.
///
/// Solo la configuración guardada es obligatoria: el backend reemplaza la configuración entera al guardar, así que sin leerla
/// bien se perderían los días sin juego del evento. Lo demás solo decora y, si falla, el panel sigue sin ello (sin inventar un
/// resumen que no se sabe).
class ScheduleNotifier extends ChangeNotifier {
  final EventScheduleService _schedule;
  final CourtsService _courts;
  final LeagueTeamsEventService _teams;
  final MatchesService _matches;

  ScheduleNotifier({EventScheduleService? schedule, CourtsService? courts, LeagueTeamsEventService? teams, MatchesService? matches})
      : _schedule = schedule ?? EventScheduleService(),
        _courts = courts ?? CourtsService(),
        _teams = teams ?? LeagueTeamsEventService(),
        _matches = matches ?? MatchesService();

  String? _eventId;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorKey;
  ScheduleConfigModel? _config;
  List<CourtModel> _courtList = const [];
  List<ScheduleHolidayModel>? _holidays;
  List<String>? _registeredTeamIds;
  List<MatchModel>? _eventMatches;
  bool _isDisposed = false;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;

  /// La clave del texto de por qué falló la lectura de la configuración; null si no falló.
  String? get errorKey => _errorKey;

  /// La configuración guardada; null si el evento aún no tiene.
  ScheduleConfigModel? get config => _config;
  List<CourtModel> get courts => _courtList;

  /// Los feriados registrados; null si no se pudieron leer.
  List<ScheduleHolidayModel>? get holidays => _holidays;

  /// Los equipos inscritos y los partidos del evento; null si no se pidieron o no se pudieron leer.
  List<String>? get registeredTeamIds => _registeredTeamIds;
  List<MatchModel>? get matches => _eventMatches;

  /// [needsPairings] pide también los equipos y los partidos: solo hacen falta para el resumen de «partidos por programar».
  Future<void> load(String eventId, {required bool needsPairings}) async {
    _eventId = eventId;
    _isLoading = true;
    _errorKey = null;
    _notify();
    try {
      final results = await Future.wait<Object?>([
        _schedule.getConfig(eventId),
        _tolerate('courts', _courts.getAll()),
        _tolerate('holidays', _schedule.getHolidays()),
        if (needsPairings) _tolerate('teams', _teams.getByEvent(eventId)),
        if (needsPairings) _tolerate('matches', _matches.getByEvent(eventId)),
      ]);
      if (_eventId != eventId) return;
      _config = results[0] as ScheduleConfigModel?;
      _courtList = (results[1] as List<CourtModel>?) ?? const [];
      _holidays = results[2] as List<ScheduleHolidayModel>?;
      if (needsPairings) {
        final registrations = results[3] as List<dynamic>?;
        _registeredTeamIds = registrations?.map((registration) => (registration as dynamic).teamId as String).toList();
        _eventMatches = results[4] as List<MatchModel>?;
      }
    } catch (error, stackTrace) {
      AppLogger.error('ScheduleNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_schedule_errors_load;
    }
    _isLoading = false;
    _notify();
  }

  /// Guarda la configuración y la recuerda para la siguiente vez. Si el backend la rechaza, lanza el error.
  Future<void> saveConfig(Map<String, dynamic> request) => _submit(() async {
        _config = await _schedule.saveConfig(_requireEventId(), request);
      });

  /// Guarda la configuración y, con ella ya en el backend (el generador la lee de allí, no de la petición), genera el
  /// calendario. Devuelve cuántos partidos creó y de qué día a qué día.
  Future<GenerateScheduleResult> saveAndGenerate(Map<String, dynamic> request) async {
    late GenerateScheduleResult result;
    await _submit(() async {
      final eventId = _requireEventId();
      _config = await _schedule.saveConfig(eventId, request);
      result = await _schedule.generate(eventId);
    });
    return result;
  }

  Future<void> _submit(Future<void> Function() action) async {
    _isSubmitting = true;
    _notify();
    try {
      await action();
    } finally {
      _isSubmitting = false;
      _notify();
    }
  }

  String _requireEventId() => _eventId ?? (throw StateError('ScheduleNotifier.load no se llamó'));

  /// Una lectura que solo decora: si falla se avisa en el registro y se sigue sin ella.
  Future<T?> _tolerate<T>(String what, Future<T> read) async {
    try {
      return await read;
    } catch (error) {
      AppLogger.warning('ScheduleNotifier.load($what)', error);
      return null;
    }
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
