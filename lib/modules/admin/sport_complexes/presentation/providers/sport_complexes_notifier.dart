import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/services/user_session.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/shared/data/organization_names_service.dart';
import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';
import 'package:sport_platform/modules/admin/shared/domain/pagination.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/datasource/complex_courts_service.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/datasource/complexes_service.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_court_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/models/complex_model.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_browse_rules.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_court_rules.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_limits.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_place.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/complex_place_rules.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/map_defaults.dart';

/// El estado de la pantalla de complejos y canchas: lo que cargó, lo que la persona eligió en el recorrido (administrador,
/// complejo), la búsqueda y las acciones de crear, editar y borrar. Se crea en el `State` de la página.
///
/// Las canchas no se vuelven a leer tras cada cambio: la respuesta del backend se aplica a la lista que ya está.
class SportComplexesNotifier extends ChangeNotifier {
  final ComplexesService _complexesService;
  final ComplexCourtsService _courtsService;
  final OrganizationNamesService _organizations;

  /// Solo el propietario ve los complejos de varios administradores, así que solo él elige primero de quién.
  final bool hasAdministratorStep;

  SportComplexesNotifier({
    ComplexesService? complexes,
    ComplexCourtsService? courts,
    OrganizationNamesService? organizations,
    bool? isPlatformOwner,
  })  : _complexesService = complexes ?? ComplexesService(),
        _courtsService = courts ?? ComplexCourtsService(),
        _organizations = organizations ?? OrganizationNamesService(),
        hasAdministratorStep = isPlatformOwner ?? UserSession.current?.isPlatformOwner == true;

  List<ComplexModel> _complexes = const [];
  List<ComplexCourtModel> _courts = const [];
  Map<String, String> _organizationNames = const {};
  List<ComplexPlace> _allPlaces = const [];
  ComplexBrowseSelection _picked = ComplexBrowseSelection.empty;
  String _searchTerm = '';
  int _complexesPageIndex = 0;
  int _courtsPageIndex = 0;
  bool _isLoading = true;
  String? _errorKey;

  bool get isLoading => _isLoading;

  /// La clave del texto de por qué falló la lectura; null si no falló.
  String? get errorKey => _errorKey;
  String get searchTerm => _searchTerm;
  bool get hasNothingRegistered => !_isLoading && _allPlaces.isEmpty;

  /// Lo elegido que todavía existe: si se borró el complejo abierto, vuelve al paso anterior.
  ComplexBrowseSelection get selection => resolveComplexBrowseSelection(_allPlaces, _picked, hasAdministratorStep: hasAdministratorStep);
  ComplexBrowseLevel get level => getComplexBrowseLevel(selection, hasAdministratorStep: hasAdministratorStep);

  List<ComplexPlace> get _placesInSelection => filterPlacesBySelection(_allPlaces, selection);
  List<ComplexPlace> get _matchingPlaces => filterComplexPlaces(_placesInSelection, _searchTerm);

  /// Las opciones del primer paso (solo el propietario), ya acotadas por la búsqueda.
  List<OrganizationGroup<ComplexPlace>> get administratorGroups => level == ComplexBrowseLevel.administrators
      ? groupByOrganization(items: _matchingPlaces, organizationIdOf: (place) => place.organizationId, organizationNames: _organizationNames)
      : const [];

  /// Las opciones del segundo paso: los complejos del administrador elegido (o todos los del administrador mismo).
  List<ComplexPlace> get placesToPick => level == ComplexBrowseLevel.complexes ? _matchingPlaces : const [];

  /// La página de complejos que se ve; nunca una que ya no existe.
  List<ComplexPlace> get complexesOfPage => paginateItems(placesToPick, pageIndex: complexesPageIndex, pageSize: ComplexLimits.complexesPageSize);
  int get complexesPageIndex => clampPageIndex(_complexesPageIndex, placesToPick.length, ComplexLimits.complexesPageSize);

  /// El complejo cuyas canchas se están viendo.
  ComplexPlace? get selectedPlace => level == ComplexBrowseLevel.courts ? _placesInSelection.firstOrNull : null;
  List<ComplexCourtModel> get visibleCourts {
    final place = selectedPlace;
    return place == null ? const [] : listCourtsOfPlace(place, _searchTerm);
  }

  List<ComplexCourtModel> get courtsOfPage => paginateItems(visibleCourts, pageIndex: courtsPageIndex, pageSize: ComplexLimits.courtsPageSize);
  int get courtsPageIndex => clampPageIndex(_courtsPageIndex, visibleCourts.length, ComplexLimits.courtsPageSize);

  /// Los complejos que se le pueden dar a una cancha que no tiene uno: los del mismo administrador.
  List<ComplexModel> get complexesOfSelectedPlace {
    final organizationId = selectedPlace?.organizationId;
    return _complexes.where((complex) => complex.organizationId == organizationId).toList();
  }

  /// La búsqueda dejó sin nada el paso en que se está (el de las canchas siempre muestra su complejo).
  bool get hasNothingToShow => switch (level) {
        ComplexBrowseLevel.administrators => administratorGroups.isEmpty,
        ComplexBrowseLevel.complexes => placesToPick.isEmpty,
        ComplexBrowseLevel.courts => false,
      };

  /// Cuántas canchas activas tiene un complejo: el borrado se rechaza mientras tenga alguna.
  int courtCountOf(String complexId) => _allPlaces.where((place) => place.key == complexId).firstOrNull?.courts.length ?? 0;

  /// Las migas: la raíz, el administrador elegido y el complejo abierto. [administratorTitle] nombra un grupo (su
  /// organización, «Del propietario»…) y [noComplexLabel] el lugar de las canchas sin complejo.
  List<ComplexBrowseStep> browseSteps({
    required String rootLabel,
    required String Function(OrganizationGroup<ComplexPlace> group) administratorTitle,
    required String noComplexLabel,
  }) {
    final current = selection;
    final administratorGroup = groupByOrganization(
      items: _allPlaces,
      organizationIdOf: (place) => place.organizationId,
      organizationNames: _organizationNames,
    ).where((group) => administratorKeyOf(group.organizationId) == current.administratorKey).firstOrNull;
    final place = _allPlaces
        .where((candidate) => candidate.key == current.placeKey && (current.administratorKey == null || administratorKeyOf(candidate.organizationId) == current.administratorKey))
        .firstOrNull;
    return buildComplexBrowseSteps(
      current,
      rootLabel: rootLabel,
      administratorLabel: administratorGroup == null ? '' : administratorTitle(administratorGroup),
      placeLabel: place?.complex?.name ?? noComplexLabel,
    );
  }

  /// Primera lectura: complejos y canchas y, para el propietario, el nombre de cada administrador (un dato que solo
  /// decora: si falla, las tarjetas dicen «Organización sin nombre»).
  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _complexesService.getAll(),
        _courtsService.getAll(),
        hasAdministratorStep ? _organizations.getNamesById() : Future.value(const <String, String>{}),
      ]);
      _complexes = results[0] as List<ComplexModel>;
      _courts = results[1] as List<ComplexCourtModel>;
      _organizationNames = results[2] as Map<String, String>;
      _refreshPlaces();
    } catch (error, stackTrace) {
      AppLogger.error('SportComplexesNotifier.load', error, stackTrace);
      _errorKey = LocaleKeys.admin_common_load_error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void goToStep(ComplexBrowseSelection selection) {
    _picked = selection;
    _resetPages();
    notifyListeners();
  }

  void pickAdministrator(OrganizationGroup<ComplexPlace> group) => goToStep(ComplexBrowseSelection(administratorKey: administratorKeyOf(group.organizationId)));

  void pickPlace(ComplexPlace place) =>
      goToStep(getSelectionOfPlace(place.key, place.organizationId, hasAdministratorStep: hasAdministratorStep));

  void search(String term) {
    _searchTerm = term;
    _resetPages();
    notifyListeners();
  }

  void goToComplexesPage(int pageIndex) {
    _complexesPageIndex = pageIndex;
    notifyListeners();
  }

  void goToCourtsPage(int pageIndex) {
    _courtsPageIndex = pageIndex;
    notifyListeners();
  }

  /// Crea el complejo y se abre en él, sin una búsqueda que lo esconda: lo que necesita a continuación son canchas. Lanza el
  /// error de la petición para que la hoja lo explique.
  Future<ComplexModel> createComplex(Map<String, dynamic> request) async {
    final created = await _complexesService.create(request);
    _complexes = [..._complexes, created];
    _refreshPlaces();
    _searchTerm = '';
    goToStep(getSelectionOfPlace(created.id, created.organizationId, hasAdministratorStep: hasAdministratorStep));
    return created;
  }

  Future<ComplexModel> updateComplex(String id, Map<String, dynamic> request) async {
    final updated = await _complexesService.update(id, request);
    _complexes = [for (final complex in _complexes) complex.id == id ? updated : complex];
    _refreshPlaces();
    notifyListeners();
    return updated;
  }

  Future<void> deleteComplex(String id) async {
    await _complexesService.delete(id);
    _complexes = _complexes.where((complex) => complex.id != id).toList();
    _refreshPlaces();
    notifyListeners();
  }

  Future<ComplexCourtModel> createCourt(Map<String, dynamic> request) async {
    final created = await _courtsService.create(request);
    _applyCourt(created);
    return created;
  }

  Future<ComplexCourtModel> updateCourt(String id, Map<String, dynamic> request) async {
    final updated = await _courtsService.update(id, request);
    _applyCourt(updated);
    return updated;
  }

  Future<void> deleteCourt(String id) async {
    await _courtsService.delete(id);
    _courts = removeCourt(_courts, id);
    _refreshPlaces();
    notifyListeners();
  }

  void _applyCourt(ComplexCourtModel court) {
    _courts = upsertCourt(_courts, court);
    _refreshPlaces();
    notifyListeners();
  }

  void _refreshPlaces() => _allPlaces = buildComplexPlaces(_complexes, _courts, MapDefaults.externalMapUrlTemplate);

  void _resetPages() {
    _complexesPageIndex = 0;
    _courtsPageIndex = 0;
  }
}
