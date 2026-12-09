import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Los tipos de registro que audita el backend (`AuditEntityType`). Uno que esta versión de la app no conoce (un backend más
/// nuevo) llega como `null` de [fromApi] y se muestra con su código.
enum AuditEntityType {
  event('EVENT', LocaleKeys.admin_audit_entity_types_event),

  /// La inscripción de un equipo en un evento.
  teamEvent('TEAM_EVENT', LocaleKeys.admin_audit_entity_types_team_event),
  team('TEAM', LocaleKeys.admin_audit_entity_types_team),

  /// Un jugador que entra a un equipo o sale de él.
  teamMember('TEAM_MEMBER', LocaleKeys.admin_audit_entity_types_team_member),
  match('MATCH', LocaleKeys.admin_audit_entity_types_match),

  /// Un gol, una asistencia, una tarjeta, una falta o un cambio de un partido.
  matchEvent('MATCH_EVENT', LocaleKeys.admin_audit_entity_types_match_event),
  category('CATEGORY', LocaleKeys.admin_audit_entity_types_category),
  court('COURT', LocaleKeys.admin_audit_entity_types_court),
  sportComplex('SPORT_COMPLEX', LocaleKeys.admin_audit_entity_types_sport_complex),
  holiday('HOLIDAY', LocaleKeys.admin_audit_entity_types_holiday),
  eventFormat('EVENT_FORMAT', LocaleKeys.admin_audit_entity_types_event_format),
  user('USER', LocaleKeys.admin_audit_entity_types_user),
  organization('ORGANIZATION', LocaleKeys.admin_audit_entity_types_organization);

  const AuditEntityType(this.apiCode, this.translationKey);

  final String apiCode;
  final String translationKey;

  static AuditEntityType? fromApi(String? code) {
    for (final type in values) {
      if (type.apiCode == code) return type;
    }
    return null;
  }
}
