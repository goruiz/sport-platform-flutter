import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_court_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_model.dart';

/// La clave del «lugar» que no es el id de un complejo: las canchas de un administrador que no pertenecen a ninguno
/// (registradas cuando el complejo era opcional).
const String noComplexPlaceKey = 'no-complex';

/// La clave del grupo del propietario, que no tiene organización.
const String ownerAdministratorKey = 'own';

/// La clave del administrador dueño de algo: el id de su organización o la fija del propietario.
String administratorKeyOf(String? organizationId) => organizationId ?? ownerAdministratorKey;

/// Un complejo con sus canchas, que es una opción del segundo paso de la pantalla. Las canchas de un administrador sin
/// complejo son otro lugar (con [complex] nulo), para que no se pierdan.
class ComplexPlace {
  /// El id del complejo, o [noComplexPlaceKey] para las canchas que no pertenecen a ninguno.
  final String key;

  /// El administrador dueño del lugar; null en lo del propietario.
  final String? organizationId;
  final ComplexModel? complex;

  /// Todas las canchas del lugar, ordenadas por nombre.
  final List<ComplexCourtModel> courts;

  /// El enlace a la posición del complejo en un sitio de mapas completo; null mientras no tiene ubicación.
  final String? mapUrl;

  const ComplexPlace({required this.key, required this.organizationId, required this.complex, required this.courts, required this.mapUrl});

  bool get hasNoComplex => complex == null;

  /// Un complejo registrado antes de que existiera la ubicación: no se puede mostrar en el mapa hasta que la tenga.
  bool get hasNoLocation => complex != null && mapUrl == null;
}

/// Lo que se eligió hasta ahora; null es «todavía no». El administrador solo se elige si es el propietario.
class ComplexBrowseSelection {
  final String? administratorKey;
  final String? placeKey;

  const ComplexBrowseSelection({this.administratorKey, this.placeKey});

  static const ComplexBrowseSelection empty = ComplexBrowseSelection();

  @override
  bool operator ==(Object other) => other is ComplexBrowseSelection && other.administratorKey == administratorKey && other.placeKey == placeKey;

  @override
  int get hashCode => Object.hash(administratorKey, placeKey);
}

/// Un eslabón de las migas de arriba de la lista («Todos los complejos › Liga Norte › Complejo Sur»): tocarlo vuelve a ese
/// paso.
class ComplexBrowseStep {
  final String label;

  /// Lo que se muestra al elegir este paso.
  final ComplexBrowseSelection selection;
  final bool isCurrent;

  const ComplexBrowseStep({required this.label, required this.selection, required this.isCurrent});
}

/// Los pasos de la pantalla, de afuera hacia adentro: de quién son los complejos (solo el propietario), cuál complejo y las
/// canchas de ese complejo.
enum ComplexBrowseLevel { administrators, complexes, courts }
