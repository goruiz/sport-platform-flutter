import 'package:sport_platform/modules/admin/shared/domain/organization_groups.dart';

/// Reparte [items] como los verá quien mira. El propietario recibe del backend todo junto y lo ve **separado por
/// administrador**; un administrador de organización ya recibe solo lo suyo, así que para él hay un único grupo (cuya
/// cabecera no se dibuja). Sin registros no hay grupos.
List<OrganizationGroup<T>> groupForViewer<T>({
  required List<T> items,
  required bool isPlatformOwner,
  required String? Function(T item) organizationIdOf,
  required Map<String, String> organizationNames,
}) {
  if (items.isEmpty) return const [];
  if (!isPlatformOwner) return [OrganizationGroup<T>(organizationId: null, organizationName: null, items: items)];
  return groupByOrganization(items: items, organizationIdOf: organizationIdOf, organizationNames: organizationNames);
}
