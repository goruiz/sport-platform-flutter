import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_rules.dart';
import 'package:sport_platform/modules/admin/events/domain/championship_section.dart';
import 'package:sport_platform/modules/events/shared/data/datasource/championship_service.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';

/// El estado de la pestaña «Campeonato» de un evento: el campeonato que dice el backend, la vista elegida y las acciones. Cada
/// acción responde con el campeonato completo y este lo reemplaza sin volver a leerlo. Se crea en el `State` del panel.
class ChampionshipNotifier extends ChangeNotifier {
  final ChampionshipService _service;

  ChampionshipNotifier({ChampionshipService? service}) : _service = service ?? ChampionshipService();

  String? _eventId;
  ChampionshipModel? _championship;
  ChampionshipSection? _pickedSection;
  bool _isLoading = true;
  bool _isBusy = false;
  String? _errorKey;
  bool _isDisposed = false;

  /// Una respuesta lenta de un evento ya dejado nunca pisa la del actual.
  int _loadCounter = 0;

  ChampionshipModel? get championship => _championship;
  bool get isLoading => _isLoading;

  /// Una acción está en vuelo: todos los botones esperan.
  bool get isBusy => _isBusy;

  /// La clave del texto de por qué falló la lectura; null si no falló.
  String? get errorKey => _errorKey;

  /// La vista que se muestra: la que el administrador eligió mientras siga existiendo y, si no, la de por defecto.
  ChampionshipSection? get activeSection {
    final current = _championship;
    return current == null ? null : resolveActiveSection(current, _pickedSection);
  }

  Future<void> load(String eventId) async {
    final loadId = ++_loadCounter;
    if (_eventId != eventId) _pickedSection = null;
    _eventId = eventId;
    _isLoading = true;
    _errorKey = null;
    _championship = null;
    _notify();
    try {
      final loaded = await _service.getByEvent(eventId);
      if (loadId != _loadCounter) return;
      _championship = loaded;
    } catch (error, stackTrace) {
      AppLogger.error('ChampionshipNotifier.load', error, stackTrace);
      if (loadId != _loadCounter) return;
      _errorKey = LocaleKeys.admin_championship_errors_load;
    }
    _isLoading = false;
    _notify();
  }

  void pickSection(ChampionshipSection section) {
    _pickedSection = section;
    _notify();
  }

  /// Genera lo que sigue (el calendario completo o la siguiente ronda). Si el backend lo rechaza, lanza el error para que la
  /// pantalla lo explique.
  Future<void> generateNext() => _run((eventId) => _service.generateNext(eventId));

  Future<void> drawGroups() => _run((eventId) => _service.drawGroups(eventId));

  /// Registra qué equipo avanza de un cruce empatado, en el partido que lo cierra.
  Future<void> chooseAdvancingTeam({required String matchId, required String teamId}) =>
      _run((eventId) => _service.setAdvancingTeam(eventId: eventId, matchId: matchId, teamId: teamId));

  /// Se guardó la configuración del calendario: desde ese momento se pueden generar partidos.
  void markScheduleConfigured() {
    final current = _championship;
    if (current == null) return;
    _championship = current.withScheduleConfigured();
    _notify();
  }

  Future<void> _run(Future<ChampionshipModel> Function(String eventId) request) async {
    final eventId = _eventId;
    if (eventId == null) return;
    _isBusy = true;
    _notify();
    try {
      final result = await request(eventId);
      if (_eventId == eventId) _championship = result;
    } finally {
      _isBusy = false;
      _notify();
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
