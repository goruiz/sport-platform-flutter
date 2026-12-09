import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/organizations/data/models/organization_model.dart';

/// El CRUD de organizaciones, solo del propietario de la plataforma (cualquier otra cuenta recibe un 403). El backend rechaza
/// con un 400 `IN_USE` borrar una que aún tiene usuarios, eventos o equipos activos.
class OrganizationsService {
  final DioClient _client;

  OrganizationsService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<OrganizationModel>> getAll() async {
    final response = await _client.get(ApiEndpoints.organizations);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(OrganizationModel.fromJson).toList();
  }

  Future<OrganizationModel> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.organizations, data: request);
    return OrganizationModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<OrganizationModel> update(String id, Map<String, dynamic> request) async {
    final response = await _client.put(ApiEndpoints.organizationById(id), data: request);
    return OrganizationModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Borrado lógico. Suspender la organización (en vez de borrarla) corta el acceso de sus administradores sin tocar sus datos.
  Future<void> delete(String id) => _client.delete(ApiEndpoints.organizationById(id));
}
