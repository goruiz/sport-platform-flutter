import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_court_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_court_rules.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_place.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/geo_point.dart';
import 'package:sport_platform/core/utils/text_folding.dart';

/// Un lugar por complejo, con sus canchas, más uno por administrador para las canchas sin complejo (así se siguen
/// encontrando y se les puede dar uno). Las canchas van por nombre; los lugares también, y el de las canchas sin complejo
/// después de los complejos.
List<ComplexPlace> buildComplexPlaces(List<ComplexModel> complexes, List<ComplexCourtModel> courts, String externalMapUrlTemplate) {
  final courtsByComplexId = <String, List<ComplexCourtModel>>{};
  final courtsWithoutComplexByOrganizationId = <String?, List<ComplexCourtModel>>{};

  for (final court in [...courts]..sort(compareCourtsByName)) {
    final complexId = court.sportComplexId;
    if (complexId != null && complexId.isNotEmpty) {
      courtsByComplexId.putIfAbsent(complexId, () => []).add(court);
    } else {
      courtsWithoutComplexByOrganizationId.putIfAbsent(court.organizationId, () => []).add(court);
    }
  }

  final complexPlaces = [
    for (final complex in complexes)
      ComplexPlace(
        key: complex.id,
        organizationId: complex.organizationId,
        complex: complex,
        courts: courtsByComplexId[complex.id] ?? const [],
        mapUrl: complex.point == null ? null : buildExternalMapUrl(externalMapUrlTemplate, complex.point!),
      ),
  ];
  final placesWithoutComplex = [
    for (final entry in courtsWithoutComplexByOrganizationId.entries)
      ComplexPlace(key: noComplexPlaceKey, organizationId: entry.key, complex: null, courts: entry.value, mapUrl: null),
  ];
  return [...complexPlaces, ...placesWithoutComplex]..sort(comparePlacesByName);
}

/// Por nombre del complejo; el lugar de las canchas sin complejo va después de los complejos.
int comparePlacesByName(ComplexPlace first, ComplexPlace second) {
  final firstComplex = first.complex;
  final secondComplex = second.complex;
  if (firstComplex == null || secondComplex == null) {
    return (firstComplex == null ? 1 : 0).compareTo(secondComplex == null ? 1 : 0);
  }
  return foldForComparison(firstComplex.name).compareTo(foldForComparison(secondComplex.name));
}

/// Cuántos complejos son los lugares (el de las canchas sin complejo no es uno).
int countComplexes(List<ComplexPlace> places) => places.where((place) => place.complex != null).length;

int countCourts(List<ComplexPlace> places) => places.fold(0, (total, place) => total + place.courts.length);

/// Un lugar coincide con la búsqueda si su complejo (nombre, dirección, descripción) o alguna de sus canchas coincide.
List<ComplexPlace> filterComplexPlaces(List<ComplexPlace> places, String searchTerm) => places
    .where((place) => _doesComplexMatch(place, searchTerm) || place.courts.any((court) => _doesCourtMatch(court, searchTerm)))
    .toList();

/// Las canchas de un lugar que la búsqueda deja: todas si coincide el propio complejo (buscar «Norte» dentro de «Complejo
/// Norte» no esconde sus canchas) y, si no, solo las que coinciden. Devuelve una lista nueva.
List<ComplexCourtModel> listCourtsOfPlace(ComplexPlace place, String searchTerm) =>
    _doesComplexMatch(place, searchTerm) ? [...place.courts] : place.courts.where((court) => _doesCourtMatch(court, searchTerm)).toList();

bool _doesComplexMatch(ComplexPlace place, String searchTerm) {
  final complex = place.complex;
  return complex != null && matchesSearch(searchTerm, [complex.name, complex.location, complex.description]);
}

bool _doesCourtMatch(ComplexCourtModel court, String searchTerm) => matchesSearch(searchTerm, [court.name, court.location, court.description]);
