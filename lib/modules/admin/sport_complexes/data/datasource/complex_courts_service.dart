import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_court_model.dart';

/// El CRUD de canchas, usado aquí para agregar, editar y quitar las de un complejo. El borrado es lógico y los partidos ya
/// programados en la cancha conservan su id.
class ComplexCourtsService {
  final DioClient _client;

  ComplexCourtsService({DioClient? client}) : _client = client ?? DioClient();

  /// Todas las canchas activas: la pantalla las guarda para contarlas por complejo y listar las que no tienen uno.
  Future<List<ComplexCourtModel>> getAll() async {
    final response = await _client.get(ApiEndpoints.courts);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(ComplexCourtModel.fromJson).toList();
  }

  Future<ComplexCourtModel> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.courts, data: request);
    return ComplexCourtModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<ComplexCourtModel> update(String id, Map<String, dynamic> request) async {
    final response = await _client.put(ApiEndpoints.courtById(id), data: request);
    return ComplexCourtModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<void> delete(String id) => _client.delete(ApiEndpoints.courtById(id));
}
