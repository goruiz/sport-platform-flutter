import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/core/utils/app_logger.dart';

/// Los nombres de las organizaciones (administradores) por su id, para rotular las secciones del propietario.
///
/// Solo el propietario puede leer `GET /organizations` (un administrador recibe 403 y ni lo necesita: ya recibe solo lo
/// suyo). Es un dato que solo decora, así que si falla devuelve vacío y las secciones dicen «Organización sin nombre».
class OrganizationNamesService {
  final DioClient _client;

  OrganizationNamesService({DioClient? client}) : _client = client ?? DioClient();

  Future<Map<String, String>> getNamesById() async {
    try {
      final response = await _client.get(ApiEndpoints.organizations);
      final rows = ResponseParser.toList(response.data).whereType<Map<String, dynamic>>();
      return {
        for (final row in rows)
          JsonReader(row, resource: 'organización').requiredString('id'): JsonReader(row, resource: 'organización').textOrEmpty('name'),
      };
    } catch (error) {
      AppLogger.warning('OrganizationNamesService.getNamesById', error);
      return const {};
    }
  }
}
