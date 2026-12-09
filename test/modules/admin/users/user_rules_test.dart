import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/assignable_role_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_counts_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_statistics_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_rules.dart';
import 'package:sport_platform/modules/admin/users/domain/user_section.dart';
import 'package:sport_platform/modules/admin/users/domain/user_statistics_rules.dart';

AdminUserModel _user({String id = 'u1', String? first = 'Ana', String? last = 'Pérez', String email = 'ana@correo.com', String? organizationId, DateTime? suspendedAt}) =>
    AdminUserModel(id: id, firstName: first, lastName: last, email: email, organizationId: organizationId, suspendedAt: suspendedAt);

const _ownerRole = AssignableRoleModel(id: 'role-owner', name: 'Propietario', platformOwner: true);
const _adminRole = AssignableRoleModel(id: administratorRoleId, name: 'Administrador');
const _userRole = AssignableRoleModel(id: 'role-user', name: 'Usuario');

void main() {
  group('cómo se nombra una cuenta', () {
    test('une los cuatro nombres que existan', () {
      const user = AdminUserModel(id: 'u', firstName: 'Ana', middleName: 'María', lastName: 'Pérez', secondLastName: ' ', email: 'a@b.c');
      expect(buildUserFullName(user), 'Ana María Pérez');
    });

    test('sin nombre, el aviso usa solo el correo', () {
      final user = _user(first: null, last: null);
      expect(buildUserFullName(user), '');
      expect(buildUserLabel(user), 'ana@correo.com');
      expect(buildUserAvatarName(user), 'ana@correo.com');
    });

    test('con nombre, el aviso añade el correo', () {
      expect(buildUserLabel(_user()), 'Ana Pérez (ana@correo.com)');
    });
  });

  group('suspensión', () {
    test('la fila cambia con la respuesta y conserva sus roles', () {
      final withRole = AdminUserModel(id: 'u1', email: 'a@b.c', roles: const [UserRoleSummary(id: 'r', name: 'Usuario')]);
      final other = _user(id: 'u2');
      final suspendedAt = DateTime(2026, 11, 1);
      final result = applySuspension([withRole, other], _user(id: 'u1', suspendedAt: suspendedAt));
      expect(result.first.isSuspended, isTrue);
      expect(result.first.roles.single.name, 'Usuario');
      expect(result.last.isSuspended, isFalse);
    });

    test('nadie se suspende a sí mismo', () {
      expect(canChangeSuspension(user: _user(id: 'me'), section: UserSection.admins, viewerId: 'me', viewerIsPlatformOwner: true), isFalse);
    });

    test('un administrador de organización no suspende a un propietario, pero el propietario sí', () {
      final owner = _user(id: 'o1');
      expect(canChangeSuspension(user: owner, section: UserSection.owners, viewerId: 'x', viewerIsPlatformOwner: false), isFalse);
      expect(canChangeSuspension(user: owner, section: UserSection.owners, viewerId: 'x', viewerIsPlatformOwner: true), isTrue);
      expect(canChangeSuspension(user: owner, section: UserSection.admins, viewerId: 'x', viewerIsPlatformOwner: false), isTrue);
    });
  });

  group('la página que ya no existe', () {
    test('cae en la última que sí existe', () {
      expect(pageToFallBackTo(requestedPage: 3, returnedRows: 0, totalPages: 3), 2);
    });

    test('sin cuentas vuelve a la primera', () {
      expect(pageToFallBackTo(requestedPage: 2, returnedRows: 0, totalPages: 0), 0);
    });

    test('una página con filas, o la primera vacía, se queda como está', () {
      expect(pageToFallBackTo(requestedPage: 2, returnedRows: 5, totalPages: 3), isNull);
      expect(pageToFallBackTo(requestedPage: 0, returnedRows: 0, totalPages: 0), isNull);
    });
  });

  group('rol con el que arranca una cuenta nueva', () {
    const roles = [_ownerRole, _adminRole, _userRole];

    test('cada pestaña marca el suyo', () {
      expect(initialRoleIdFor(UserSection.owners, roles), 'role-owner');
      expect(initialRoleIdFor(UserSection.admins, roles), administratorRoleId);
      expect(initialRoleIdFor(UserSection.appUsers, roles), isNull);
    });

    test('un rol que no está entre los cargados no se asigna', () {
      expect(initialRoleIdFor(UserSection.admins, const [_userRole]), isNull);
      expect(initialRoleIdFor(UserSection.owners, const [_userRole]), isNull);
    });
  });

  group('cambios de rol', () {
    test('asigna los nuevos y quita, por su asignación, los desmarcados', () {
      const current = [RoleAssignmentModel(id: 'a1', roleId: 'r1'), RoleAssignmentModel(id: 'a2', roleId: 'r2')];
      final plan = planRoleChanges(selectedRoleIds: {'r2', 'r3'}, currentAssignments: current);
      expect(plan.roleIdsToAssign, ['r3']);
      expect(plan.assignmentIdsToRemove, ['a1']);
      expect(plan.totalChanges, 2);
    });

    test('sin cambios no hace nada', () {
      final plan = planRoleChanges(selectedRoleIds: {'r1'}, currentAssignments: const [RoleAssignmentModel(id: 'a1', roleId: 'r1')]);
      expect(plan.totalChanges, 0);
    });

    test('en una cuenta nueva todo lo marcado es una asignación', () {
      final plan = planRoleChanges(selectedRoleIds: {'r1', 'r2'}, currentAssignments: const []);
      expect(plan.roleIdsToAssign, ['r1', 'r2']);
    });
  });

  group('organización', () {
    test('solo la elige el propietario y no para una cuenta de propietario', () {
      const roles = [_ownerRole, _adminRole];
      expect(isOrganizationChoosable(viewerIsPlatformOwner: true, roles: roles, selectedRoleIds: {administratorRoleId}), isTrue);
      expect(isOrganizationChoosable(viewerIsPlatformOwner: true, roles: roles, selectedRoleIds: {'role-owner'}), isFalse);
      expect(isOrganizationChoosable(viewerIsPlatformOwner: false, roles: roles, selectedRoleIds: {administratorRoleId}), isFalse);
    });

    test('avisa de un administrador sin organización, sin impedirlo', () {
      expect(shouldWarnAdministratorWithoutOrganization(organizationChoosable: true, chosenOrganizationId: '', selectedRoleIds: {administratorRoleId}), isTrue);
      expect(shouldWarnAdministratorWithoutOrganization(organizationChoosable: true, chosenOrganizationId: 'org1', selectedRoleIds: {administratorRoleId}), isFalse);
      expect(shouldWarnAdministratorWithoutOrganization(organizationChoosable: true, chosenOrganizationId: '', selectedRoleIds: {'role-user'}), isFalse);
      expect(shouldWarnAdministratorWithoutOrganization(organizationChoosable: false, chosenOrganizationId: '', selectedRoleIds: {administratorRoleId}), isFalse);
    });

    test('«Ninguna» solo se ofrece a una cuenta que no tiene organización', () {
      expect(isNoOrganizationOptionAvailable(null), isTrue);
      expect(isNoOrganizationOptionAvailable(_user()), isTrue);
      expect(isNoOrganizationOptionAvailable(_user(organizationId: 'org1')), isFalse);
    });

    test('solo se mueve la cuenta si la organización elegida es distinta de la actual', () {
      final user = _user(organizationId: 'org1');
      expect(isMovedToAnotherOrganization(user: user, organizationChoosable: true, chosenOrganizationId: 'org2'), isTrue);
      expect(isMovedToAnotherOrganization(user: user, organizationChoosable: true, chosenOrganizationId: 'org1'), isFalse);
      expect(isMovedToAnotherOrganization(user: user, organizationChoosable: true, chosenOrganizationId: ''), isFalse);
      expect(isMovedToAnotherOrganization(user: user, organizationChoosable: false, chosenOrganizationId: 'org2'), isFalse);
    });
  });

  group('lo que se envía al guardar', () {
    const values = UserFormValues(
      firstName: '  Ana   María ',
      middleName: '   ',
      lastName: 'Pérez',
      secondLastName: '',
      username: ' ana ',
      email: ' ana@correo.com ',
      organizationId: 'org1',
    );

    test('normaliza los nombres y manda null en un opcional vacío', () {
      final request = buildCreateUserRequest(values, organizationChoosable: false);
      expect(request['firstName'], 'Ana María');
      expect(request['middleName'], isNull);
      expect(request['secondLastName'], isNull);
      expect(request['username'], 'ana');
      expect(request['email'], 'ana@correo.com');
    });

    test('al crear, solo el propietario manda organización (vacía = null)', () {
      expect(buildCreateUserRequest(values, organizationChoosable: false).containsKey('organizationId'), isFalse);
      expect(buildCreateUserRequest(values, organizationChoosable: true)['organizationId'], 'org1');
      const none = UserFormValues(firstName: 'A', middleName: '', lastName: 'B', secondLastName: '', username: 'u', email: 'a@b.c', organizationId: '');
      final request = buildCreateUserRequest(none, organizationChoosable: true);
      expect(request.containsKey('organizationId'), isTrue);
      expect(request['organizationId'], isNull);
    });

    test('al editar, la organización solo viaja si se mueve la cuenta', () {
      expect(buildUpdateUserRequest(values, moveToOrganization: false).containsKey('organizationId'), isFalse);
      expect(buildUpdateUserRequest(values, moveToOrganization: true)['organizationId'], 'org1');
    });
  });

  group('correo', () {
    test('acepta algo@dominio.ext y rechaza lo demás', () {
      expect(isEmailWellFormed(' ana@correo.com '), isTrue);
      expect(isEmailWellFormed('ana@correo'), isFalse);
      expect(isEmailWellFormed('ana correo.com'), isFalse);
      expect(isEmailWellFormed(''), isFalse);
    });
  });

  group('pestañas', () {
    test('la de propietarios solo existe para el propietario', () {
      expect(UserSection.availableTo(isPlatformOwner: true), UserSection.values);
      expect(UserSection.availableTo(isPlatformOwner: false), [UserSection.admins, UserSection.appUsers]);
    });

    test('cada pestaña lee su número y solo la de la app tiene estadísticas', () {
      const counts = UserCountsModel(owners: 1, admins: 2, appUsers: 3);
      expect([for (final tab in UserSection.values) tab.countIn(counts)], [1, 2, 3]);
      expect([for (final tab in UserSection.values) tab.showsStatistics], [false, false, true]);
      expect(UserSection.appUsers.apiPath, 'regular');
    });
  });

  group('estadísticas', () {
    const totals = PlayerTotalsModel(matchesPlayed: 10, goals: 4, assists: 2, yellowCards: 1, redCards: 0, fouls: 3);

    test('las seis cifras salen en orden: partidos primero', () {
      final tiles = buildStatisticTiles(totals);
      expect(tiles.map((tile) => tile.key), UserStatisticKey.values);
      expect(tiles.map((tile) => tile.value), [10, 4, 2, 1, 0, 3]);
    });

    test('sin ninguna cifra no tiene actividad', () {
      expect(hasNoActivity(totals), isFalse);
      const empty = PlayerTotalsModel(matchesPlayed: 0, goals: 0, assists: 0, yellowCards: 0, redCards: 0, fouls: 0);
      expect(hasNoActivity(empty), isTrue);
    });
  });
}
