import 'package:dio/dio.dart';
import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/events/data/models/schedule_config_model.dart';
import 'package:sport_platform/modules/admin/events/data/models/schedule_holiday_model.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';

/// El calendario automático de un evento: cómo se arma (días, hora, duración…) y la generación de los partidos.
class EventScheduleService {
  final DioClient _client;

  EventScheduleService({DioClient? client}) : _client = client ?? DioClient();

  /// La configuración del evento, o null si todavía no se guardó ninguna (el backend responde 404).
  Future<ScheduleConfigModel?> getConfig(String eventId) async {
    try {
      final response = await _client.get(ApiEndpoints.scheduleConfigByEvent(eventId));
      return ScheduleConfigModel.fromJson(ResponseParser.toMap(response.data));
    } on DioException catch (error) {
      if (AdminFailure.of(error).isNotFound) return null;
      rethrow;
    }
  }

  /// El backend reemplaza la configuración entera, por eso [request] lleva también los días sin juego del evento.
  Future<ScheduleConfigModel> saveConfig(String eventId, Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.scheduleConfigByEvent(eventId), data: request);
    return ScheduleConfigModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Programa cada enfrentamiento que aún no se jugó en el primer día válido, omitiendo los feriados. Se puede repetir: los
  /// partidos pendientes se reemplazan y los ya resueltos se conservan.
  Future<GenerateScheduleResult> generate(String eventId) async {
    final response = await _client.post(ApiEndpoints.scheduleGenerateByEvent(eventId));
    return GenerateScheduleResult.fromJson(ResponseParser.toMap(response.data));
  }

  /// Los feriados y descansos registrados; solo se leen para avisar de si hay alguno.
  Future<List<ScheduleHolidayModel>> getHolidays() async {
    final response = await _client.get(ApiEndpoints.holidays);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(ScheduleHolidayModel.fromJson).toList();
  }
}
