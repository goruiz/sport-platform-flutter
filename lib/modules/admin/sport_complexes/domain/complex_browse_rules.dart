import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_place.dart';

/// Dónde está quien mira, según lo que eligió: el primer paso solo existe si [hasAdministratorStep] (el propietario).
ComplexBrowseLevel getComplexBrowseLevel(ComplexBrowseSelection selection, {required bool hasAdministratorStep}) {
  if (selection.placeKey != null) return ComplexBrowseLevel.courts;
  return hasAdministratorStep && selection.administratorKey == null ? ComplexBrowseLevel.administrators : ComplexBrowseLevel.complexes;
}

/// Lo elegido menos lo que ya no existe (se le dio complejo a la última cancha sin él, o se borró el complejo): la pantalla
/// cae entonces al paso anterior en vez de enseñar una lista vacía que nadie eligió.
ComplexBrowseSelection resolveComplexBrowseSelection(
  List<ComplexPlace> places,
  ComplexBrowseSelection selection, {
  required bool hasAdministratorStep,
}) {
  final administratorKey = hasAdministratorStep && places.any((place) => administratorKeyOf(place.organizationId) == selection.administratorKey)
      ? selection.administratorKey
      : null;
  final placesOfAdministrator = filterPlacesBySelection(places, ComplexBrowseSelection(administratorKey: administratorKey));
  final canPickPlace = !hasAdministratorStep || administratorKey != null;
  final placeKey = canPickPlace && placesOfAdministrator.any((place) => place.key == selection.placeKey) ? selection.placeKey : null;
  return ComplexBrowseSelection(administratorKey: administratorKey, placeKey: placeKey);
}

List<ComplexPlace> filterPlacesBySelection(List<ComplexPlace> places, ComplexBrowseSelection selection) => places
    .where(
      (place) =>
          (selection.administratorKey == null || administratorKeyOf(place.organizationId) == selection.administratorKey) &&
          (selection.placeKey == null || place.key == selection.placeKey),
    )
    .toList();

/// Dónde vive un complejo recién creado, para que la pantalla se abra en él.
ComplexBrowseSelection getSelectionOfPlace(String placeKey, String? organizationId, {required bool hasAdministratorStep}) =>
    ComplexBrowseSelection(administratorKey: hasAdministratorStep ? administratorKeyOf(organizationId) : null, placeKey: placeKey);

/// Las migas de arriba de la lista: siempre la raíz («Todos los complejos») y un eslabón por cada cosa elegida; el último
/// es donde se está.
List<ComplexBrowseStep> buildComplexBrowseSteps(
  ComplexBrowseSelection selection, {
  required String rootLabel,
  required String administratorLabel,
  required String placeLabel,
}) {
  final steps = <({String label, ComplexBrowseSelection selection})>[
    (label: rootLabel, selection: ComplexBrowseSelection.empty),
    if (selection.administratorKey != null)
      (label: administratorLabel, selection: ComplexBrowseSelection(administratorKey: selection.administratorKey)),
    if (selection.placeKey != null) (label: placeLabel, selection: selection),
  ];
  return [
    for (var index = 0; index < steps.length; index++)
      ComplexBrowseStep(label: steps[index].label, selection: steps[index].selection, isCurrent: index == steps.length - 1),
  ];
}

/// El paso al que lleva «Atrás»: el penúltimo eslabón de las migas; null si ya se está en la raíz.
ComplexBrowseSelection? previousStepOf(List<ComplexBrowseStep> steps) => steps.length < 2 ? null : steps[steps.length - 2].selection;
