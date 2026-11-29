import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';

/// Qué parte de un evento ya pasó, de 0 a 1, contando los días desde el primero al último (los dos incluidos). Antes de
/// empezar es 0 y después de terminar, 1.
double eventProgress(EventModel event, DateTime now) {
  final start = DateTime(event.startDate.year, event.startDate.month, event.startDate.day);
  final end = DateTime(event.endDate.year, event.endDate.month, event.endDate.day);
  final today = DateTime(now.year, now.month, now.day);
  if (today.isBefore(start)) return 0;
  if (today.isAfter(end)) return 1;
  final totalDays = end.difference(start).inDays + 1;
  final elapsedDays = today.difference(start).inDays + 1;
  return elapsedDays / totalDays;
}

/// El evento ya empezó y aún no termina.
bool isEventInProgress(EventModel event, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final start = DateTime(event.startDate.year, event.startDate.month, event.startDate.day);
  final end = DateTime(event.endDate.year, event.endDate.month, event.endDate.day);
  return !today.isBefore(start) && !today.isAfter(end);
}
