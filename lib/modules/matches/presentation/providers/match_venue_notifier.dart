import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/courts/data/datasource/court_availability_service.dart';
import 'package:sport_platform/modules/courts/data/datasource/courts_service.dart';
import 'package:sport_platform/modules/courts/data/models/court_model.dart';
import 'package:sport_platform/modules/sport_complexes/data/datasource/sport_complexes_service.dart';
import 'package:sport_platform/modules/sport_complexes/data/models/sport_complex_model.dart';

/// Dónde se juega un partido: su cancha, el complejo con su ubicación y el horario de la cancha ese día. Cada dato se lee por
/// separado: uno que falla solo deja esa línea fuera.
class MatchVenue {
  final String courtName;
  final String? complexName;
  final String? address;
  final double? latitude;
  final double? longitude;

  /// El horario de la cancha («08:00» y «22:00»); null si no se pudo leer.
  final String? opensAt;
  final String? closesAt;

  const MatchVenue({
    required this.courtName,
    this.complexName,
    this.address,
    this.latitude,
    this.longitude,
    this.opensAt,
    this.closesAt,
  });

  bool get hasMapPosition => latitude != null && longitude != null;
  bool get hasOpeningHours => opensAt != null && closesAt != null;

  /// «Complejo Norte · Cancha 2»; sin complejo, solo la cancha.
  String get title => complexName == null ? courtName : '$complexName · $courtName';
}

/// Lee el lugar de un partido a partir de su cancha. Un partido sin cancha no tiene lugar que mostrar.
class MatchVenueNotifier extends ChangeNotifier {
  final CourtsService _courtsService;
  final SportComplexesService _complexesService;
  final CourtAvailabilityService _availabilityService;
  final String? courtId;
  final DateTime matchDate;

  MatchVenueNotifier({
    required CourtsService courtsService,
    required SportComplexesService complexesService,
    required CourtAvailabilityService availabilityService,
    required this.courtId,
    required this.matchDate,
  })  : _courtsService = courtsService,
        _complexesService = complexesService,
        _availabilityService = availabilityService;

  MatchVenue? _venue;
  bool _isDisposed = false;

  /// Null mientras se lee, si el partido no tiene cancha o si no se pudo leer.
  MatchVenue? get venue => _venue;

  Future<void> load() async {
    final id = courtId;
    if (id == null || id.isEmpty) return;
    final court = await _readCourt(id);
    if (court == null) return;
    final results = await Future.wait<Object?>([_readComplex(court.sportComplexId), _readOpeningHours(id)]);
    final complex = results[0] as SportComplexModel?;
    final hours = results[1] as ({String opensAt, String closesAt})?;
    _venue = MatchVenue(
      courtName: court.name,
      complexName: complex?.name ?? court.sportComplexName,
      address: complex?.location,
      latitude: complex?.latitude,
      longitude: complex?.longitude,
      opensAt: hours?.opensAt,
      closesAt: hours?.closesAt,
    );
    if (!_isDisposed) notifyListeners();
  }

  Future<CourtModel?> _readCourt(String id) async {
    try {
      final courts = await _courtsService.getAll();
      for (final court in courts) {
        if (court.id == id) return court;
      }
    } catch (error) {
      AppLogger.warning('MatchVenueNotifier._readCourt', error);
    }
    return null;
  }

  Future<SportComplexModel?> _readComplex(String? complexId) async {
    if (complexId == null) return null;
    try {
      final complexes = await _complexesService.getAll();
      for (final complex in complexes) {
        if (complex.id == complexId) return complex;
      }
    } catch (error) {
      AppLogger.warning('MatchVenueNotifier._readComplex', error);
    }
    return null;
  }

  Future<({String opensAt, String closesAt})?> _readOpeningHours(String id) async {
    try {
      final day = await _availabilityService.getByDay(id, matchDate);
      return (opensAt: day.opensAt, closesAt: day.closesAt);
    } catch (error) {
      AppLogger.warning('MatchVenueNotifier._readOpeningHours', error);
      return null;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
