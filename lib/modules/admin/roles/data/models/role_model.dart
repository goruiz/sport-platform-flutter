import 'package:sport_platform/core/network/json_reader.dart';

/// Un rol de la plataforma (`GET /roles`): lo que una cuenta tiene para ver su parte del menú.
class RoleModel {
  final String id;
  final String name;
  final String? description;

  /// El rol del propietario de la plataforma: el único que ve las pantallas exclusivas suyas, y el backend lo mantiene así.
  final bool platformOwner;
  final DateTime? createdAt;

  const RoleModel({required this.id, required this.name, this.description, this.platformOwner = false, this.createdAt});

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'rol');
    return RoleModel(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      description: reader.optionalString('description'),
      platformOwner: reader.flag('platformOwner'),
      createdAt: reader.optionalDateTime('createdAt'),
    );
  }
}
