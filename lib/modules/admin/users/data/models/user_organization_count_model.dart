import 'package:sport_platform/core/network/json_reader.dart';

/// Cuántas cuentas de una pestaña tiene una organización (`GET /users/{pestaña}/organization-counts`). Sin organización son
/// las cuentas del propietario.
class UserOrganizationCountModel {
  final String? organizationId;
  final int accounts;

  const UserOrganizationCountModel({required this.organizationId, required this.accounts});

  factory UserOrganizationCountModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'conteo de usuarios por organización');
    return UserOrganizationCountModel(organizationId: reader.optionalString('organizationId'), accounts: reader.requiredInt('accounts'));
  }
}
