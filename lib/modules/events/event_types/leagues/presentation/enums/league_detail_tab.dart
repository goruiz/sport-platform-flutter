import 'package:sport_platform/core/constants/locale_keys.g.dart';

/// Las pestañas del detalle de un torneo, en el orden en que se ven.
enum LeagueDetailTab {
  summary(LocaleKeys.leagues_detail_tab_summary),
  matches(LocaleKeys.leagues_detail_tab_matches),
  standings(LocaleKeys.rankings_standings),
  leaders(LocaleKeys.leagues_detail_tab_leaders);

  const LeagueDetailTab(this.translationKey);

  final String translationKey;
}
