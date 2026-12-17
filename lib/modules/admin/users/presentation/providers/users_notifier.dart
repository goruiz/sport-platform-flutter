import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/shared/data/admin_failure.dart';
import 'package:sport_platform/modules/admin/shared/data/organization_names_service.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';
import 'package:sport_platform/modules/admin/users/data/datasource/admin_users_service.dart';
import 'package:sport_platform/modules/admin/users/data/datasource/user_roles_service.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/assignable_role_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_counts_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_organization_count_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_organization_browse.dart';
import 'package:sport_platform/modules/admin/users/domain/user_rules.dart';
import 'package:sport_platform/modules/admin/users/domain/user_section.dart';

/// Lo que dejó guardar una cuenta: la cuenta y cuántos cambios de rol no se pudieron aplicar. Los roles se aplican de uno
/// en uno después de guardar la cuenta, así que el guardado **no es transaccional**: la cuenta puede quedar guardada con
/// algún rol sin aplicar, y la pantalla lo dice.
class UserSaveResult {
  final AdminUserModel user;
  final bool wasCreated;
  final int failedRoleChanges;

  /// El motivo del primer cambio de rol que el backend rechazó, si lo dijo con un código que sabemos explicar (el plan no cubre
  /// más administradores): la pantalla lo da en vez del genérico «N cambios de rol sin aplicar». Null si no hubo o no lo dijo.
  final AdminFailure? firstRoleFailure;

  const UserSaveResult({required this.user, required this.wasCreated, required this.failedRoleChanges, this.firstRoleFailure});

  bool get hasFailedRoleChanges => failedRoleChanges > 0;
}

/// Una organización que el propietario puede elegir para una cuenta.
class OrganizationOption {
  final String id;
  final String name;

  const OrganizationOption({required this.id, required this.name});
}

/// El estado de la pantalla de usuarios: la pestaña, la página que el servidor entregó, la búsqueda y los conteos. Se crea
/// en el `State` de la página.
///
/// Una respuesta lenta nunca pisa a una más nueva: cada lectura lleva un número de petición y solo la última se aplica.
class UsersNotifier extends ChangeNotifier {
  final AdminUsersService _users;
  final UserRolesService _roles;
  final OrganizationNamesService _organizations;
  final Duration _searchPause;

  /// Solo el propietario ve la pestaña de propietarios, elige la organización de una cuenta y puede mover cuentas.
  final bool isPlatformOwner;

  UsersNotifier({
    required this.isPlatformOwner,
    AdminUsersService? users,
    UserRolesService? roles,
    OrganizationNamesService? organizations,
    Duration searchPause = UserLimits.searchPause,
  })  : _users = users ?? AdminUsersService(),
        _roles = roles ?? UserRolesService(),
        _organizations = organizations ?? OrganizationNamesService(),
        _searchPause = searchPause,
        sections = UserSection.availableTo(isPlatformOwner: isPlatformOwner) {
    _section = sections.first;
  }

  /// Las pestañas que tiene quien mira, en orden.
  final List<UserSection> sections;

  late UserSection _section;
  int _pageIndex = 0;
  String _typedSearch = '';
  String _appliedSearch = '';
  Timer? _searchTimer;

  /// El propietario lee los administradores y los usuarios de la app separados por organización y puede pasar a la lista entera.
  UsersViewMode _viewMode = UsersViewMode.byOrganization;
  UserOrganizationSelection? _selectedOrganization;
  List<UserOrganizationCountModel>? _organizationCounts;
  bool _isLoadingOrganizations = false;

  PageResult<AdminUserModel>? _page;
  UserCountsModel? _counts;
  List<AssignableRoleModel> _availableRoles = const [];
  Map<String, String> _organizationNames = const {};

  bool _isLoading = true;
  String? _errorKey;
  String? _suspensionBusyUserId;

  int _pageRequestNumber = 0;
  int _countsRequestNumber = 0;
  int _organizationsRequestNumber = 0;
  bool _isDisposed = false;

  UserSection get section => _section;
  int get pageIndex => _pageIndex;
  String get appliedSearch => _appliedSearch;
  PageResult<AdminUserModel>? get page => _page;
  UserCountsModel? get counts => _counts;
  List<AssignableRoleModel> get availableRoles => _availableRoles;
  Map<String, String> get organizationNames => _organizationNames;
  bool get isLoading => _isLoading;

  UsersViewMode get viewMode => _viewMode;
  UserOrganizationSelection? get selectedOrganization => _selectedOrganization;
  bool get isLoadingOrganizations => _isLoadingOrganizations;

  /// Solo el propietario ve varias organizaciones, y solo las pestañas de cuentas que pertenecen a una se pueden separar.
  bool get canSplitByOrganization => isPlatformOwner && _section.splitsByOrganization;
  bool get isBrowsingByOrganization => canSplitByOrganization && _viewMode == UsersViewMode.byOrganization;

  /// El primer paso: las tarjetas de las organizaciones, antes de entrar en una. Mientras tanto no se lee ninguna página.
  bool get isChoosingOrganization => isBrowsingByOrganization && _selectedOrganization == null;

  /// Las tarjetas del primer paso, para la búsqueda aplicada.
  List<UserOrganizationChoice> get organizationChoices =>
      buildOrganizationChoices(counts: _organizationCounts ?? const [], organizationNames: _organizationNames, isSearching: _appliedSearch.isNotEmpty);

  /// La organización en la que arranca una cuenta nueva: aquella en la que está el propietario, si está dentro de una.
  String? get organizationForNewUser => isBrowsingByOrganization ? _selectedOrganization?.organizationId : null;

  /// La clave del texto de por qué falló la lectura de la página; null si no falló.
  String? get errorKey => _errorKey;

  /// La cuenta cuya suspensión se está cambiando: mientras llega la respuesta no se vuelve a tocar.
  String? get suspensionBusyUserId => _suspensionBusyUserId;

  /// Las organizaciones entre las que el propietario elige, por nombre. Vacía para quien no es propietario.
  List<OrganizationOption> get organizationOptions {
    final options = [for (final entry in _organizationNames.entries) OrganizationOption(id: entry.key, name: entry.value)];
    options.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return options;
  }

  /// El número de una pestaña, o null mientras los conteos no llegan (o si fallaron: solo decoran).
  int? countOf(UserSection tab) => _counts == null ? null : tab.countIn(_counts!);

  Future<void> load() async {
    unawaited(_loadLookups());
    unawaited(_loadCounts());
    unawaited(_loadOrganizationCounts());
    await _loadPage();
  }

  /// Vuelve a leer la página **en la que se está** y los conteos (tras guardar o borrar una cuenta).
  Future<void> reload() async {
    unawaited(_loadCounts());
    unawaited(_loadOrganizationCounts());
    await _loadPage();
  }

  void selectSection(UserSection newSection) {
    if (newSection == _section) return;
    _section = newSection;
    _startOverFromTheOrganizations();
  }

  void selectViewMode(UsersViewMode mode) {
    if (mode == _viewMode) return;
    _viewMode = mode;
    _startOverFromTheOrganizations();
  }

  /// Entra en una organización (o en las cuentas del propietario); null vuelve a las tarjetas.
  void selectOrganization(UserOrganizationSelection? selection) {
    if (selection == _selectedOrganization) return;
    _selectedOrganization = selection;
    _page = null;
    _pageIndex = 0;
    unawaited(_loadPage());
  }

  /// Una pestaña o una vista que arranca desde las tarjetas: la organización y la página abiertas eran de la anterior.
  void _startOverFromTheOrganizations() {
    // Se vacía para no enseñar por un instante las filas ni las tarjetas de la pestaña anterior.
    _page = null;
    _organizationCounts = null;
    _selectedOrganization = null;
    _pageIndex = 0;
    unawaited(_loadOrganizationCounts());
    unawaited(_loadPage());
  }

  void goToPage(int pageIndex) {
    if (pageIndex == _pageIndex || pageIndex < 0) return;
    _pageIndex = pageIndex;
    unawaited(_loadPage());
  }

  /// Escribir no pide una página por letra: la búsqueda se aplica cuando la escritura hace una pausa y vuelve a la primera página.
  void search(String text) {
    _typedSearch = text;
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchPause, _applyTypedSearch);
  }

  void _applyTypedSearch() {
    final term = _typedSearch.trim();
    if (term == _appliedSearch) return;
    _appliedSearch = term;
    _pageIndex = 0;
    unawaited(_loadCounts());
    unawaited(_loadOrganizationCounts());
    unawaited(_loadPage());
  }

  Future<void> _loadPage() async {
    final requestNumber = ++_pageRequestNumber;
    _errorKey = null;
    if (isChoosingOrganization) {
      // Elegir una organización no lee ninguna página; subir el número también descarta la que estuviera en camino.
      _isLoading = false;
      _notify();
      return;
    }
    _isLoading = true;
    _notify();
    try {
      final page = await _users.getPage(
        _section,
        page: _pageIndex,
        size: UserLimits.pageSize,
        search: _appliedSearch,
        organization: isBrowsingByOrganization ? _selectedOrganization : null,
      );
      if (requestNumber != _pageRequestNumber) return;
      final fallbackPage = pageToFallBackTo(requestedPage: _pageIndex, returnedRows: page.content.length, totalPages: page.totalPages);
      if (fallbackPage != null) {
        _pageIndex = fallbackPage;
        await _loadPage();
        return;
      }
      _page = page;
    } catch (error, stackTrace) {
      if (requestNumber != _pageRequestNumber) return;
      AppLogger.error('UsersNotifier._loadPage', error, stackTrace);
      _page = null;
      _errorKey = LocaleKeys.admin_users_errors_load;
    } finally {
      if (requestNumber == _pageRequestNumber) {
        _isLoading = false;
        _notify();
      }
    }
  }

  Future<void> _loadCounts() async {
    final requestNumber = ++_countsRequestNumber;
    try {
      final counts = await _users.getCounts(_appliedSearch);
      if (requestNumber == _countsRequestNumber) _counts = counts;
    } catch (error) {
      // Los números solo decoran las pestañas: sin ellos la lista funciona igual.
      AppLogger.warning('UsersNotifier._loadCounts', error);
      if (requestNumber == _countsRequestNumber) _counts = null;
    }
    _notify();
  }

  /// Las tarjetas necesitan cuántas cuentas de la pestaña tiene cada organización, para la misma búsqueda; solo se leen mientras
  /// el propietario separa por organización.
  Future<void> _loadOrganizationCounts() async {
    final requestNumber = ++_organizationsRequestNumber;
    if (!isBrowsingByOrganization) {
      _organizationCounts = null;
      _isLoadingOrganizations = false;
      _notify();
      return;
    }
    _isLoadingOrganizations = true;
    _notify();
    try {
      final counts = await _users.getOrganizationCounts(_section, search: _appliedSearch);
      if (requestNumber == _organizationsRequestNumber) _organizationCounts = counts;
    } catch (error, stackTrace) {
      if (requestNumber != _organizationsRequestNumber) return;
      AppLogger.error('UsersNotifier._loadOrganizationCounts', error, stackTrace);
      _organizationCounts = null;
      _errorKey = LocaleKeys.admin_users_errors_load;
    } finally {
      if (requestNumber == _organizationsRequestNumber) {
        _isLoadingOrganizations = false;
        _notify();
      }
    }
  }

  /// Los roles y las organizaciones sirven al formulario; si fallan se vuelven a pedir al abrirlo ([ensureRolesLoaded]).
  Future<void> _loadLookups() async {
    final names = isPlatformOwner ? await _organizations.getNamesById() : const <String, String>{};
    _organizationNames = names;
    await _tryLoadRoles();
    _notify();
  }

  Future<void> _tryLoadRoles() async {
    try {
      _availableRoles = await _roles.getRoles();
    } catch (error) {
      AppLogger.warning('UsersNotifier._tryLoadRoles', error);
    }
  }

  /// Los roles asignables; si la primera lectura falló vuelve a intentarlo. Lanza si sigue sin poder.
  Future<List<AssignableRoleModel>> ensureRolesLoaded() async {
    if (_availableRoles.isEmpty) _availableRoles = await _roles.getRoles();
    return _availableRoles;
  }

  Future<List<RoleAssignmentModel>> getAssignmentsOf(AdminUserModel user) => _roles.getAssignmentsOfUser(user.id);

  /// Guarda la cuenta (alta si [existing] es null) y aplica sus cambios de rol. Lanza el error de guardar la cuenta, para que el
  /// formulario lo explique; un rol que falla después **no lanza**: se cuenta en el resultado.
  Future<UserSaveResult> saveUser({
    AdminUserModel? existing,
    required Map<String, dynamic> request,
    required Set<String> selectedRoleIds,
    required List<RoleAssignmentModel> currentAssignments,
  }) async {
    final saved = existing == null ? await _users.create(request) : await _users.update(existing.id, request);
    final plan = planRoleChanges(selectedRoleIds: selectedRoleIds, currentAssignments: currentAssignments);
    final roleChanges = await _applyRoleChanges(saved.id, plan);
    unawaited(reload());
    return UserSaveResult(
      user: saved,
      wasCreated: existing == null,
      failedRoleChanges: roleChanges.failed,
      firstRoleFailure: roleChanges.firstFailure,
    );
  }

  /// Uno a uno, y cuenta los que fallan en vez de detenerse en el primero (recuerda por qué falló el primero).
  Future<({int failed, AdminFailure? firstFailure})> _applyRoleChanges(String userId, RoleChangePlan plan) async {
    var failed = 0;
    AdminFailure? firstFailure;
    Future<void> apply(Future<void> Function() change) async {
      try {
        await change();
      } catch (error, stackTrace) {
        AppLogger.error('UsersNotifier._applyRoleChanges', error, stackTrace);
        failed++;
        firstFailure ??= AdminFailure.of(error);
      }
    }

    for (final roleId in plan.roleIdsToAssign) {
      await apply(() => _roles.assign(userId, roleId));
    }
    for (final assignmentId in plan.assignmentIdsToRemove) {
      await apply(() => _roles.unassign(assignmentId));
    }
    return (failed: failed, firstFailure: firstFailure);
  }

  /// Suspende o reactiva la cuenta. La fila cambia con la respuesta del backend, sin releer la página (la respuesta no trae
  /// los roles y la página sí). Lanza el error de la petición.
  Future<void> changeSuspension(AdminUserModel user, {required bool suspended}) async {
    _suspensionBusyUserId = user.id;
    _notify();
    try {
      final updated = await _users.changeSuspension(user.id, suspended: suspended);
      _replaceInPage(updated);
    } finally {
      _suspensionBusyUserId = null;
      _notify();
    }
  }

  void _replaceInPage(AdminUserModel updated) {
    final current = _page;
    if (current == null) return;
    _page = PageResult(
      content: applySuspension(current.content, updated),
      page: current.page,
      size: current.size,
      totalElements: current.totalElements,
      totalPages: current.totalPages,
    );
  }

  /// Borrado físico. Lanza el error de la petición; si sale bien, relee la página actual (y cae en la última si se vació).
  Future<void> delete(AdminUserModel user) async {
    await _users.delete(user.id);
    unawaited(reload());
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
