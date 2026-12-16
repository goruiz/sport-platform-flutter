import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_organization_count_model.dart';

/// Cómo lee el propietario a los administradores y a los usuarios de la app: separados por organización o todos juntos.
enum UsersViewMode { byOrganization, all }

/// Lo que dice el parámetro `organization` para leer solo las cuentas que no pertenecen a ninguna organización.
const String platformOrganizationParam = 'PLATFORM';

/// La organización a la que entró el propietario; sin id son las cuentas del propietario.
class UserOrganizationSelection {
  final String? organizationId;

  const UserOrganizationSelection(this.organizationId);

  /// Lo que viaja en `?organization=`: el id de la organización o [platformOrganizationParam].
  String get param => organizationId ?? platformOrganizationParam;

  @override
  bool operator ==(Object other) => other is UserOrganizationSelection && other.organizationId == organizationId;

  @override
  int get hashCode => organizationId.hashCode;
}

/// Una tarjeta del primer paso: una organización (o las cuentas del propietario) y cuántas cuentas tiene.
class UserOrganizationChoice {
  final String? organizationId;

  /// Null para las cuentas del propietario y para una organización cuyo nombre no se pudo leer.
  final String? name;
  final int accounts;

  const UserOrganizationChoice({required this.organizationId, required this.name, required this.accounts});

  bool get isPlatformOwners => organizationId == null;
  bool get hasName => name != null && name!.trim().isNotEmpty;
}

/// Un eslabón de las migas («Todas las organizaciones › Liga Norte»); tocarlo vuelve a ese paso. [selection] null es el primero.
class UserBrowseStep {
  final String label;
  final UserOrganizationSelection? selection;
  final bool isCurrent;

  const UserBrowseStep({required this.label, required this.selection, required this.isCurrent});
}

/// Las tarjetas del primer paso. Sin búsqueda sale una por cada organización, aunque aún no tenga cuentas (ahí se crea la
/// primera); con búsqueda, solo las que tienen alguna coincidencia. Primero las de nombre conocido por nombre, luego las que
/// no se pudo nombrar y al final las cuentas del propietario.
List<UserOrganizationChoice> buildOrganizationChoices({
  required List<UserOrganizationCountModel> counts,
  required Map<String, String> organizationNames,
  required bool isSearching,
}) {
  final accountsById = {for (final count in counts) count.organizationId: count.accounts};
  final ids = <String?>{for (final count in counts) count.organizationId, if (!isSearching) ...organizationNames.keys};
  final choices = [
    for (final id in ids)
      UserOrganizationChoice(organizationId: id, name: id == null ? null : organizationNames[id], accounts: accountsById[id] ?? 0),
  ];
  choices.sort(_compareChoices);
  return choices;
}

int _compareChoices(UserOrganizationChoice a, UserOrganizationChoice b) {
  int rank(UserOrganizationChoice choice) => choice.isPlatformOwners ? 2 : (choice.hasName ? 0 : 1);
  final byRank = rank(a).compareTo(rank(b));
  if (byRank != 0) return byRank;
  return foldForComparison(a.name ?? '').compareTo(foldForComparison(b.name ?? ''));
}

/// Las migas de arriba de la lista: siempre la raíz y, al entrar en una organización, esa organización (donde se está).
List<UserBrowseStep> buildUserBrowseSteps({
  required String rootLabel,
  required UserOrganizationSelection? selection,
  required String selectionLabel,
}) {
  final steps = <(String, UserOrganizationSelection?)>[(rootLabel, null), if (selection != null) (selectionLabel, selection)];
  return [
    for (var index = 0; index < steps.length; index++)
      UserBrowseStep(label: steps[index].$1, selection: steps[index].$2, isCurrent: index == steps.length - 1),
  ];
}
