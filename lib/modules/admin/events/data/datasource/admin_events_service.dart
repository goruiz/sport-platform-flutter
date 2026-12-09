import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';

/// El CRUD de eventos del administrador. El borrado es lógico y quien no creó el evento (ni es administrador) recibe un
/// 403 `NOT_THE_CREATOR`. No se confunde con `EventService` de los jugadores, que lista por tipo.
class AdminEventsService {
  final DioClient _client;

  AdminEventsService({DioClient? client}) : _client = client ?? DioClient();

  /// Los eventos que ve quien llama: un administrador los de su organización y el propietario todos.
  Future<List<EventModel>> getAll() async {
    final response = await _client.get(ApiEndpoints.events);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(EventModel.fromJson).toList();
  }

  Future<EventModel> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.events, data: request);
    return EventModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<EventModel> update(String id, Map<String, dynamic> request) async {
    final response = await _client.put(ApiEndpoints.eventById(id), data: request);
    return EventModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Borrado lógico: el evento deja de listarse pero su fila sigue en la base.
  Future<void> delete(String id) => _client.delete(ApiEndpoints.eventById(id));
}
