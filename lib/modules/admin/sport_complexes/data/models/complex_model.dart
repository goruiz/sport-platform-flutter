import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/geo_point.dart';

/// Un complejo deportivo: dónde queda en texto y, si el organizador la marcó, su ubicación exacta en el mapa.
class ComplexModel {
  final String id;
  final String name;
  final String? description;

  /// La dirección o referencia en texto.
  final String? location;

  /// El backend guarda las dos coordenadas o ninguna; los complejos anteriores a la ubicación no tienen.
  final double? latitude;
  final double? longitude;

  /// El administrador (organización) dueño del complejo; null en lo del propietario de la plataforma.
  final String? organizationId;

  const ComplexModel({
    required this.id,
    required this.name,
    this.description,
    this.location,
    this.latitude,
    this.longitude,
    this.organizationId,
  });

  /// La posición en el mapa; null en un complejo registrado antes de que existiera la ubicación.
  GeoPoint? get point => latitude != null && longitude != null ? GeoPoint(latitude: latitude!, longitude: longitude!) : null;

  factory ComplexModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'complejo');
    return ComplexModel(
      id: reader.requiredString('id'),
      name: reader.requiredString('name'),
      description: reader.optionalString('description'),
      location: reader.optionalString('location'),
      latitude: reader.optionalDouble('latitude'),
      longitude: reader.optionalDouble('longitude'),
      organizationId: reader.optionalString('organizationId'),
    );
  }
}
