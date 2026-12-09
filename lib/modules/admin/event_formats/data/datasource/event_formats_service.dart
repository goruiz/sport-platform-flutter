import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/event_formats/data/models/event_format_model.dart';

/// El CRUD del catálogo de formatos de evento. Cada administrador recibe los de la plataforma y los suyos; editar o borrar uno
/// de la plataforma es un 403 para quien no es el propietario. El backend rechaza con un 400 `IN_USE` borrar uno que un evento usa.
class EventFormatsService {
  final DioClient _client;

  EventFormatsService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<EventFormatModel>> getAll() async {
    final response = await _client.get(ApiEndpoints.eventFormats);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(EventFormatModel.fromJson).toList();
  }

  Future<EventFormatModel> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.eventFormats, data: request);
    return EventFormatModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<EventFormatModel> update(String id, Map<String, dynamic> request) async {
    final response = await _client.put(ApiEndpoints.eventFormatById(id), data: request);
    return EventFormatModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Borrado lógico.
  Future<void> delete(String id) => _client.delete(ApiEndpoints.eventFormatById(id));
}
