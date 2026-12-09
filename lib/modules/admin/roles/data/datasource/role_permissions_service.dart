import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/roles/data/models/permission_model.dart';

/// Los permisos de todos los roles. Cambiarlos es solo del propietario (403 para cualquier otro).
class RolePermissionsService {
  final DioClient _client;

  RolePermissionsService({DioClient? client}) : _client = client ?? DioClient();

  /// Todos los permisos activos de todos los roles: la pantalla los guarda juntos para contar los de cada rol.
  Future<List<PermissionModel>> getAll() async {
    final response = await _client.get(ApiEndpoints.permissions);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(PermissionModel.fromJson).toList();
  }

  Future<PermissionModel> create({required String name, required String roleId}) async {
    final response = await _client.post(ApiEndpoints.permissions, data: {'name': name, 'roleId': roleId});
    return PermissionModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// El backend también cambia un permiso de rol con `roleId`; la app solo lo renombra.
  Future<PermissionModel> rename(String id, String name) async {
    final response = await _client.put(ApiEndpoints.permissionById(id), data: {'name': name});
    return PermissionModel.fromJson(ResponseParser.toMap(response.data));
  }

  /// Borrado lógico: el permiso deja de listarse.
  Future<void> delete(String id) => _client.delete(ApiEndpoints.permissionById(id));
}
