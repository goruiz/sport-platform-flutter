import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/competition/data/datasource/competition_data_service.dart';
import 'package:sport_platform/modules/admin/competition/data/models/competition_data.dart';
import 'package:sport_platform/modules/admin/competition/domain/competition_activity.dart';
import 'package:sport_platform/modules/admin/competition/domain/viewer_groups.dart';
import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';

/// Lo que leen juntas las pantallas de solo lectura de Competición y cuándo se leyó. Lo crea cada página en su `State`
/// (nada de esto sobrevive a la pantalla). El reloj se lee **una vez por carga**: todos los «terminó hace 2 horas» de la
/// pantalla se cuentan desde el mismo instante.
class CompetitionStore extends ChangeNotifier {
  final CompetitionDataService _service;

  /// Quien mira es el propietario de la plataforma: ve todo y separado por administrador.
  final bool isPlatformOwner;

  /// La pantalla cuenta lo que pasó en cada evento (equipos, partidos y goles); Rankings solo necesita los eventos.
  final bool withActivity;

  CompetitionStore({required this.isPlatformOwner, required this.withActivity, CompetitionDataService? service})
      : _service = service ?? CompetitionDataService();

  CompetitionData _data = const CompetitionData(events: []);
  Map<String, EventActivity> _activityByEventId = const {};
  DateTime _loadedAt = DateTime.now();
  bool _isLoading = true;
  String? _errorKey;

  CompetitionData get data => _data;
  Map<String, EventActivity> get activityByEventId => _activityByEventId;
  DateTime get loadedAt => _loadedAt;
  bool get isLoading => _isLoading;
  String? get errorKey => _errorKey;

  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      final now = DateTime.now();
      final data = await _service.load(withActivity: withActivity, withOrganizations: isPlatformOwner);
      _data = data;
      _loadedAt = now;
      _activityByEventId = buildActivityByEventId(events: data.events, registrations: data.registrations, matches: data.matches, now: now);
    } catch (error, stackTrace) {
      AppLogger.error('CompetitionStore.load', error, stackTrace);
      // Un refresco que falla deja los números anteriores en pantalla; solo la primera carga muestra el error a pantalla completa.
      _errorKey = LocaleKeys.admin_competition_load_error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Lo mismo que [groupForViewer] con los nombres de organización de esta lectura.
  List<OrganizationGroup<T>> groupItems<T>(List<T> items, String? Function(T item) organizationIdOf) => groupForViewer(
        items: items,
        isPlatformOwner: isPlatformOwner,
        organizationIdOf: organizationIdOf,
        organizationNames: _data.organizationNames,
      );
}
