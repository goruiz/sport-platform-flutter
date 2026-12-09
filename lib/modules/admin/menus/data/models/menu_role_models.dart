import 'package:sport_platform/core/network/json_reader.dart';

/// Un rol tal como lo describe `GET /roles`, para las dos pantallas que reparten el menú entre roles.
class MenuRoleOption {
  final String id;
  final String name;
  final String? description;

  /// El rol del propietario de la plataforma: ve siempre todas las opciones activas.
  final bool platformOwner;

  const MenuRoleOption({required this.id, required this.name, this.description, this.platformOwner = false});

  factory MenuRoleOption.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'rol');
    return MenuRoleOption(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      description: reader.optionalString('description'),
      platformOwner: reader.flag('platformOwner'),
    );
  }
}

/// Si un rol ve una opción del menú (`GET /roles-menu`): `visible` es la única marca que el backend aplica hoy.
class MenuRoleAssignment {
  final String roleId;
  final String menuId;
  final bool? visible;

  const MenuRoleAssignment({required this.roleId, required this.menuId, this.visible});

  factory MenuRoleAssignment.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'asignación del menú');
    return MenuRoleAssignment(
      roleId: reader.requiredString('roleId'),
      menuId: reader.requiredString('menuId'),
      visible: json['visible'] is bool ? json['visible'] as bool : null,
    );
  }
}
