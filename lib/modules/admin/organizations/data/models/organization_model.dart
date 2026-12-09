import 'package:sport_platform/core/network/json_reader.dart';

/// Un cliente de la plataforma (una liga, un estadio, un complejo): sus administradores solo ven y gestionan lo suyo.
class OrganizationModel {
  final String id;
  final String name;
  final String? description;

  /// Texto libre en el backend: `OrganizationStatus.fromApi` dice si la plataforma lo conoce.
  final String? status;

  /// Cuándo se creó; null si el backend no lo manda.
  final DateTime? createdAt;

  const OrganizationModel({required this.id, required this.name, this.description, this.status, this.createdAt});

  factory OrganizationModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'organización');
    return OrganizationModel(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      description: reader.optionalString('description'),
      status: reader.optionalString('status'),
      createdAt: reader.optionalDateTime('createdAt'),
    );
  }
}
