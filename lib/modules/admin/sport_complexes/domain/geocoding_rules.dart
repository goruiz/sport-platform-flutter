import 'package:sport_platform/modules/admin/sport_complexes/domain/geo_point.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/map_defaults.dart';

/// Un lugar que encontró el buscador: su dirección tal como la redacta y su posición.
class GeocodingResult {
  final String displayName;
  final GeoPoint point;

  const GeocodingResult({required this.displayName, required this.point});
}

/// La zona que muestra el mapa; el buscador pone primero los lugares de dentro (no excluye los demás).
class GeoBounds {
  final double south;
  final double west;
  final double north;
  final double east;

  const GeoBounds({required this.south, required this.west, required this.north, required this.east});
}

/// Los campos de una respuesta de Nominatim que se leen; las coordenadas llegan como texto.
class NominatimFields {
  NominatimFields._();

  static const String latitude = 'lat';
  static const String longitude = 'lon';
  static const String displayName = 'display_name';
}

const String _format = 'jsonv2';

/// El zoom 18 pide el edificio o la calle más cercanos: la dirección más precisa que da Nominatim.
const int _reverseZoom = 18;

/// Los parámetros de una búsqueda de direcciones. [nearTo] solo ordena (no excluye otros lugares).
Map<String, String> buildSearchParams(String query, {required String language, GeoBounds? nearTo}) => {
      'q': query.trim(),
      'format': _format,
      'limit': '${MapDefaults.searchResultsLimit}',
      'accept-language': language,
      // Nominatim quiere la caja como oeste,norte,este,sur.
      if (nearTo != null) 'viewbox': [nearTo.west, nearTo.north, nearTo.east, nearTo.south].join(','),
    };

Map<String, String> buildReverseParams(GeoPoint point, String language) => {
      'lat': '${point.latitude}',
      'lon': '${point.longitude}',
      'format': _format,
      'zoom': '$_reverseZoom',
      'accept-language': language,
    };

/// Null si el lugar no trae nombre o posición usables: la lista nunca ofrece algo que no se puede colocar en el mapa.
GeocodingResult? toGeocodingResult(Map<String, dynamic> place) {
  final name = place[NominatimFields.displayName];
  final latitude = double.tryParse('${place[NominatimFields.latitude]}');
  final longitude = double.tryParse('${place[NominatimFields.longitude]}');
  if (name is! String || name.isEmpty || latitude == null || longitude == null) return null;
  final point = GeoPoint(latitude: latitude, longitude: longitude);
  return isValidGeoPoint(point) ? GeocodingResult(displayName: name, point: roundGeoPoint(point)) : null;
}

List<GeocodingResult> toGeocodingResults(List<dynamic> places) =>
    places.whereType<Map<String, dynamic>>().map(toGeocodingResult).whereType<GeocodingResult>().toList();

/// La dirección de una respuesta de `reverse`; sin `display_name` (mar abierto, por ejemplo) no hay dirección.
String? toReverseAddress(Map<String, dynamic> answer) {
  final name = answer[NominatimFields.displayName];
  return name is String && name.isNotEmpty ? name : null;
}
