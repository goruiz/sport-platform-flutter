import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/config/app_config.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/geo_point.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/geocoding_rules.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/map_defaults.dart';

/// La búsqueda de direcciones y la dirección de un punto en un servidor Nominatim (el de OpenStreetMap: gratis y sin clave).
///
/// Usa su propio `Dio` y **no** el `DioClient` de la app: así la petición no lleva el token de la sesión, porque sale hacia
/// un tercero. Espera al menos [MapDefaults.minRequestInterval] entre dos peticiones, que es lo que pide su política de uso.
class GeocodingService {
  final Dio _dio;
  DateTime? _lastRequestAt;

  GeocodingService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: MapDefaults.geocodingBaseUrl,
                connectTimeout: MapDefaults.requestTimeout,
                receiveTimeout: MapDefaults.requestTimeout,
                // Quien sirve las direcciones pide que la app se identifique; un navegador no deja fijar esta cabecera.
                headers: kIsWeb ? null : {'User-Agent': AppConfig.mapUserAgentPackageName},
              ),
            );

  /// Los lugares que coinciden con [query] (una dirección, el nombre de un lugar), los de [nearTo] primero.
  Future<List<GeocodingResult>> search(String query, {required String language, GeoBounds? nearTo}) async {
    await _waitForTurn();
    final response = await _dio.get<dynamic>(
      MapDefaults.searchPath,
      queryParameters: buildSearchParams(query, language: language, nearTo: nearTo),
    );
    final data = response.data;
    return data is List ? toGeocodingResults(data) : const [];
  }

  /// La dirección de un punto, o null si ahí no hay nada.
  Future<String?> reverse(GeoPoint point, {required String language}) async {
    await _waitForTurn();
    final response = await _dio.get<dynamic>(MapDefaults.reversePath, queryParameters: buildReverseParams(point, language));
    final data = response.data;
    return data is Map<String, dynamic> ? toReverseAddress(data) : null;
  }

  /// Reserva el siguiente turno antes de esperar: dos peticiones a la vez quedan separadas, no una sobre otra.
  Future<void> _waitForTurn() async {
    final now = DateTime.now();
    final last = _lastRequestAt;
    final earliest = last == null ? now : last.add(MapDefaults.minRequestInterval);
    final turn = earliest.isAfter(now) ? earliest : now;
    _lastRequestAt = turn;
    final wait = turn.difference(now);
    if (wait > Duration.zero) await Future<void>.delayed(wait);
  }
}
