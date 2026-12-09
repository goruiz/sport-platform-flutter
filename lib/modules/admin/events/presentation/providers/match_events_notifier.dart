import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/events/domain/match_event_rules.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/matches/data/datasource/match_events_service.dart';
import 'package:sport_platform/modules/matches/data/models/match_event_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/enums/match_event_type.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';

/// El estado de «Eventos del partido»: la cronología del partido y el registro guiado de un gol, asistencia, tarjeta, falta o
/// cambio (qué pasó → de qué equipo → quién → en qué minuto). Se crea en el `State` de su pantalla.
class MatchEventsNotifier extends ChangeNotifier {
  final MatchModel match;
  final MatchEventsService _service;
  final PlayersService _players;

  MatchEventsNotifier({
    required this.match,
    MatchEventsService? service,
    PlayersService? players,
  }) : _service = service ?? MatchEventsService(),
       _players = players ?? PlayersService();

  // La cronología.
  List<MatchEventModel> _events = const [];
  bool _isLoadingTimeline = true;
  String? _timelineErrorKey;

  // La plantilla del equipo elegido. Se carga al elegir el equipo; la respuesta de uno que ya se cambió se descarta.
  List<PlayerModel> _roster = const [];
  String? _rosterTeamId;
  bool _isLoadingRoster = false;
  String? _rosterErrorKey;

  // Lo que el administrador va eligiendo: cada cosa es una ficha que se toca, no un valor escrito.
  MatchEventType _type = MatchEventType.goal;
  MatchSide _side = MatchSide.home;

  /// Quién lo hizo; en un cambio, quien entra.
  String? _playerId;

  /// Solo en un cambio: quien sale.
  String? _replacedPlayerId;
  int? _minute;
  String _notes = '';
  bool _isNoteOpen = false;

  bool _isSaving = false;
  bool _justRecorded = false;
  AdminFailure? _formFailure;
  String? _recentEventId;
  String? _deletingId;

  List<MatchEventModel> get events => _events;
  bool get isLoadingTimeline => _isLoadingTimeline;
  String? get timelineErrorKey => _timelineErrorKey;
  List<PlayerModel> get roster => _roster;
  bool get isLoadingRoster => _isLoadingRoster;
  String? get rosterErrorKey => _rosterErrorKey;
  MatchEventType get type => _type;
  MatchSide get side => _side;
  String? get playerId => _playerId;
  String? get replacedPlayerId => _replacedPlayerId;
  int? get minute => _minute;
  String get notes => _notes;
  bool get isNoteOpen => _isNoteOpen;
  bool get isSaving => _isSaving;

  /// Se acaba de registrar un evento: la barra de abajo lo dice hasta que se elija otra cosa.
  bool get justRecorded => _justRecorded;

  /// Por qué el backend rechazó el último registro; null si no lo rechazó.
  AdminFailure? get formFailure => _formFailure;

  /// El evento recién registrado, para resaltarlo un instante en la cronología.
  String? get recentEventId => _recentEventId;
  String? get deletingId => _deletingId;

  bool get isSubstitution => _type == MatchEventType.substitution;
  String get teamId => teamIdOfSide(match, _side);
  bool get canRecord => hasRequiredPlayers(
    _type,
    playerId: _playerId,
    replacedPlayerId: _replacedPlayerId,
  );
  bool get canDecreaseMinute => (_minute ?? 0) > 0;
  bool get canIncreaseMinute => (_minute ?? 0) < MatchEventLimits.maxMinute;

  // --- Lectura -----------------------------------------------------------------------------------------------------------

  Future<void> load() async {
    await Future.wait([_loadTimeline(), _loadRoster()]);
  }

  Future<void> _loadTimeline() async {
    _isLoadingTimeline = true;
    _timelineErrorKey = null;
    notifyListeners();
    try {
      _events = await _service.getByMatch(match.id);
    } catch (error, stackTrace) {
      AppLogger.error('MatchEventsNotifier._loadTimeline', error, stackTrace);
      _timelineErrorKey = LocaleKeys.admin_event_matches_events_errors_load;
    } finally {
      _isLoadingTimeline = false;
      notifyListeners();
    }
  }

  Future<void> reloadTimeline() => _loadTimeline();

  Future<void> _loadRoster() async {
    final requestedTeamId = teamId;
    _rosterTeamId = requestedTeamId;
    _isLoadingRoster = true;
    _rosterErrorKey = null;
    _roster = const [];
    notifyListeners();
    try {
      final players = await _players.getByTeamId(requestedTeamId);
      if (_rosterTeamId != requestedTeamId) return;
      _roster = players;
    } catch (error, stackTrace) {
      if (_rosterTeamId != requestedTeamId) return;
      AppLogger.error('MatchEventsNotifier._loadRoster', error, stackTrace);
      _rosterErrorKey = LocaleKeys.admin_event_matches_events_errors_players;
    } finally {
      if (_rosterTeamId == requestedTeamId) {
        _isLoadingRoster = false;
        notifyListeners();
      }
    }
  }

  // --- Lo que se elige ---------------------------------------------------------------------------------------------------

  void selectType(MatchEventType type) {
    // Quien entra en un cambio no es el jugador de un gol: la elección no pasa de un caso al otro.
    if ((type == MatchEventType.substitution) != isSubstitution) {
      _clearPlayers();
    }
    _type = type;
    _clearFeedback();
    notifyListeners();
  }

  void selectSide(MatchSide side) {
    if (side == _side) return;
    // Otro equipo tiene otros jugadores: los elegidos del anterior ya no valen.
    _clearPlayers();
    _side = side;
    _clearFeedback();
    _loadRoster();
  }

  void selectPlayer(String playerId) {
    _playerId = playerId;
    _clearFeedback();
    notifyListeners();
  }

  void selectReplacedPlayer(String playerId) {
    _replacedPlayerId = playerId;
    _clearFeedback();
    notifyListeners();
  }

  void nudge(int delta) {
    _minute = nudgeMinute(_minute, delta);
    notifyListeners();
  }

  /// El minuto escrito a mano; null si se vació el campo.
  void setMinute(int? minute) {
    _minute = minute?.clamp(0, MatchEventLimits.maxMinute);
    notifyListeners();
  }

  void setNotes(String notes) => _notes = notes;

  void toggleNote() {
    if (_isNoteOpen) _notes = '';
    _isNoteOpen = !_isNoteOpen;
    notifyListeners();
  }

  void _clearPlayers() {
    _playerId = null;
    _replacedPlayerId = null;
  }

  void _clearFeedback() {
    _justRecorded = false;
    _formFailure = null;
  }

  // --- Registrar y borrar ------------------------------------------------------------------------------------------------

  /// Registra el evento. Conserva el tipo y el equipo (varios goles seguidos son comunes) y limpia lo propio del siguiente.
  /// Devuelve true si el backend lo aceptó; si lo rechaza deja el motivo en [formFailure].
  Future<bool> record() async {
    if (!canRecord || _isSaving) return false;
    _clearFeedback();
    _isSaving = true;
    notifyListeners();
    try {
      final created = await _service.create(
        buildCreateMatchEventRequest(
          matchId: match.id,
          type: _type,
          teamId: teamId,
          playerId: _playerId!,
          replacedPlayerId: _replacedPlayerId,
          minute: _minute,
          notes: _notes,
        ),
      );
      _startNextEvent();
      _recentEventId = created.id;
      _justRecorded = true;
      await _refreshTimelineAfterRecording(created);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error('MatchEventsNotifier.record', error, stackTrace);
      _formFailure = AdminFailure.of(error);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Vuelve a leer la cronología (el backend la devuelve ordenada por minuto); si no se puede, suma el evento al final.
  Future<void> _refreshTimelineAfterRecording(MatchEventModel created) async {
    try {
      _events = await _service.getByMatch(match.id);
    } catch (error) {
      AppLogger.warning(
        'MatchEventsNotifier._refreshTimelineAfterRecording',
        error,
      );
      _events = [..._events, created];
    }
  }

  void _startNextEvent() {
    _clearPlayers();
    _minute = null;
    _notes = '';
    _isNoteOpen = false;
  }

  /// Borra un evento. Lanza el error de la petición para que la pantalla lo explique.
  Future<void> delete(String eventId) async {
    _deletingId = eventId;
    notifyListeners();
    try {
      await _service.delete(eventId);
      _events = _events.where((event) => event.id != eventId).toList();
    } finally {
      _deletingId = null;
      notifyListeners();
    }
  }
}
