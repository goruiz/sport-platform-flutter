import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/events/data/datasource/event_registrations_service.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_activity.dart';
import 'package:sport_platform/modules/admin/events/domain/event_progress.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';

/// Lee los equipos y los partidos de todos los eventos a la vez para mostrar cuánto ha avanzado cada uno. El backend no tiene
/// un resumen por evento, así que la pantalla cuenta por su cuenta; esto nunca cambia nada.
class EventActivityService {
  final DioClient _client;
  final EventRegistrationsService _registrations;

  EventActivityService({DioClient? client, EventRegistrationsService? registrations})
      : _client = client ?? DioClient(),
        _registrations = registrations ?? EventRegistrationsService();

  /// Null si cualquiera de las dos lecturas falla: la mitad del cuadro diría «aún no hay partidos» de un evento que los
  /// tiene, así que las tarjetas no muestran avance antes que mostrar uno falso.
  Future<EventActivity?> load() async {
    try {
      final (registrations, matches) = await (_registrations.getAll(), _readMatches()).wait;
      return buildEventActivity(registrations, matches);
    } catch (error) {
      AppLogger.warning('EventActivityService.load', error);
      return null;
    }
  }

  Future<List<MatchModel>> _readMatches() async {
    final response = await _client.get(ApiEndpoints.matchesOfAllEvents);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(MatchModel.fromJson).toList();
  }
}
