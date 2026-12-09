import 'package:sport_platform/core/network/json_reader.dart';

/// Una cancha tal como la necesita la pantalla de complejos (que administra las de cada uno).
class ComplexCourtModel {
  final String id;
  final String name;
  final String? description;

  /// Texto libre de dónde está la cancha dentro de su complejo («lado norte»).
  final String? location;

  /// Null en una cancha que no pertenece a ningún complejo: la pantalla las lista aparte para poder darles uno.
  final String? sportComplexId;

  /// El administrador dueño de la cancha; null en lo del propietario de la plataforma.
  final String? organizationId;

  const ComplexCourtModel({
    required this.id,
    required this.name,
    this.description,
    this.location,
    this.sportComplexId,
    this.organizationId,
  });

  factory ComplexCourtModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'cancha');
    return ComplexCourtModel(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      description: reader.optionalString('description'),
      location: reader.optionalString('location'),
      sportComplexId: reader.optionalString('sportComplexId'),
      organizationId: reader.optionalString('organizationId'),
    );
  }
}
