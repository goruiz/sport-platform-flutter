import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/teams/data/datasource/team_join_code_service.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_join_code_model.dart';

/// El estado de la hoja del código de un equipo: el código que tiene (se lee al abrirse) y las acciones de generar uno
/// nuevo y de desactivarlo. Se crea en el `State` de la hoja.
class TeamJoinCodeNotifier extends ChangeNotifier {
  final String teamId;
  final TeamJoinCodeService _service;

  TeamJoinCodeNotifier({required this.teamId, TeamJoinCodeService? service}) : _service = service ?? TeamJoinCodeService();

  String? _joinCode;
  bool _isLoading = true;
  bool _isWorking = false;
  String? _errorKey;

  bool get isLoading => _isLoading;

  /// Se está cambiando el código: los dos botones esperan.
  bool get isWorking => _isWorking;
  String? get errorKey => _errorKey;

  /// El código en pantalla: el que se leyó, hasta que se reemplaza o se desactiva desde aquí. Null si no hay.
  String? get joinCode => _joinCode;
  bool get hasCode => _joinCode != null && _joinCode!.isNotEmpty;

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      _joinCode = (await _service.get(teamId)).joinCode;
    } catch (error, stackTrace) {
      AppLogger.error('TeamJoinCodeNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_teams_join_code_load_error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Le da al equipo un código, o uno nuevo si ya tenía (el anterior deja de funcionar). Lanza el error de la petición.
  Future<void> generate() => _change(() => _service.generate(teamId));

  /// Nadie puede entrar con el código a partir de ahora. Lanza el error de la petición.
  Future<void> disable() => _change(() => _service.disable(teamId));

  Future<void> _change(Future<TeamJoinCodeModel> Function() request) async {
    _isWorking = true;
    notifyListeners();
    try {
      _joinCode = (await request()).joinCode;
    } finally {
      _isWorking = false;
      notifyListeners();
    }
  }
}
