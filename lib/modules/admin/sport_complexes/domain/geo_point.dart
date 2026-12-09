/// Una posición en el mapa, en grados decimales (WGS 84, el sistema que usan los mapas web y el backend).
class GeoPoint {
  final double latitude;
  final double longitude;

  const GeoPoint({required this.latitude, required this.longitude});

  @override
  bool operator ==(Object other) => other is GeoPoint && other.latitude == latitude && other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';
}

/// Los límites de las coordenadas y la precisión con que se guardan.
class GeoLimits {
  GeoLimits._();

  static const double maxLatitude = 90;
  static const double maxLongitude = 180;

  /// Seis decimales son unos 0,1 m: más fino de lo que distingue un toque en el mapa y lo bastante corto para leerse.
  static const int coordinateDecimals = 6;

  static const double _fullTurnDegrees = 360;
}

// «-0.1807, -78.4678», «-0.1807 -78.4678» o «(-0.1807; -78.4678)»: lo que muestra un sitio de mapas al copiar un punto.
final RegExp _coordinatesText = RegExp(r'^\s*\(?\s*(-?\d{1,3}(?:\.\d+)?)\s*[,;\s]\s*(-?\d{1,3}(?:\.\d+)?)\s*\)?\s*$');

/// Un mapa desplazado más allá del antimeridiano informa 190° para lo que en realidad es -170°.
double normalizeLongitude(double longitude) {
  final shifted = ((longitude + GeoLimits.maxLongitude) % GeoLimits._fullTurnDegrees + GeoLimits._fullTurnDegrees) %
      GeoLimits._fullTurnDegrees;
  return shifted - GeoLimits.maxLongitude;
}

bool isValidGeoPoint(GeoPoint point) =>
    point.latitude.isFinite &&
    point.longitude.isFinite &&
    point.latitude.abs() <= GeoLimits.maxLatitude &&
    point.longitude.abs() <= GeoLimits.maxLongitude;

/// El punto con la precisión con que se guarda en el backend.
GeoPoint roundGeoPoint(GeoPoint point) {
  final factor = _tenToThe(GeoLimits.coordinateDecimals);
  return GeoPoint(latitude: (point.latitude * factor).round() / factor, longitude: (point.longitude * factor).round() / factor);
}

double _tenToThe(int exponent) {
  var result = 1.0;
  for (var i = 0; i < exponent; i++) {
    result *= 10;
  }
  return result;
}

/// Iguales una vez redondeados a lo guardado: el ruido de decimales del mapa nunca cuenta como un movimiento.
bool areSameGeoPoint(GeoPoint first, GeoPoint second) => roundGeoPoint(first) == roundGeoPoint(second);

/// «-0.180700, -78.467800».
String formatGeoPoint(GeoPoint point) =>
    '${point.latitude.toStringAsFixed(GeoLimits.coordinateDecimals)}, ${point.longitude.toStringAsFixed(GeoLimits.coordinateDecimals)}';

/// Lee coordenadas escritas o pegadas como texto (primero la latitud); null si el texto no es un punto del globo.
GeoPoint? parseGeoPoint(String text) {
  final match = _coordinatesText.firstMatch(text);
  if (match == null) return null;
  final point = GeoPoint(latitude: double.parse(match.group(1)!), longitude: double.parse(match.group(2)!));
  return isValidGeoPoint(point) ? roundGeoPoint(point) : null;
}

/// Rellena los `{lat}` y `{lng}` de la plantilla del enlace a un sitio de mapas.
String buildExternalMapUrl(String template, GeoPoint point) =>
    template.replaceAll('{lat}', '${point.latitude}').replaceAll('{lng}', '${point.longitude}');
