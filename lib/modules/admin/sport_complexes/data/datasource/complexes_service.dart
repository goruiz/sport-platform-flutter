import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_model.dart';

/// El CRUD de complejos deportivos. El borrado es lógico y el backend lo rechaza con un 400 `IN_USE` mientras el complejo
/// tenga canchas activas.
class ComplexesService {
  final DioClient _client;

  ComplexesService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<ComplexModel>> getAll() async {
    final response = await _client.get(ApiEndpoints.sportComplexes);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(ComplexModel.fromJson).toList();
  }

  Future<ComplexModel> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.sportComplexes, data: request);
    return ComplexModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<ComplexModel> update(String id, Map<String, dynamic> request) async {
    final response = await _client.put(ApiEndpoints.sportComplexById(id), data: request);
    return ComplexModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<void> delete(String id) => _client.delete(ApiEndpoints.sportComplexById(id));
}
