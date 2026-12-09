import 'package:sport_platform/modules/admin/events/domain/match_phase.dart';
import 'package:sport_platform/modules/admin/events/domain/match_row_action.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

/// Reglas de qué se puede hacer con un partido según su estado. Un estado que la app no conoce ([MatchStatus.unknown]) no
/// restringe nada: el backend es quien decide.

// El backend solo se niega a aplazar un partido completado o suspendido y a suspender uno completado; la lista además oculta
// cada acción donde no tiene sentido (un partido terminado, cancelado o que ya está en ese estado).
const _statusesThatCannotBePostponed = {
  MatchStatus.finished,
  MatchStatus.completed,
  MatchStatus.cancelled,
  MatchStatus.postponed,
  MatchStatus.suspended,
};
const _statusesThatCannotBeSuspended = {MatchStatus.finished, MatchStatus.completed, MatchStatus.cancelled, MatchStatus.suspended};

/// Los únicos que el backend deja reprogramar.
const _statusesThatCanBeRescheduled = {MatchStatus.postponed, MatchStatus.suspended};

/// Un partido en uno de estos no tiene resultado que registrar: no se jugó, o no se jugó completo.
const _statusesWithoutResult = {MatchStatus.postponed, MatchStatus.suspended, MatchStatus.cancelled};

/// Sin jugar todavía: el calendario automático puede reemplazar un partido en uno de estos mientras no tenga resultado.
/// Es la misma regla que `MatchStatus.isPending` del backend: si una cambia, cambia la otra.
const _pendingStatuses = {MatchStatus.scheduled, MatchStatus.postponed, MatchStatus.suspended, MatchStatus.rescheduled};

/// Un partido por jugar: en un estado pendiente y sin resultado.
bool isPendingMatch(MatchModel match) => _pendingStatuses.contains(match.status) && !match.hasScore;

/// Un partido que se jugó (o puede jugarse) tiene resultado; uno aplazado, suspendido o cancelado, no.
bool canHaveResult(MatchStatus status) => !_statusesWithoutResult.contains(status);

/// Las acciones de la fila de un partido en este estado, en orden. Una vez que empezó sus datos quedan fijos, así que «editar»
/// pasa a «cambiar estado»; uno que ya terminó se jugó, así que no se suspende, y uno que empezó no se aplaza. Los goles y
/// tarjetas se registran en un partido que empezó y se jugó.
List<MatchRowAction> availableMatchActions(MatchStatus status, {required bool hasEnded, required bool hasStarted}) => [
      hasStarted ? MatchRowAction.changeStatus : MatchRowAction.edit,
      if (hasStarted && canHaveResult(status)) MatchRowAction.events,
      if (!hasStarted && !hasEnded && !_statusesThatCannotBePostponed.contains(status)) MatchRowAction.postpone,
      if (!hasEnded && !_statusesThatCannotBeSuspended.contains(status)) MatchRowAction.suspend,
      if (_statusesThatCanBeRescheduled.contains(status)) MatchRowAction.reschedule,
      MatchRowAction.delete,
    ];

/// Los estados que ofrece el formulario a un partido en esta fase, más el propio del partido para que guardar pueda conservarlo.
List<MatchStatus> selectableMatchStatuses(MatchPhase phase, MatchStatus current) {
  final choices = phase.selectableStatuses;
  if (current == MatchStatus.unknown || choices.contains(current)) return choices;
  return [...choices, current];
}
