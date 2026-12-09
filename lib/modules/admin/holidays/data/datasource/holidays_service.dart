import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/holidays/data/models/holiday_model.dart';

/// El CRUD de descansos y feriados. Borrar es lógico y **no mueve** los partidos ya programados ese día.
class HolidaysService {
  final DioClient _client;

  HolidaysService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<HolidayModel>> getAll() async {
    final response = await _client.get(ApiEndpoints.holidays);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(HolidayModel.fromJson).toList();
  }

  Future<HolidayModel> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.holidays, data: request);
    return HolidayModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<HolidayModel> update(String id, Map<String, dynamic> request) async {
    final response = await _client.put(ApiEndpoints.holidayById(id), data: request);
    return HolidayModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<void> delete(String id) => _client.delete(ApiEndpoints.holidayById(id));
}
