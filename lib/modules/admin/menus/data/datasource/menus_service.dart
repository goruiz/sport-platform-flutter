import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/menus/data/models/menu_node.dart';
import 'package:sport_platform/modules/admin/menus/data/models/menu_role_models.dart';

/// El menú de la plataforma. Toda escritura es solo del propietario: el backend responde 403 a cualquier otro.
class MenusService {
  final DioClient _client;

  MenusService({DioClient? client}) : _client = client ?? DioClient();

  /// El menú completo en árbol, con las opciones ocultas (no el del usuario en sesión).
  Future<List<MenuNode>> getTree() async {
    final response = await _client.get(ApiEndpoints.menuTree);
    return _parseTree(response.data);
  }

  Future<List<MenuRoleOption>> getRoles() async {
    final response = await _client.get(ApiEndpoints.roles);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(MenuRoleOption.fromJson).toList();
  }

  /// Las asignaciones de todos los roles: sirven para decir quién ve cada opción.
  Future<List<MenuRoleAssignment>> getAssignments() async {
    final response = await _client.get(ApiEndpoints.rolesMenu);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(MenuRoleAssignment.fromJson).toList();
  }

  /// La opción nueva queda al final de su grupo y solo la ve el rol del propietario hasta que «Menú por rol» diga otra cosa.
  Future<MenuNode> create(Map<String, dynamic> request) async {
    final response = await _client.post(ApiEndpoints.menuTree, data: request);
    return MenuNode.fromJson(ResponseParser.toMap(response.data));
  }

  Future<MenuNode> update(String id, Map<String, dynamic> request) async {
    final response = await _client.put(ApiEndpoints.menuById(id), data: request);
    return MenuNode.fromJson(ResponseParser.toMap(response.data));
  }

  /// Pone las opciones listadas, en ese orden, dentro de un padre (o del primer nivel) y responde con **todo el árbol** como
  /// queda. El backend rechaza (400, con el campo y un código) un padre que abre una pantalla, un ciclo o más niveles de los
  /// permitidos.
  Future<List<MenuNode>> reorder({required String? parentId, required List<String> menuIds}) async {
    final response = await _client.put(ApiEndpoints.menuReorder, data: {'idParentMenu': parentId, 'menuIds': menuIds});
    return _parseTree(response.data);
  }

  /// Borrado lógico. El backend lo rechaza (400, el código en `message`) si la opción aún tiene otras dentro o si la
  /// plataforma la necesita.
  Future<void> delete(String id) => _client.delete(ApiEndpoints.menuById(id));

  static List<MenuNode> _parseTree(dynamic raw) =>
      ResponseParser.toList(raw).whereType<Map<String, dynamic>>().map(MenuNode.fromJson).toList();
}
