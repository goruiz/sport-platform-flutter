import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/core/utils/date_formatters.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/court_availability_models.dart';

/// Lo que lee la agenda de una cancha: sus horas libres y ocupadas de un día. Los partidos programados se leen con el
/// `MatchesService` de los partidos (`getByCourt`), que es el mismo endpoint.
class CourtAgendaService {
  final DioClient _client;

  CourtAgendaService({DioClient? client}) : _client = client ?? DioClient();

  /// Los tramos libres y ocupados de la cancha en [day]. Una cancha que quien llama no ve es un 404.
  Future<CourtDayAvailability> getAvailability(String courtId, DateTime day) async {
    final response = await _client.get(ApiEndpoints.courtAvailability(courtId), queryParams: {'date': DateFormatters.apiDate(day)});
    return CourtDayAvailability.fromJson(ResponseParser.toMap(response.data));
  }
}
