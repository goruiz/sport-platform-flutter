import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/menus/data/models/menu_role_models.dart';

/// Guarda qué opciones del menú ve un rol. Es solo del propietario (403 para cualquier otro). Leer el menú y los roles lo
/// hace el servicio de la pantalla «Menús», que ya sabe hacerlo.
class RoleMenusService {
  final DioClient _client;

  RoleMenusService({DioClient? client}) : _client = client ?? DioClient();

  /// Fija de una vez qué opciones ve el rol: las de [menuIds] y ninguna más. El rol del propietario siempre recibe todas las
  /// activas. Responde con las asignaciones de ese rol y rechaza (400, `data: {menuIds: OWNER_ONLY_MENU}`) una opción
  /// exclusiva del propietario pedida para otro rol.
  Future<List<MenuRoleAssignment>> saveRoleMenus({required String roleId, required List<String> menuIds}) async {
    final response = await _client.put(ApiEndpoints.rolesMenuByRole(roleId), data: {'menuIds': menuIds});
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(MenuRoleAssignment.fromJson).toList();
  }
}
