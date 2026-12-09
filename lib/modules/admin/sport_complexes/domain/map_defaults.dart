import 'package:sport_platform/modules/admin/sport_complexes/domain/geo_point.dart';

/// Los servicios gratuitos del selector de ubicación y por dónde abre el mapa. Las teselas salen de `AppConfig` (las mismas
/// del mapa de los jugadores); aquí están el buscador de direcciones y los valores propios del selector.
///
/// Nominatim (OpenStreetMap) no pide clave pero sí un uso ligero: una petición por segundo y nada de buscar mientras se
/// escribe, por eso se busca con un botón o con Enter. **Estas peticiones salen hacia un tercero: nunca llevan el token de
/// la sesión.**
class MapDefaults {
  MapDefaults._();

  static const String geocodingBaseUrl = 'https://nominatim.openstreetmap.org';
  static const String searchPath = '/search';
  static const String reversePath = '/reverse';
  static const int searchResultsLimit = 5;

  /// Lo mínimo que separa dos peticiones al buscador (su política de uso).
  static const Duration minRequestInterval = Duration(seconds: 1);
  static const Duration requestTimeout = Duration(seconds: 15);

  /// Dónde abre el mapa mientras no hay un punto elegido: Quito. Cámbialo al área donde están los complejos.
  static const GeoPoint defaultCenter = GeoPoint(latitude: -0.1807, longitude: -78.4678);
  static const double defaultZoom = 12;

  /// El zoom al colocar el mapa sobre un punto (una dirección elegida o un complejo guardado).
  static const double selectedPointZoom = 17;
  static const double maxZoom = 19;

  /// El enlace que abre un punto en el sitio completo de OpenStreetMap.
  static const String externalMapUrlTemplate = 'https://www.openstreetmap.org/?mlat={lat}&mlon={lng}#map=17/{lat}/{lng}';
}
