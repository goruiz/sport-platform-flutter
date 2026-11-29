import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/modules/events/event_types/leagues/data/models/standing_model.dart';
import 'package:sport_platform/modules/events/shared/domain/event_progress.dart';
import 'package:sport_platform/modules/home/domain/home_summaries.dart';

import '../../support/builders.dart';

StandingModel _standing(int position, String teamId, int points, {int played = 8}) => StandingModel(
      position: position,
      teamId: teamId,
      teamName: teamId,
      played: played,
      won: 0,
      drawn: 0,
      lost: 0,
      goalsFor: 0,
      goalsAgainst: 0,
      goalDifference: 0,
      points: points,
    );

void main() {
  group('summarizeStanding', () {
    final table = [_standing(2, 'leones', 16), _standing(1, 'halcones', 19), _standing(3, 'tigres', 13)];

    test('dice el puesto, el total de equipos y cuánto le falta al de arriba', () {
      final summary = summarizeStanding(table, 'leones')!;

      expect(summary.position, 2);
      expect(summary.total, 3);
      expect(summary.points, 16);
      expect(summary.played, 8);
      expect(summary.pointsToPrevious, 3);
      expect(summary.previousPosition, 1);
      expect(summary.isLeader, isFalse);
    });

    test('el que va primero no tiene a nadie por alcanzar', () {
      final summary = summarizeStanding(table, 'halcones')!;

      expect(summary.isLeader, isTrue);
      expect(summary.pointsToPrevious, isNull);
      expect(summary.previousPosition, isNull);
    });

    test('un equipo que no está en la tabla no tiene resumen', () {
      expect(summarizeStanding(table, 'lobos'), isNull);
      expect(summarizeStanding(const [], 'halcones'), isNull);
    });
  });

  group('eventProgress', () {
    final event = eventOf(startDate: DateTime(2026, 11, 1), endDate: DateTime(2026, 11, 10));

    test('antes de empezar es 0 y después de terminar, 1', () {
      expect(eventProgress(event, DateTime(2026, 10, 20)), 0);
      expect(eventProgress(event, DateTime(2026, 12, 1)), 1);
    });

    test('durante el evento cuenta los días desde el primero al último, los dos incluidos', () {
      expect(eventProgress(event, DateTime(2026, 11, 1, 9)), closeTo(0.1, 1e-9));
      expect(eventProgress(event, DateTime(2026, 11, 5, 20)), closeTo(0.5, 1e-9));
      expect(eventProgress(event, DateTime(2026, 11, 10)), 1);
    });

    test('«en curso» es desde el primer día hasta el último, los dos incluidos', () {
      expect(isEventInProgress(event, DateTime(2026, 10, 31, 23)), isFalse);
      expect(isEventInProgress(event, DateTime(2026, 11, 1)), isTrue);
      expect(isEventInProgress(event, DateTime(2026, 11, 10, 23)), isTrue);
      expect(isEventInProgress(event, DateTime(2026, 11, 11)), isFalse);
    });
  });
}
