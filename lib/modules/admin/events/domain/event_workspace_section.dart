import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Las partes del espacio de trabajo de un evento, en el orden en que suele ir el trabajo: quién juega, cuándo y cómo va.
enum EventWorkspaceSection {
  teams(LocaleKeys.admin_events_actions_teams),
  matches(LocaleKeys.admin_events_actions_matches),

  /// Solo existe si el formato del evento tiene reglas (fases, tablas, llave).
  championship(LocaleKeys.admin_events_actions_championship);

  const EventWorkspaceSection(this.labelKey);

  final String labelKey;
}
