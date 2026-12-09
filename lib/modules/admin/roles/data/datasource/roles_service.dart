import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/roles/data/models/role_model.dart';

/// Los roles de la plataforma. Leerlos está abierto a los administradores; cambiarlos es solo del propietario (403 para
/// cualquier otro).
class RolesService {
  final DioClient _client;

  RolesService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<RoleModel>> getAll() async {
    final response = await _client.get(ApiEndpoints.roles);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(RoleModel.fromJson).toList();
  }

  /// Un nombre repetido es un 409 sin código en el cuerpo.
  Future<RoleModel> create(String name) async {
    final response = await _client.post(ApiEndpoints.roles, data: {'name': name});
    return RoleModel.fromJson(ResponseParser.toMap(response.data));
  }

  Future<RoleModel> update(String id, String name) async {
    final response = await _client.put(ApiEndpoints.roleById(id), data: {'name': name});
    return RoleModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Borrado lógico. El backend no revisa quién tiene todavía el rol ni toca sus permisos ni su menú: mover antes a esas
  /// cuentas es cosa del propietario.
  Future<void> delete(String id) => _client.delete(ApiEndpoints.roleById(id));
}
