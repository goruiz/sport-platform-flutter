import 'package:sport_platform/core/network/json_reader.dart';

/// Un rol que se puede dar a una cuenta (`GET /roles`).
class AssignableRoleModel {
  final String id;
  final String name;
  final String? description;

  /// Es el rol del propietario de la plataforma: sus cuentas ven todas las organizaciones, así que ninguna tiene una propia.
  final bool platformOwner;

  const AssignableRoleModel({required this.id, required this.name, this.description, this.platformOwner = false});

  factory AssignableRoleModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'rol');
    return AssignableRoleModel(
      id: reader.requiredString('id'),
      name: reader.textOrEmpty('name'),
      description: reader.optionalString('description'),
      platformOwner: reader.flag('platformOwner'),
    );
  }
}

/// La fila que dice que una cuenta tiene un rol (`/users-roles`): su `id` es lo que hace falta para quitarlo.
class RoleAssignmentModel {
  final String id;
  final String roleId;

  const RoleAssignmentModel({required this.id, required this.roleId});

  factory RoleAssignmentModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'asignación de rol');
    return RoleAssignmentModel(id: reader.requiredString('id'), roleId: reader.requiredString('roleId'));
  }
}
