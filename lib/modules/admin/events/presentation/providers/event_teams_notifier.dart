import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/events/data/datasource/event_options_service.dart';
import 'package:sport_platform/modules/admin/events/data/datasource/event_registrations_service.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_registration.dart';
import 'package:sport_platform/modules/admin/events/domain/event_progress.dart';
import 'package:sport_platform/modules/admin/events/domain/event_team_rules.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

/// Lo que dejó «Agregar todos»: cuántos equipos entraron y, si se detuvo, el error que lo paró.
class AddAllResult {
  final int addedCount;
  final Object? error;

  const AddAllResult({required this.addedCount, this.error});

  bool get isComplete => error == null;
}

/// El estado de la pestaña «Equipos» de un evento: los equipos inscritos, los que aún se pueden agregar y las acciones de
/// agregar uno, agregar todos y quitar. Las respuestas del backend se aplican a la lista sin volver a leerla.
class EventTeamsNotifier extends ChangeNotifier {
  final String eventId;
  final EventRegistrationsService _registrations;
  final EventOptionsService _options;

  EventTeamsNotifier({required this.eventId, EventRegistrationsService? registrations, EventOptionsService? options})
      : _registrations = registrations ?? EventRegistrationsService(),
        _options = options ?? EventOptionsService();

  List<EventRegistration> _items = const [];
  List<TeamModel> _teams = const [];
  String _query = '';
  bool _isLoading = true;
  String? _errorKey;

  /// El equipo cuya inscripción está en camino: una a la vez, para que un doble toque no la repita.
  String? _busyTeamId;
  bool _isAddingAll = false;

  bool get isLoading => _isLoading;
  String? get errorKey => _errorKey;
  String get query => _query;
  List<EventRegistration> get registrations => sortRegistrationsByTeamName(_items);
  List<TeamModel> get teams => _teams;

  /// Cuántos equipos faltan para el mínimo con que se puede programar un partido; 0 cuando ya hay bastantes.
  int get missingTeamCount => (minTeamsToScheduleMatch - _items.length).clamp(0, minTeamsToScheduleMatch);
  List<TeamModel> get availableTeams => listAvailableTeams(_teams, _items, _query);
  int get inactiveTeamCount => countInactiveTeamsNotRegistered(_teams, _items);
  EventTeamEmptyReason? get emptyReason => getAvailableTeamsEmptyReason(_teams, _items, _query);

  /// No se puede agregar nada más mientras una inscripción está en camino.
  bool get isBusy => _busyTeamId != null || _isAddingAll;
  bool get isAddingAll => _isAddingAll;
  String? get busyTeamId => _busyTeamId;

  String? logoOf(String teamId) => _teams.where((team) => team.id == teamId).firstOrNull?.logoUrl;

  /// Las inscripciones y el catálogo de equipos viajan juntos: los dos hacen falta para mostrar y para agregar.
  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      final (registrations, teams) = await (_registrations.getByEvent(eventId), _options.getTeams()).wait;
      _items = registrations;
      _teams = teams;
    } catch (error, stackTrace) {
      AppLogger.error('EventTeamsNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_common_load_error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  /// Inscribe un equipo. Lanza el error de la petición para que la pantalla lo explique.
  Future<EventRegistration> add(TeamModel team) async {
    _busyTeamId = team.id;
    notifyListeners();
    try {
      final registration = await _registrations.add(teamId: team.id, eventId: eventId);
      _items = [..._items, registration];
      return registration;
    } finally {
      _busyTeamId = null;
      notifyListeners();
    }
  }

  /// Inscribe los equipos que muestra la lista, uno tras otro (el backend no tiene alta masiva). Si uno falla, los demás
  /// esperan y el resultado dice hasta dónde llegó.
  Future<AddAllResult> addAll() async {
    final pending = availableTeams;
    _isAddingAll = true;
    notifyListeners();
    var addedCount = 0;
    try {
      for (final team in pending) {
        final registration = await _registrations.add(teamId: team.id, eventId: eventId);
        _items = [..._items, registration];
        addedCount++;
        notifyListeners();
      }
      return AddAllResult(addedCount: addedCount);
    } catch (error, stackTrace) {
      AppLogger.error('EventTeamsNotifier.addAll', error, stackTrace);
      return AddAllResult(addedCount: addedCount, error: error);
    } finally {
      _isAddingAll = false;
      notifyListeners();
    }
  }

  Future<void> remove(EventRegistration registration) async {
    await _registrations.remove(registration.id);
    _items = _items.where((item) => item.id != registration.id).toList();
    notifyListeners();
  }
}
