import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/courts/data/models/court_availability_model.dart';
import 'package:sport_platform/modules/courts/domain/court_day_bar.dart';

CourtBusySlot _busy(int fromHour, int fromMinute, int toHour, int toMinute) => CourtBusySlot(
      startsAt: DateTime(2026, 11, 28, fromHour, fromMinute),
      endsAt: DateTime(2026, 11, 28, toHour, toMinute),
      matchId: 'match-$fromHour',
    );

CourtAvailabilityModel _availability({String opensAt = '08:00', String closesAt = '22:00', List<CourtBusySlot> busy = const []}) =>
    CourtAvailabilityModel(courtId: 'cancha-1', date: DateTime(2026, 11, 28), opensAt: opensAt, closesAt: closesAt, busySlots: busy);

void main() {
  group('buildDayBarSegments', () {
    test('cada partido es un tramo con su comienzo y su ancho como fracción del horario de atención', () {
      // Un horario de 14 h: un partido de 14:00 a 15:30 empieza a las 6 h (6/14) y dura 1,5 h (1,5/14).
      final segments = buildDayBarSegments(_availability(busy: [_busy(14, 0, 15, 30)]));

      expect(segments, hasLength(1));
      expect(segments.single.start, closeTo(6 / 14, 1e-9));
      expect(segments.single.width, closeTo(1.5 / 14, 1e-9));
    });

    test('sin partidos no hay tramos', () {
      expect(buildDayBarSegments(_availability()), isEmpty);
    });

    test('lo que cae fuera del horario de atención se recorta y lo que queda sin ancho no se dibuja', () {
      final segments = buildDayBarSegments(_availability(busy: [_busy(7, 0, 9, 0), _busy(21, 0, 23, 0), _busy(23, 0, 23, 30)]));

      expect(segments, hasLength(2));
      // El de 07:00 a 09:00 solo cuenta desde la apertura: de 08:00 a 09:00.
      expect(segments.first.start, 0);
      expect(segments.first.width, closeTo(1 / 14, 1e-9));
      // El de 21:00 a 23:00 solo cuenta hasta el cierre.
      expect(segments.last.start, closeTo(13 / 14, 1e-9));
      expect(segments.last.width, closeTo(1 / 14, 1e-9));
    });

    test('un horario sin sentido (cierra antes de abrir) no tiene barra', () {
      expect(buildDayBarSegments(_availability(opensAt: '22:00', closesAt: '08:00', busy: [_busy(14, 0, 15, 0)])), isEmpty);
    });
  });

  group('buildDayBarScaleHours', () {
    test('rotula la apertura, cada cuatro horas y el cierre', () {
      expect(buildDayBarScaleHours('08:00', '22:00'), [8, 12, 16, 20, 22]);
    });

    test('una hora intermedia pegada al cierre se omite para que no se amontonen los números', () {
      expect(buildDayBarScaleHours('08:00', '21:00'), [8, 12, 16, 21]);
    });

    test('sin horario válido no hay escala', () {
      expect(buildDayBarScaleHours('22:00', '08:00'), isEmpty);
    });
  });
}
