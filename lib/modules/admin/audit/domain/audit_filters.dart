import 'package:sport_platform/modules/admin/audit/domain/audit_action.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_entity_type.dart';

/// Lo que el filtro `organization` dice para leer solo lo que no tiene organización, es decir, lo del propietario (la palabra
/// del propio backend). El id de una organización acota a ese administrador.
const String platformOrganizationFilter = 'PLATFORM';

/// Con qué se acota la auditoría además de la búsqueda; «sin condición» es null (o vacío en [organization]).
///
/// [organization] solo significa algo para el propietario: un administrador de una organización siempre lee la suya, así
/// que la pantalla no se lo ofrece.
class AuditFilters {
  final AuditEntityType? entityType;
  final AuditAction? action;

  /// Primer y último día incluidos (solo importa la fecha).
  final DateTime? from;
  final DateTime? to;

  /// El id de una organización, [platformOrganizationFilter] para lo del propietario, o vacío para todos los administradores.
  final String organization;

  const AuditFilters({this.entityType, this.action, this.from, this.to, this.organization = ''});

  static const AuditFilters none = AuditFilters();

  // Un `copyWith` con null no distingue «no cambies» de «quítalo»: cada filtro tiene su propio método.
  AuditFilters withEntityType(AuditEntityType? value) =>
      AuditFilters(entityType: value, action: action, from: from, to: to, organization: organization);

  AuditFilters withAction(AuditAction? value) => AuditFilters(entityType: entityType, action: value, from: from, to: to, organization: organization);

  AuditFilters withFrom(DateTime? value) => AuditFilters(entityType: entityType, action: action, from: value, to: to, organization: organization);

  AuditFilters withTo(DateTime? value) => AuditFilters(entityType: entityType, action: action, from: from, to: value, organization: organization);

  AuditFilters withOrganization(String value) => AuditFilters(entityType: entityType, action: action, from: from, to: to, organization: value);

  /// Algún filtro (sin contar la búsqueda) acota la lista.
  bool get isActive => entityType != null || action != null || from != null || to != null || organization.isNotEmpty;
}
