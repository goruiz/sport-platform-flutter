import 'package:sport_platform/modules/admin/sport_complexes/domain/geo_point.dart';

/// El texto recortado, o null si queda vacío: al crear, lo que no se llena no se envía.
String? _nullIfBlank(String text) {
  final trimmed = text.trim();
  return trimmed.isEmpty ? null : trimmed;
}

Map<String, dynamic> buildCreateComplexRequest({
  required String name,
  required String description,
  required String address,
  required GeoPoint point,
}) =>
    {
      'name': name.trim(),
      'description': _nullIfBlank(description),
      'location': _nullIfBlank(address),
      'latitude': point.latitude,
      'longitude': point.longitude,
    };

/// El update del backend ignora los `null`: la descripción y la dirección se vacían enviando `''`. La ubicación va siempre:
/// el formulario la exige y el backend no deja quitarla una vez puesta.
Map<String, dynamic> buildUpdateComplexRequest({
  required String name,
  required String description,
  required String address,
  required GeoPoint point,
}) =>
    {
      'name': name.trim(),
      'description': description.trim(),
      'location': address.trim(),
      'latitude': point.latitude,
      'longitude': point.longitude,
    };

Map<String, dynamic> buildCreateCourtRequest({
  required String name,
  required String description,
  required String location,
  required String complexId,
}) =>
    {
      'name': name.trim(),
      'description': _nullIfBlank(description),
      'location': _nullIfBlank(location),
      'idSportComplex': complexId,
    };

/// Descripción y ubicación van como texto aunque estén vacías (así se borran). El complejo solo va cuando se le da uno a
/// una cancha que no tenía: el backend no deja sacarla de su complejo, así que una que ya lo tiene se edita, no se mueve.
Map<String, dynamic> buildUpdateCourtRequest({
  required String name,
  required String description,
  required String location,
  String? complexIdToAssign,
}) =>
    {
      'name': name.trim(),
      'description': description.trim(),
      'location': location.trim(),
      if (complexIdToAssign != null && complexIdToAssign.isNotEmpty) 'idSportComplex': complexIdToAssign,
    };
