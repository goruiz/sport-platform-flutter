import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Las dos secciones de la pantalla Equipo, en el orden en que se ofrecen.
enum TeamSection {
  squad(LocaleKeys.mobile_teams_squad_tab),
  performance(LocaleKeys.mobile_teams_performance_tab);

  const TeamSection(this.translationKey);

  final String translationKey;
}
