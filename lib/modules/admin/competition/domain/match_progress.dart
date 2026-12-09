import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// Qué falta hacer con un partido, desde el punto de vista de quien lo administra (no sus ocho estados).
enum MatchProgress {
  /// Terminó y nadie ha registrado su marcador: es lo que hay que atender.
  awaitingResult(LocaleKeys.admin_competition_progress_awaiting_result, StatusTone.warn),
  inProgress(LocaleKeys.admin_competition_progress_in_progress, StatusTone.live),
  toPlay(LocaleKeys.admin_competition_progress_to_play, StatusTone.info),
  played(LocaleKeys.admin_competition_progress_played, StatusTone.ok),
  onHold(LocaleKeys.admin_competition_progress_on_hold, StatusTone.warn),
  cancelled(LocaleKeys.admin_competition_progress_cancelled, StatusTone.mute);

  const MatchProgress(this.label, this.tone);

  final String label;
  final StatusTone tone;
}

/// Clasifica un partido en un instante [now]. El orden de las reglas importa: lo cancelado y lo aplazado mandan sobre
/// cualquier marcador, y un marcador manda sobre la hora. Se apoya en `endsAt` que calcula el backend; el reloj es el del
/// teléfono, pero quien decide si se puede registrar el resultado es el backend. Debe coincidir con `classifyMatch` del panel web.
MatchProgress classifyMatch(MatchModel match, DateTime now) {
  switch (match.status) {
    case MatchStatus.cancelled:
      return MatchProgress.cancelled;
    case MatchStatus.postponed:
    case MatchStatus.suspended:
      return MatchProgress.onHold;
    default:
      break;
  }
  if (match.hasScore) return MatchProgress.played;
  if (_hasEnded(match, now)) return MatchProgress.awaitingResult;
  if (match.status == MatchStatus.inProgress || !match.matchDate.isAfter(now)) return MatchProgress.inProgress;
  return MatchProgress.toPlay;
}

bool _hasEnded(MatchModel match, DateTime now) {
  if (match.status == MatchStatus.finished || match.status == MatchStatus.completed) return true;
  final endsAt = match.endsAt;
  return endsAt != null && !endsAt.isAfter(now);
}
