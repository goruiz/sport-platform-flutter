import 'package:sport_platform/core/network/json_reader.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_action.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_entity_type.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_match_event_kind.dart';

/// Un cambio de la auditoría, como lo responde `GET /audit`. Guarda los códigos tal cual llegan además de lo que la app
/// entiende de ellos: un tipo o una acción nuevos del backend se muestran por su código en vez de fallar.
class AuditEntryModel {
  final String entityTypeCode;
  final String entityId;
  final String actionCode;
  final DateTime occurredAt;

  /// Null cuando la cuenta de quien hizo el cambio ya no existe.
  final String? actorName;

  /// El nombre del registro.
  final String? label;

  /// Dónde está el registro (su evento, equipo o partido).
  final String? context;

  /// El tipo de evento de partido de una línea `MATCH_EVENT`.
  final String? kindCode;

  /// Null en lo del propietario de la plataforma.
  final String? organizationName;

  const AuditEntryModel({
    required this.entityTypeCode,
    required this.entityId,
    required this.actionCode,
    required this.occurredAt,
    this.actorName,
    this.label,
    this.context,
    this.kindCode,
    this.organizationName,
  });

  factory AuditEntryModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'auditoría');
    return AuditEntryModel(
      entityTypeCode: reader.requiredString('entityType'),
      entityId: reader.requiredString('entityId'),
      actionCode: reader.requiredString('action'),
      occurredAt: reader.requiredDateTime('occurredAt'),
      actorName: reader.optionalString('actorName'),
      label: reader.optionalString('label'),
      context: reader.optionalString('context'),
      kindCode: reader.optionalString('kind'),
      organizationName: reader.optionalString('organizationName'),
    );
  }

  AuditEntityType? get entityType => AuditEntityType.fromApi(entityTypeCode);
  AuditAction? get action => AuditAction.fromApi(actionCode);
  AuditMatchEventKind? get kind => AuditMatchEventKind.fromApi(kindCode);

  /// Una misma entidad aparece varias veces (creada y luego cambiada): lo que la distingue es qué pasó y cuándo.
  String get rowKey => '$entityTypeCode|$entityId|$actionCode|${occurredAt.toIso8601String()}';
}
