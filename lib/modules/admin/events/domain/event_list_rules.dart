import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/shared/domain/search_filter.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';

/// Los eventos que coinciden con la búsqueda [query] (nombre, descripción y tipo, sin importar tildes ni mayúsculas) y con el
/// estado [status]; sin uno de los dos, ese filtro no se aplica.
List<EventModel> filterEvents(List<EventModel> events, {String query = '', EventStatus? status}) => [
      for (final event in events)
        if (matchesSearch(query, [event.name, event.description, event.eventFormatName]) && (status == null || event.statusType == status)) event,
    ];

/// Cuántos eventos hay de cada estado una vez aplicada la búsqueda (pero no el estado), para que cada ficha de estado
/// anuncie lo que mostraría al tocarla.
class EventStatusCounts {
  final int total;
  final Map<EventStatus, int> byStatus;

  const EventStatusCounts({required this.total, required this.byStatus});

  int of(EventStatus status) => byStatus[status] ?? 0;
}

EventStatusCounts countEventsByStatus(List<EventModel> events, {String query = ''}) {
  final matching = filterEvents(events, query: query);
  final byStatus = {for (final status in EventStatus.values) status: 0};
  for (final event in matching) {
    final status = event.statusType;
    if (status != null) byStatus[status] = byStatus[status]! + 1;
  }
  return EventStatusCounts(total: matching.length, byStatus: byStatus);
}

/// Lo primero que un administrador atiende: lo que corre, luego lo que viene y al final lo que terminó o se canceló.
const List<EventStatus> _statusesByRelevance = [EventStatus.active, EventStatus.upcoming, EventStatus.finished, EventStatus.cancelled];

/// En curso primero, luego los por iniciar (el que empieza antes arriba) y al final los finalizados y cancelados (el más
/// reciente arriba). Un estado desconocido va último y el nombre desempata para que el orden sea estable.
int compareEventsByRelevance(EventModel a, EventModel b) {
  final byRelevance = _relevanceOf(a).compareTo(_relevanceOf(b));
  if (byRelevance != 0) return byRelevance;
  if (a.startDate != b.startDate) {
    return a.statusType == EventStatus.upcoming ? a.startDate.compareTo(b.startDate) : b.startDate.compareTo(a.startDate);
  }
  return foldForComparison(a.name).compareTo(foldForComparison(b.name));
}

int _relevanceOf(EventModel event) {
  final status = event.statusType;
  return status == null ? _statusesByRelevance.length : _statusesByRelevance.indexOf(status);
}

/// Los límites de jugadores por equipo como un texto corto («5 – 11», «≥ 5», «≤ 11»); vacío si no hay ninguno.
String formatPlayersRange(int? min, int? max) {
  if (min != null && max != null) return '$min – $max';
  if (min != null) return '≥ $min';
  return max != null ? '≤ $max' : '';
}
