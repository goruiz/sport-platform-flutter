import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';

/// El estado que dicen las fechas de un evento: antes del inicio está por iniciar, hasta su último día activo y después
/// finalizado. Null mientras falte una fecha. Un evento cancelado nunca sale de aquí: solo un administrador lo cancela.
/// Se comparan días, sin la hora.
EventStatus? deriveEventStatus(DateTime? startDate, DateTime? endDate, DateTime today) {
  if (startDate == null || endDate == null) return null;
  final day = _dayOf(today);
  if (day.isBefore(_dayOf(startDate))) return EventStatus.upcoming;
  return day.isAfter(_dayOf(endDate)) ? EventStatus.finished : EventStatus.active;
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// Los estados que un administrador puede elegir al editar un evento, en el orden del selector.
const List<EventStatus> selectableEventStatuses = EventStatus.values;

/// La clave del nombre de un estado.
String eventStatusLabelKey(EventStatus status) => switch (status) {
      EventStatus.upcoming => LocaleKeys.admin_events_status_upcoming,
      EventStatus.active => LocaleKeys.admin_events_status_active,
      EventStatus.finished => LocaleKeys.admin_events_status_finished,
      EventStatus.cancelled => LocaleKeys.admin_events_status_cancelled,
    };

/// Si el estado elegido al editar no coincide con lo que dicen las fechas, el que habría que usar (para ofrecerlo con un
/// toque). Un evento cancelado sigue cancelado: las fechas no lo «des-cancelan».
EventStatus? suggestEventStatus({required EventStatus? chosen, required EventStatus? fromDates}) {
  if (fromDates == null || chosen == fromDates || chosen == EventStatus.cancelled) return null;
  return fromDates;
}
