import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Qué falta hacer con cada partido de un evento: así se filtra la lista de partidos, en vez de por los ocho estados.
/// (El contrato lo fija el espacio de trabajo del evento; la lista de partidos lo completa sin quitar valores.)
enum EventMatchGroup {
  all(LocaleKeys.admin_event_matches_groups_all),

  /// Terminó y no tiene resultado: lo que el organizador debe registrar.
  toRecord(LocaleKeys.admin_event_matches_groups_to_record),
  toPlay(LocaleKeys.admin_event_matches_groups_to_play),
  played(LocaleKeys.admin_event_matches_groups_played),
  postponed(LocaleKeys.admin_event_matches_groups_postponed),

  /// Cancelados y suspendidos.
  cancelled(LocaleKeys.admin_event_matches_groups_cancelled);

  const EventMatchGroup(this.labelKey);

  /// La clave de traducción del nombre del grupo.
  final String labelKey;
}
