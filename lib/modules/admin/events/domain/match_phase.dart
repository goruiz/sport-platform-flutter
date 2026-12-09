import 'package:sport_platform/shared/enums/match_status.dart';

/// En qué momento está un partido, que decide qué puede hacer el administrador con él: antes del saque todo se edita; desde
/// que empezó solo cambia su estado; cuando terminó también se registra su resultado.
enum MatchPhase {
  upcoming,
  inPlay,
  over;

  /// Los estados que el administrador puede elegir en cada fase (el propio del partido siempre se ofrece además). El
  /// backend finaliza el partido solo cuando termina, así que nadie lo elige: «Finalizado» queda en un partido terminado
  /// únicamente para deshacer un estado elegido por error.
  List<MatchStatus> get selectableStatuses => switch (this) {
        MatchPhase.upcoming => const [MatchStatus.scheduled, MatchStatus.postponed, MatchStatus.cancelled],
        MatchPhase.inPlay => const [MatchStatus.inProgress, MatchStatus.suspended, MatchStatus.cancelled],
        MatchPhase.over => const [MatchStatus.finished, MatchStatus.suspended, MatchStatus.cancelled],
      };
}
