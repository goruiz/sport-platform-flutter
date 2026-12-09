import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Las vistas del campeonato; cuáles existen depende de las etapas del formato del evento.
enum ChampionshipSection {
  tables(LocaleKeys.admin_championship_tabs_tables),
  bracket(LocaleKeys.admin_championship_tabs_bracket),
  rounds(LocaleKeys.admin_championship_tabs_rounds);

  const ChampionshipSection(this.translationKey);

  final String translationKey;
}
