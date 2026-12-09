import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/shared/data/page_result.dart';
import 'package:sport_platform/modules/admin/users/data/datasource/admin_users_service.dart';
import 'package:sport_platform/modules/admin/users/data/datasource/user_roles_service.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/assignable_role_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_counts_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_section.dart';
import 'package:sport_platform/modules/admin/users/presentation/providers/users_notifier.dart';

class _PageCall {
  final UserSection section;
  final int page;
  final String search;
  final Completer<PageResult<AdminUserModel>> completer = Completer();

  _PageCall(this.section, this.page, this.search);
}

/// Un servicio de usuarios que no sale a la red: cada lectura de página queda esperando a que el test la responda.
class _FakeUsersService extends AdminUsersService {
  final List<_PageCall> pageCalls = [];
  final List<String> countSearches = [];
  final List<String> createdEmails = [];

  @override
  Future<PageResult<AdminUserModel>> getPage(UserSection section, {required int page, required int size, required String search}) {
    final call = _PageCall(section, page, search);
    pageCalls.add(call);
    return call.completer.future;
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

class _FakeRolesService extends UserRolesService {
  final Set<String> failingRoleIds;
  final List<String> assigned = [];

  _FakeRolesService({this.failingRoleIds = const {}});

  @override
  Future<List<AssignableRoleModel>> getRoles() async => const [AssignableRoleModel(id: 'r1', name: 'Rol')];

  @override
  Future<void> assign(String userId, String roleId) async {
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
}
