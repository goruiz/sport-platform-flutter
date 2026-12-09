import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_stats_model.dart';

/// Las cifras del resumen de un equipo, en el orden en que se muestran.
enum TeamStatKey {
  eventsEnrolled(LocaleKeys.admin_teams_stats_figures_events_enrolled, StatusTone.info),
  matchesPlayed(LocaleKeys.admin_teams_stats_figures_matches_played, StatusTone.info),
  wins(LocaleKeys.admin_teams_stats_figures_wins, StatusTone.ok),
  draws(LocaleKeys.admin_teams_stats_figures_draws, StatusTone.mute),
  losses(LocaleKeys.admin_teams_stats_figures_losses, StatusTone.live),
  goalsFor(LocaleKeys.admin_teams_stats_figures_goals_for, StatusTone.ok),
  goalsAgainst(LocaleKeys.admin_teams_stats_figures_goals_against, StatusTone.warn),
  goalDifference(LocaleKeys.admin_teams_stats_figures_goal_difference, StatusTone.info),
  yellowCards(LocaleKeys.admin_teams_stats_figures_yellow_cards, StatusTone.warn),
  redCards(LocaleKeys.admin_teams_stats_figures_red_cards, StatusTone.live),
  fouls(LocaleKeys.admin_teams_stats_figures_fouls, StatusTone.mute);

  const TeamStatKey(this.labelKey, this.tone);

  final String labelKey;
  final StatusTone tone;
}

/// Una cifra del resumen ya formateada (la diferencia de goles lleva su signo).
class TeamStatTile {
  final TeamStatKey key;
  final String value;

  const TeamStatTile(this.key, this.value);
}

/// La diferencia de goles se lee +3 / −2 / 0, para que una negativa no se confunda con un dato que falta.
String formatSignedNumber(int value) {
  if (value > 0) return '+$value';
  return value < 0 ? '−${value.abs()}' : '0';
}

List<TeamStatTile> buildTeamStatTiles(TeamStatsModel stats) => [
      TeamStatTile(TeamStatKey.eventsEnrolled, '${stats.eventsEnrolled}'),
      TeamStatTile(TeamStatKey.matchesPlayed, '${stats.matchesPlayed}'),
      TeamStatTile(TeamStatKey.wins, '${stats.wins}'),
      TeamStatTile(TeamStatKey.draws, '${stats.draws}'),
      TeamStatTile(TeamStatKey.losses, '${stats.losses}'),
      TeamStatTile(TeamStatKey.goalsFor, '${stats.goalsFor}'),
      TeamStatTile(TeamStatKey.goalsAgainst, '${stats.goalsAgainst}'),
      TeamStatTile(TeamStatKey.goalDifference, formatSignedNumber(stats.goalDifference)),
      TeamStatTile(TeamStatKey.yellowCards, '${stats.yellowCards}'),
      TeamStatTile(TeamStatKey.redCards, '${stats.redCards}'),
      TeamStatTile(TeamStatKey.fouls, '${stats.fouls}'),
    ];

/// Un equipo que aún no jugó un partido con resultado: sus cifras están por empezar.
bool hasNoPlayedMatches(TeamStatsModel stats) => stats.matchesPlayed == 0;

/// Cómo terminó un partido jugado para el equipo (`TeamMatchResult` del backend).
enum TeamMatchResult {
  win('WIN', LocaleKeys.admin_teams_stats_matches_result_win, StatusTone.ok),
  draw('DRAW', LocaleKeys.admin_teams_stats_matches_result_draw, StatusTone.mute),
  loss('LOSS', LocaleKeys.admin_teams_stats_matches_result_loss, StatusTone.live);

  const TeamMatchResult(this.apiValue, this.translationKey, this.tone);

  final String apiValue;
  final String translationKey;
  final StatusTone tone;

  static TeamMatchResult? parse(String? value) {
    for (final result in values) {
      if (result.apiValue == value) return result;
    }
    return null;
  }
}

/// De qué lado jugó el equipo (`MatchSide` del backend).
enum TeamMatchSide {
  home('HOME', LocaleKeys.admin_teams_stats_matches_side_home),
  away('AWAY', LocaleKeys.admin_teams_stats_matches_side_away);

  const TeamMatchSide(this.apiValue, this.translationKey);

  final String apiValue;
  final String translationKey;

  static TeamMatchSide? parse(String? value) {
    for (final side in values) {
      if (side.apiValue == value) return side;
    }
    return null;
  }
}

/// Los estados de un partido. La columna es texto libre: uno que no está aquí se muestra tal cual ([parse] da null).
enum TeamMatchStatus {
  scheduled('SCHEDULED', LocaleKeys.admin_teams_stats_matches_status_scheduled),
  inProgress('IN_PROGRESS', LocaleKeys.admin_teams_stats_matches_status_in_progress),
  finished('FINISHED', LocaleKeys.admin_teams_stats_matches_status_finished),
  completed('COMPLETED', LocaleKeys.admin_teams_stats_matches_status_completed),
  cancelled('CANCELLED', LocaleKeys.admin_teams_stats_matches_status_cancelled),
  postponed('POSTPONED', LocaleKeys.admin_teams_stats_matches_status_postponed),
  suspended('SUSPENDED', LocaleKeys.admin_teams_stats_matches_status_suspended),
  rescheduled('RESCHEDULED', LocaleKeys.admin_teams_stats_matches_status_rescheduled);

  const TeamMatchStatus(this.apiValue, this.translationKey);

  final String apiValue;
  final String translationKey;

  static TeamMatchStatus? parse(String? value) {
    for (final status in values) {
      if (status.apiValue == value) return status;
    }
    return null;
  }
}

/// «3 – 1» desde el lado del equipo, o null mientras el partido no tiene resultado.
String? describeTeamScore(TeamMatchHistoryModel match) {
  final goalsFor = match.goalsFor;
  final goalsAgainst = match.goalsAgainst;
  if (goalsFor == null || goalsAgainst == null) return null;
  return '$goalsFor – $goalsAgainst';
}
