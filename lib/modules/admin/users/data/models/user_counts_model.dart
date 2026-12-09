import 'package:sport_platform/core/network/json_reader.dart';

/// Cuántas cuentas tiene cada pestaña para la búsqueda actual (`GET /users/counts`).
class UserCountsModel {
  final int owners;
  final int admins;
  final int appUsers;

  const UserCountsModel({required this.owners, required this.admins, required this.appUsers});

  factory UserCountsModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'conteo de usuarios');
    return UserCountsModel(
      owners: reader.requiredInt('owners'),
      admins: reader.requiredInt('admins'),
      appUsers: reader.requiredInt('appUsers'),
    );
  }
}
