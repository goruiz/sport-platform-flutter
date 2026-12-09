import 'package:sport_platform/core/network/json_reader.dart';

/// Un permiso de un rol: un nombre que el propietario escribe para decir qué puede hacer el rol. El backend los guarda por
/// rol y nada los consulta todavía para autorizar; lo que cada rol ve lo decide su menú.
class PermissionModel {
  final String id;
  final String name;
  final String roleId;

  const PermissionModel({required this.id, required this.name, required this.roleId});

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'permiso');
    return PermissionModel(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      roleId: reader.requiredString('roleId'),
    );
  }
}
