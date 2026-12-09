import 'package:sport_platform/core/utils/text_folding.dart';

/// Lo que ve el propietario de la plataforma: todo junto, y el panel lo separa por administrador (organización) con el
/// `organizationId` de cada registro. Un registro sin organización es del propietario. Un administrador de organización ya
/// recibe del backend solo lo suyo, así que para él hay un único grupo y no se dibuja su cabecera.
class OrganizationGroup<T> {
  /// Null para lo que no tiene organización (lo del propietario).
  final String? organizationId;
  final String? organizationName;
  final List<T> items;

  const OrganizationGroup({required this.organizationId, required this.organizationName, required this.items});

  bool get isPlatformOwners => organizationId == null;

  /// Se conoce el nombre de la organización (puede faltar si la lista de organizaciones no se pudo leer).
  bool get hasName => organizationName != null && organizationName!.trim().isNotEmpty;
}

/// Agrupa [items] por organización. Orden de los grupos: los de nombre conocido por nombre, luego los de nombre
/// desconocido y, al final, lo del propietario.
List<OrganizationGroup<T>> groupByOrganization<T>({
  required Iterable<T> items,
  required String? Function(T item) organizationIdOf,
  required Map<String, String> organizationNames,
}) {
  final byOrganization = <String?, List<T>>{};
  for (final item in items) {
    byOrganization.putIfAbsent(organizationIdOf(item), () => []).add(item);
  }
  final groups = [
    for (final entry in byOrganization.entries)
      OrganizationGroup<T>(organizationId: entry.key, organizationName: entry.key == null ? null : organizationNames[entry.key], items: entry.value),
  ];
  groups.sort(_compareGroups);
  return groups;
}

int _compareGroups<T>(OrganizationGroup<T> a, OrganizationGroup<T> b) {
  int rank(OrganizationGroup<T> group) => group.isPlatformOwners ? 2 : (group.hasName ? 0 : 1);
  final byRank = rank(a).compareTo(rank(b));
  if (byRank != 0) return byRank;
  return foldForComparison(a.organizationName ?? '').compareTo(foldForComparison(b.organizationName ?? ''));
}
