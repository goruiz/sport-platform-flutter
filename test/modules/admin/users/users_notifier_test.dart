import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/shared/data/organization_names_service.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';
import 'package:sport_platform/modules/admin/users/data/datasource/admin_users_service.dart';
import 'package:sport_platform/modules/admin/users/data/datasource/user_roles_service.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/assignable_role_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_counts_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_organization_count_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_organization_browse.dart';
import 'package:sport_platform/modules/admin/users/domain/user_section.dart';
import 'package:sport_platform/modules/admin/users/presentation/providers/users_notifier.dart';

class _PageCall {
  final UserSection section;
  final int page;
  final String search;
  final UserOrganizationSelection? organization;
  final Completer<PageResult<AdminUserModel>> completer = Completer();

  _PageCall(this.section, this.page, this.search, this.organization);
}

/// Un servicio de usuarios que no sale a la red: cada lectura de página queda esperando a que el test la responda.
class _FakeUsersService extends AdminUsersService {
  final List<_PageCall> pageCalls = [];
  final List<String> countSearches = [];
  final List<String> createdEmails = [];
  final List<({UserSection section, String search})> organizationCountCalls = [];
  List<UserOrganizationCountModel> organizationCounts = const [];

  @override
  Future<PageResult<AdminUserModel>> getPage(
    UserSection section, {
    required int page,
    required int size,
    required String search,
    UserOrganizationSelection? organization,
  }) {
    final call = _PageCall(section, page, search, organization);
    pageCalls.add(call);
    return call.completer.future;
  }

  @override
  Future<List<UserOrganizationCountModel>> getOrganizationCounts(UserSection section, {required String search}) async {
    organizationCountCalls.add((section: section, search: search));
    return organizationCounts;
  }

  @override
  Future<UserCountsModel> getCounts(String search) async {
    countSearches.add(search);
    return const UserCountsModel(owners: 1, admins: 2, appUsers: 3);
  }

  @override
  Future<AdminUserModel> create(Map<String, dynamic> request) async {
    createdEmails.add(request['email'] as String);
    return AdminUserModel(id: 'new', email: request['email'] as String);
  }
}

class _FakeOrganizationNames extends OrganizationNamesService {
  final Map<String, String> names;

  _FakeOrganizationNames(this.names);

  @override
  Future<Map<String, String>> getNamesById() async => names;
}

class _FakeRolesService extends UserRolesService {
  final Set<String> failingRoleIds;

  /// Los roles que el backend rechaza porque el plan no cubre más administradores.
  final Set<String> planLimitRoleIds;
  final List<String> assigned = [];

  _FakeRolesService({this.failingRoleIds = const {}, this.planLimitRoleIds = const {}});

  @override
  Future<List<AssignableRoleModel>> getRoles() async => const [AssignableRoleModel(id: 'r1', name: 'Rol')];

  @override
  Future<void> assign(String userId, String roleId) async {
    if (planLimitRoleIds.contains(roleId)) {
      throw DioException(
        requestOptions: RequestOptions(path: '/users-roles'),
        response: Response(requestOptions: RequestOptions(path: '/users-roles'), statusCode: 400, data: {'message': 'PLAN_ADMIN_LIMIT_REACHED'}),
      );
    }
    if (failingRoleIds.contains(roleId)) throw StateError('falló $roleId');
    assigned.add(roleId);
  }
}

PageResult<AdminUserModel> _page(List<String> emails, {int page = 0, int totalPages = 1, int total = 0}) => PageResult(
      content: [for (final email in emails) AdminUserModel(id: email, email: email)],
      page: page,
      size: 20,
      totalElements: total == 0 ? emails.length : total,
      totalPages: totalPages,
    );

UsersNotifier _notifier(_FakeUsersService users, {bool isOwner = false, _FakeRolesService? roles}) => UsersNotifier(
      isPlatformOwner: isOwner,
      users: users,
      roles: roles ?? _FakeRolesService(),
      searchPause: const Duration(milliseconds: 20),
    );

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 60));

void main() {
  test('quien no es propietario no tiene la pestaña de propietarios y arranca en administradores', () {
    final notifier = _notifier(_FakeUsersService());
    addTearDown(notifier.dispose);
    expect(notifier.sections, [UserSection.admins, UserSection.appUsers]);
    expect(notifier.section, UserSection.admins);
  });

  test('una respuesta lenta nunca pisa a una más nueva', () async {
    final users = _FakeUsersService();
    final notifier = _notifier(users);
    addTearDown(notifier.dispose);

    final firstLoad = notifier.load();
    notifier.selectSection(UserSection.appUsers);
    expect(users.pageCalls.length, 2);

    users.pageCalls[1].completer.complete(_page(['app@correo.com']));
    await _settle();
    users.pageCalls[0].completer.complete(_page(['admin@correo.com']));
    await firstLoad;

    expect(notifier.page!.content.single.email, 'app@correo.com');
    expect(notifier.isLoading, isFalse);
  });

  test('buscar espera la pausa, envía una sola petición y vuelve a la primera página', () async {
    final users = _FakeUsersService();
    final notifier = _notifier(users);
    addTearDown(notifier.dispose);
    final load = notifier.load();
    users.pageCalls.single.completer.complete(_page(['a'], totalPages: 3, total: 50));
    await load;
    notifier.goToPage(2);
    users.pageCalls.last.completer.complete(_page(['b'], page: 2, totalPages: 3, total: 50));
    await _settle();
    final callsBeforeSearch = users.pageCalls.length;

    notifier.search('ga');
    notifier.search('garcia');
    notifier.search('garcia lopez');
    await _settle();

    expect(users.pageCalls.length, callsBeforeSearch + 1);
    expect(users.pageCalls.last.search, 'garcia lopez');
    expect(users.pageCalls.last.page, 0);
    expect(users.countSearches.last, 'garcia lopez');
  });

  test('si la página pedida ya no existe, cae en la última que sí', () async {
    final users = _FakeUsersService();
    final notifier = _notifier(users);
    addTearDown(notifier.dispose);
    final load = notifier.load();
    users.pageCalls.single.completer.complete(_page(['a'], totalPages: 3, total: 41));
    await load;

    notifier.goToPage(2);
    users.pageCalls.last.completer.complete(_page([], page: 2, totalPages: 2, total: 40));
    await _settle();

    expect(users.pageCalls.last.page, 1);
    users.pageCalls.last.completer.complete(_page(['x'], page: 1, totalPages: 2, total: 40));
    await _settle();
    expect(notifier.pageIndex, 1);
    expect(notifier.page!.content.single.email, 'x');
  });

  test('un fallo al leer la página deja el aviso y sin filas', () async {
    final users = _FakeUsersService();
    final notifier = _notifier(users);
    addTearDown(notifier.dispose);
    final load = notifier.load();
    users.pageCalls.single.completer.completeError(StateError('sin red'));
    await load;
    expect(notifier.errorKey, isNotNull);
    expect(notifier.page, isNull);
    expect(notifier.isLoading, isFalse);
  });

  test('guardar informa de los roles que no se pudieron aplicar sin perder la cuenta', () async {
    final users = _FakeUsersService();
    final roles = _FakeRolesService(failingRoleIds: {'r2'});
    final notifier = _notifier(users, roles: roles);
    addTearDown(notifier.dispose);

    final result = await notifier.saveUser(
      request: {'email': 'nuevo@correo.com'},
      selectedRoleIds: {'r1', 'r2'},
      currentAssignments: const [],
    );

    expect(result.wasCreated, isTrue);
    expect(result.user.id, 'new');
    expect(result.failedRoleChanges, 1);
    expect(roles.assigned, ['r1']);
    expect(users.createdEmails, ['nuevo@correo.com']);
  });
  test('un rol que el plan no deja asignar se guarda como rechazo con su motivo, sin perder la cuenta', () async {
    final users = _FakeUsersService();
    final notifier = _notifier(users, roles: _FakeRolesService(planLimitRoleIds: {'admin'}));
    addTearDown(notifier.dispose);

    final result = await notifier.saveUser(
      request: {'email': 'nuevo@correo.com'},
      selectedRoleIds: {'admin'},
      currentAssignments: const [],
    );

    expect(result.wasCreated, isTrue);
    expect(result.failedRoleChanges, 1);
    expect(result.firstRoleFailure?.messageCode, 'PLAN_ADMIN_LIMIT_REACHED');
  });

  group('el propietario separado por organización', () {
    const north = UserOrganizationSelection('org-norte');

    _FakeUsersService usersWithTwoOrganizations() => _FakeUsersService()
      ..organizationCounts = const [
        UserOrganizationCountModel(organizationId: 'org-norte', accounts: 4),
        UserOrganizationCountModel(organizationId: null, accounts: 1),
      ];

    UsersNotifier ownerNotifier(_FakeUsersService users) => UsersNotifier(
          isPlatformOwner: true,
          users: users,
          roles: _FakeRolesService(),
          organizations: _FakeOrganizationNames(const {'org-norte': 'Liga Norte', 'org-sur': 'Liga Sur'}),
          searchPause: const Duration(milliseconds: 20),
        );

    test('arranca en las tarjetas de las organizaciones y no lee ninguna página', () async {
      final users = usersWithTwoOrganizations();
      final notifier = ownerNotifier(users);
      addTearDown(notifier.dispose);

      notifier.selectSection(UserSection.admins);
      users.pageCalls.clear();
      await notifier.load();
      await _settle();

      expect(notifier.isChoosingOrganization, isTrue);
      expect(users.pageCalls, isEmpty);
      expect(users.organizationCountCalls.last.section, UserSection.admins);
      expect([for (final choice in notifier.organizationChoices) (choice.organizationId, choice.accounts)], [
        ('org-norte', 4),
        ('org-sur', 0),
        (null, 1),
      ]);
    });

    test('entrar en una organización lee sus cuentas con ese filtro y volver deja otra vez las tarjetas', () async {
      final users = usersWithTwoOrganizations();
      final notifier = ownerNotifier(users);
      addTearDown(notifier.dispose);
      notifier.selectSection(UserSection.admins);
      await notifier.load();
      await _settle();
      users.pageCalls.clear();

      notifier.selectOrganization(north);
      expect(users.pageCalls.single.organization, north);
      users.pageCalls.single.completer.complete(_page(['ana@norte.com']));
      await _settle();
      expect(notifier.isChoosingOrganization, isFalse);
      expect(notifier.page!.content.single.email, 'ana@norte.com');
      expect(notifier.organizationForNewUser, 'org-norte');

      notifier.selectOrganization(null);
      await _settle();
      expect(notifier.isChoosingOrganization, isTrue);
      expect(notifier.organizationForNewUser, isNull);
    });

    test('«Todas» lee la lista entera, sin filtro ni conteos por organización', () async {
      final users = usersWithTwoOrganizations();
      final notifier = ownerNotifier(users);
      addTearDown(notifier.dispose);
      notifier.selectSection(UserSection.admins);
      await notifier.load();
      await _settle();
      final countCallsBefore = users.organizationCountCalls.length;
      users.pageCalls.clear();

      notifier.selectViewMode(UsersViewMode.all);

      expect(users.pageCalls.single.organization, isNull);
      expect(notifier.isChoosingOrganization, isFalse);
      await _settle();
      expect(users.organizationCountCalls.length, countCallsBefore);
    });

    test('cambiar de pestaña vuelve a las tarjetas aunque hubiera entrado en una organización', () async {
      final users = usersWithTwoOrganizations();
      final notifier = ownerNotifier(users);
      addTearDown(notifier.dispose);
      notifier.selectSection(UserSection.admins);
      await notifier.load();
      notifier.selectOrganization(north);

      notifier.selectSection(UserSection.appUsers);
      await _settle();

      expect(notifier.selectedOrganization, isNull);
      expect(notifier.isChoosingOrganization, isTrue);
      expect(users.organizationCountCalls.last.section, UserSection.appUsers);
    });

    test('la pestaña de propietarios no se separa: sus cuentas no son de ninguna organización', () async {
      final users = usersWithTwoOrganizations();
      final notifier = ownerNotifier(users);
      addTearDown(notifier.dispose);

      final load = notifier.load();

      expect(notifier.section, UserSection.owners);
      expect(notifier.canSplitByOrganization, isFalse);
      expect(users.pageCalls.single.organization, isNull);
      users.pageCalls.single.completer.complete(_page(['dueno@correo.com']));
      await load;
    });

    test('buscar repite los conteos con la búsqueda y solo deja las organizaciones con coincidencias', () async {
      final users = usersWithTwoOrganizations();
      final notifier = ownerNotifier(users);
      addTearDown(notifier.dispose);
      notifier.selectSection(UserSection.admins);
      await notifier.load();
      await _settle();
      users.organizationCounts = const [UserOrganizationCountModel(organizationId: 'org-norte', accounts: 1)];

      notifier.search('ana');
      await _settle();

      expect(users.organizationCountCalls.last.search, 'ana');
      expect([for (final choice in notifier.organizationChoices) choice.organizationId], ['org-norte']);
    });
  });

  test('quien no es propietario nunca separa por organización', () async {
    final users = _FakeUsersService();
    final notifier = _notifier(users);
    addTearDown(notifier.dispose);

    final load = notifier.load();
    users.pageCalls.single.completer.complete(_page(['a']));
    await load;

    expect(notifier.canSplitByOrganization, isFalse);
    expect(notifier.isChoosingOrganization, isFalse);
    expect(users.organizationCountCalls, isEmpty);
  });
}
