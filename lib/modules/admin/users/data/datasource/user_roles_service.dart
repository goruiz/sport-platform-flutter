import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/dio_client.dart';
import 'package:sport_platform/core/network/response_parser.dart';
import 'package:sport_platform/modules/admin/users/data/models/assignable_role_model.dart';

/// Los roles que se pueden dar y los que tiene cada cuenta. El backend asigna y quita de a uno.
class UserRolesService {
  final DioClient _client;

  UserRolesService({DioClient? client}) : _client = client ?? DioClient();

  Future<List<AssignableRoleModel>> getRoles() async {
    final response = await _client.get(ApiEndpoints.roles);
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(AssignableRoleModel.fromJson).toList();
  }

  Future<List<RoleAssignmentModel>> getAssignmentsOfUser(String userId) async {
    final response = await _client.get(ApiEndpoints.usersRolesByUser(userId));
    return ResponseParser.toList(response.data).whereType<Map<String, dynamic>>().map(RoleAssignmentModel.fromJson).toList();
  }

  Future<void> assign(String userId, String roleId) => _client.post(ApiEndpoints.usersRoles, data: {'userId': userId, 'roleId': roleId});

  /// Se quita por el id de la **asignación**, no por el del rol.
  Future<void> unassign(String assignmentId) => _client.delete(ApiEndpoints.userRoleAssignmentById(assignmentId));
}
