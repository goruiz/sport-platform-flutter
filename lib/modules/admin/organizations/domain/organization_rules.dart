import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/organizations/data/models/organization_model.dart';
import 'package:sport_platform/modules/admin/organizations/domain/organization_status.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';

/// Los límites de lo que se escribe, repetidos del backend (`@Size`): si uno cambia, cambia el otro.
class OrganizationLimits {
  OrganizationLimits._();

  static const int nameMaxLength = 150;
  static const int descriptionMaxLength = 500;
}

/// Cuántas organizaciones caben en una página de la lista.
const int organizationsPageSize = 10;

/// A qué se puede acotar la lista por estado; [all] es «sin filtro».
enum OrganizationStatusFilter {
  all(null),
  active(OrganizationStatus.active),
  suspended(OrganizationStatus.suspended);

  const OrganizationStatusFilter(this.status);

  final OrganizationStatus? status;
}

/// Lo que mira el filtro de estado: el estado ya interpretado de una organización (null si el backend trae uno desconocido).
OrganizationStatus? statusOf(OrganizationModel organization) => OrganizationStatus.fromApi(organization.status);

/// Las organizaciones que coinciden con [query] (nombre y descripción, sin tildes ni mayúsculas) y con el estado, ordenadas por
/// nombre. Siempre devuelve una lista nueva: ordenar no toca la original.
List<OrganizationModel> filterOrganizations(
  List<OrganizationModel> organizations, {
  String query = '',
  OrganizationStatusFilter status = OrganizationStatusFilter.all,
}) {
  final matching = organizations
      .where((organization) => matchesSearch(query, [organization.name, organization.description]) && _matchesStatus(organization, status))
      .toList();
  matching.sort((a, b) => foldForComparison(a.name).compareTo(foldForComparison(b.name)));
  return matching;
}

bool _matchesStatus(OrganizationModel organization, OrganizationStatusFilter filter) =>
    filter.status == null || statusOf(organization) == filter.status;

/// Cuántas organizaciones da cada estado (con la búsqueda ya aplicada), para el número de sus fichas.
Map<OrganizationStatusFilter, int> countByStatus(List<OrganizationModel> organizations) => {
      for (final filter in OrganizationStatusFilter.values) filter: organizations.where((o) => _matchesStatus(o, filter)).length,
    };

/// Lo que se envía al crear: el alta no admite estado (nace activa) y una descripción vacía va como `null`.
Map<String, dynamic> buildCreateOrganizationRequest({required String name, required String description}) {
  final trimmedDescription = description.trim();
  return {'name': name.trim(), 'description': trimmedDescription.isEmpty ? null : trimmedDescription};
}

/// Lo que se envía al editar. **Siempre van los tres campos**: el update ignora los `null`, así que la descripción se vacía
/// enviando `''`.
Map<String, dynamic> buildUpdateOrganizationRequest({required String name, required String description, required OrganizationStatus status}) =>
    {'name': name.trim(), 'description': description.trim(), 'status': status.apiValue};
