import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_statistics_model.dart';

/// Las cifras de un jugador, en el orden en que se muestran.
enum UserStatisticKey {
  matchesPlayed(LocaleKeys.admin_users_statistics_matches_played, StatusTone.mute),
  goals(LocaleKeys.admin_users_statistics_goals, StatusTone.ok),
  assists(LocaleKeys.admin_users_statistics_assists, StatusTone.info),
  yellowCards(LocaleKeys.admin_users_statistics_yellow_cards, StatusTone.warn),
  redCards(LocaleKeys.admin_users_statistics_red_cards, StatusTone.live),
  fouls(LocaleKeys.admin_users_statistics_fouls, StatusTone.mute);

  const UserStatisticKey(this.labelKey, this.tone);

  final String labelKey;
  final StatusTone tone;
}

class UserStatisticTile {
  final UserStatisticKey key;
  final int value;

  const UserStatisticTile({required this.key, required this.value});
}

/// Las seis cifras: primero los partidos y luego lo que hizo en ellos.
List<UserStatisticTile> buildStatisticTiles(PlayerTotalsModel totals) => [
      UserStatisticTile(key: UserStatisticKey.matchesPlayed, value: totals.matchesPlayed),
      UserStatisticTile(key: UserStatisticKey.goals, value: totals.goals),
      UserStatisticTile(key: UserStatisticKey.assists, value: totals.assists),
      UserStatisticTile(key: UserStatisticKey.yellowCards, value: totals.yellowCards),
      UserStatisticTile(key: UserStatisticKey.redCards, value: totals.redCards),
      UserStatisticTile(key: UserStatisticKey.fouls, value: totals.fouls),
    ];

/// Si el jugador todavía no tiene nada registrado: ni partidos, ni goles, ni asistencias, ni tarjetas, ni faltas.
bool hasNoActivity(PlayerTotalsModel totals) => buildStatisticTiles(totals).every((tile) => tile.value == 0);
