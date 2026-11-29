import 'package:sport_platform/modules/courts/data/models/court_availability_model.dart';

/// Un tramo ocupado dentro de la barra del día de una cancha: dónde empieza y cuánto ocupa, como fracciones (de 0 a 1) del
/// horario de atención.
class DayBarSegment {
  final double start;
  final double width;

  const DayBarSegment({required this.start, required this.width});
}

/// Los tramos que ocupan los partidos en la barra del día. Lo que cae fuera del horario de atención se recorta y un tramo
/// que quedó sin ancho no se dibuja. Sin horario válido (cierre igual o anterior a la apertura) no hay barra.
List<DayBarSegment> buildDayBarSegments(CourtAvailabilityModel availability) {
  final opens = _minutesOfDay(availability.opensAt);
  final closes = _minutesOfDay(availability.closesAt);
  final total = closes - opens;
  if (total <= 0) return const [];
  final segments = <DayBarSegment>[];
  for (final slot in availability.busySlots) {
    final start = (slot.startsAt.hour * 60 + slot.startsAt.minute - opens).clamp(0, total);
    final end = (slot.endsAt.hour * 60 + slot.endsAt.minute - opens).clamp(0, total);
    if (end > start) segments.add(DayBarSegment(start: start / total, width: (end - start) / total));
  }
  return segments;
}

/// Las horas que rotulan la escala bajo la barra: la de apertura, cada [stepHours] desde ella y la de cierre («08, 12, 16,
/// 20, 22»). Una hora intermedia que quedaría pegada al cierre se omite para que los números no se amontonen.
List<int> buildDayBarScaleHours(String opensAt, String closesAt, {int stepHours = 4}) {
  final firstHour = _minutesOfDay(opensAt) ~/ 60;
  final lastHour = _minutesOfDay(closesAt) ~/ 60;
  if (lastHour <= firstHour) return const [];
  return [
    for (var hour = firstHour; hour < lastHour - 1; hour += stepHours) hour,
    lastHour,
  ];
}

/// Los minutos desde la medianoche de una hora «HH:mm»; 0 si no se entiende.
int _minutesOfDay(String hourAndMinute) {
  final parts = hourAndMinute.split(':');
  if (parts.length < 2) return 0;
  return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
}
