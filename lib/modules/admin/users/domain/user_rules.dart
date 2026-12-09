import 'package:sport_platform/core/utils/name_rules.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/assignable_role_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_section.dart';

/// Los límites de lo que se escribe en el formulario (los `@Size` del backend) y de la lista.
class UserLimits {
  UserLimits._();

  static const int textMaxLength = 255;

  /// Cuántas cuentas pide cada página. El máximo que acepta el backend es `app.pagination.max-size` (100).
  static const int pageSize = 20;

  /// Lo que se espera tras la última tecla antes de buscar: escribir «garcia lopez» envía una sola petición.
  static const Duration searchPause = Duration(milliseconds: 300);
}

/// El nombre completo; vacío si la cuenta no tiene ningún nombre.
String buildUserFullName(AdminUserModel user) =>
    [user.firstName, user.middleName, user.lastName, user.secondLastName].where((part) => part != null && part.trim().isNotEmpty).join(' ');

/// Cómo nombra un aviso o un diálogo a una cuenta: «Ana Pérez (ana@correo.com)» o solo el correo si no tiene nombre.
String buildUserLabel(AdminUserModel user) {
  final fullName = buildUserFullName(user);
  return fullName.isEmpty ? user.email : '$fullName (${user.email})';
}

/// El nombre que se pinta en el avatar: el completo o, si falta, el correo.
String buildUserAvatarName(AdminUserModel user) {
  final fullName = buildUserFullName(user);
  return fullName.isEmpty ? user.email : fullName;
}

/// La página con la nueva suspensión de una cuenta, para que la fila cambie al instante sin releer la lista.
List<AdminUserModel> applySuspension(List<AdminUserModel> content, AdminUserModel updated) =>
    [for (final user in content) user.id == updated.id ? user.withSuspendedAt(updated.suspendedAt) : user];

/// Si quien mira puede suspender (o reactivar) esa cuenta: nunca la suya, y un administrador de organización tampoco la de
/// un propietario (el backend lo rechaza con `PLATFORM_OWNER_PROTECTED`). Solo la pestaña de propietarios las lista.
bool canChangeSuspension({
  required AdminUserModel user,
  required UserSection section,
  required String? viewerId,
  required bool viewerIsPlatformOwner,
}) {
  if (user.id == viewerId) return false;
  return !(section == UserSection.owners && !viewerIsPlatformOwner);
}

/// La página a la que hay que ir cuando la pedida ya no existe (se borró su última cuenta): la última que sí existe. Null si
/// la pedida sirve (tiene filas, es la primera o no hay una anterior a la que caer).
int? pageToFallBackTo({required int requestedPage, required int returnedRows, required int totalPages}) {
  if (returnedRows > 0) return null;
  final lastPage = totalPages <= 0 ? 0 : totalPages - 1;
  return lastPage < requestedPage ? lastPage : null;
}

/// El rol que arranca marcado en una cuenta nueva de [section], o null si no lo hay entre los [roles] cargados (así no se
/// asigna un rol que no existe).
String? initialRoleIdFor(UserSection section, List<AssignableRoleModel> roles) {
  final wantedId = switch (section.initialRole) {
    UserSectionRole.owner => roles.where((role) => role.platformOwner).firstOrNull?.id,
    UserSectionRole.administrator => administratorRoleId,
    null => null,
  };
  return roles.any((role) => role.id == wantedId) ? wantedId : null;
}

/// Qué roles hay que dar y cuáles quitar (por el id de su asignación): el backend solo asigna y quita de uno en uno, así que
/// la selección se aplica como la diferencia contra lo que la cuenta ya tenía.
class RoleChangePlan {
  final List<String> roleIdsToAssign;
  final List<String> assignmentIdsToRemove;

  const RoleChangePlan({required this.roleIdsToAssign, required this.assignmentIdsToRemove});

  int get totalChanges => roleIdsToAssign.length + assignmentIdsToRemove.length;
}

RoleChangePlan planRoleChanges({required Set<String> selectedRoleIds, required List<RoleAssignmentModel> currentAssignments}) {
  final alreadyAssigned = {for (final assignment in currentAssignments) assignment.roleId};
  return RoleChangePlan(
    roleIdsToAssign: selectedRoleIds.where((roleId) => !alreadyAssigned.contains(roleId)).toList(),
    assignmentIdsToRemove: [for (final assignment in currentAssignments) if (!selectedRoleIds.contains(assignment.roleId)) assignment.id],
  );
}

/// Si el formulario pide una organización: solo la elige el propietario, y no para una cuenta de propietario, que ve todas
/// las organizaciones y por eso no tiene una propia.
bool isOrganizationChoosable({required bool viewerIsPlatformOwner, required List<AssignableRoleModel> roles, required Set<String> selectedRoleIds}) {
  final ownerRoleSelected = roles.any((role) => role.platformOwner && selectedRoleIds.contains(role.id));
  return viewerIsPlatformOwner && !ownerRoleSelected;
}

/// Un administrador sin organización no puede iniciar sesión: se avisa al propietario, sin impedirle guardar.
bool shouldWarnAdministratorWithoutOrganization({required bool organizationChoosable, required String? chosenOrganizationId, required Set<String> selectedRoleIds}) =>
    organizationChoosable && (chosenOrganizationId == null || chosenOrganizationId.isEmpty) && selectedRoleIds.contains(administratorRoleId);

/// «Ninguna» solo tiene sentido en una cuenta que no tiene organización: el backend puede mover una cuenta a otra
/// organización, pero no devolverla a ninguna.
bool isNoOrganizationOptionAvailable(AdminUserModel? userToEdit) => userToEdit?.organizationId == null;

/// Al editar, solo se manda la organización si el propietario eligió una distinta de la que la cuenta ya tiene.
bool isMovedToAnotherOrganization({required AdminUserModel user, required bool organizationChoosable, required String? chosenOrganizationId}) =>
    organizationChoosable && chosenOrganizationId != null && chosenOrganizationId.isNotEmpty && chosenOrganizationId != user.organizationId;

/// Lo que escribió la persona en el formulario.
class UserFormValues {
  final String firstName;
  final String middleName;
  final String lastName;
  final String secondLastName;
  final String username;
  final String email;

  /// Vacío = sin organización.
  final String organizationId;

  const UserFormValues({
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.secondLastName,
    required this.username,
    required this.email,
    required this.organizationId,
  });
}

/// Los cuatro nombres como se guardan (sin espacios en los extremos ni dobles); uno opcional vacío va como null.
Map<String, dynamic> _normalizedNames(UserFormValues values) => {
      'firstName': normalizePersonName(values.firstName),
      'middleName': _nullIfEmpty(normalizePersonName(values.middleName)),
      'lastName': normalizePersonName(values.lastName),
      'secondLastName': _nullIfEmpty(normalizePersonName(values.secondLastName)),
    };

String? _nullIfEmpty(String value) => value.isEmpty ? null : value;

/// El cuerpo de `POST /users`. El propietario manda además su organización (null = cuenta de la plataforma); para un
/// administrador de organización el backend usa siempre la suya y se omite.
Map<String, dynamic> buildCreateUserRequest(UserFormValues values, {required bool organizationChoosable}) => {
      ..._normalizedNames(values),
      'username': values.username.trim(),
      'email': values.email.trim(),
      if (organizationChoosable) 'organizationId': _nullIfEmpty(values.organizationId),
    };

/// El cuerpo de `PUT /users/{id}`: la organización solo viaja si hay que mover la cuenta ([moveToOrganization]).
Map<String, dynamic> buildUpdateUserRequest(UserFormValues values, {required bool moveToOrganization}) => {
      ..._normalizedNames(values),
      'username': values.username.trim(),
      'email': values.email.trim(),
      if (moveToOrganization) 'organizationId': values.organizationId,
    };

/// Un correo con forma de correo (lo mismo que pide el panel web: algo, una arroba y un dominio).
bool isEmailWellFormed(String value) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());
