import 'package:de_rebote/core/network/json_reader.dart';

class TeamModel {
  final String id;
  final String name;
  final String? logoUrl;
  final String? categoryId;
  final String? status;

  /// La organización (administrador) a la que pertenece el equipo; null en los del propietario de la plataforma y en un
  /// backend que aún no la manda. Solo la usa la gestión del administrador.
  final String? organizationId;

  /// Queda fuera del total de equipos del plan (se conservan los creados primero): no se puede inscribir en eventos.
  final bool isLockedByPlan;

  const TeamModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.categoryId,
    this.status,
    this.organizationId,
    this.isLockedByPlan = false,
  });

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'equipo');
    return TeamModel(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      logoUrl: reader.optionalString('logoUrl'),
      categoryId: reader.optionalString('categoryId'),
      status: reader.optionalString('status'),
      organizationId: reader.optionalString('organizationId'),
      isLockedByPlan: reader.flag('lockedByPlan'),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        if (logoUrl != null) 'logoUrl': logoUrl,
        if (categoryId != null) 'categoryId': categoryId,
        if (status != null) 'status': status,
      };

  TeamModel copyWith({
    String? id,
    String? name,
    String? logoUrl,
    String? categoryId,
    String? status,
    String? organizationId,
    bool? isLockedByPlan,
  }) =>
      TeamModel(
        id: id ?? this.id,
        name: name ?? this.name,
        logoUrl: logoUrl ?? this.logoUrl,
        categoryId: categoryId ?? this.categoryId,
        status: status ?? this.status,
        organizationId: organizationId ?? this.organizationId,
        isLockedByPlan: isLockedByPlan ?? this.isLockedByPlan,
      );
}
