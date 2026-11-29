import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/matches/data/models/match_event_model.dart';
import 'package:sport_platform/modules/matches/domain/enums/match_event_type.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';
import 'package:sport_platform/modules/matches/domain/match_rules.dart';
import 'package:sport_platform/shared/enums/match_result.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

import '../../support/builders.dart';

MatchEventModel _eventOf(String teamId, {MatchEventType type = MatchEventType.goal}) =>
    MatchEventModel(id: 'e', matchId: 'm', playerId: 'p', teamId: teamId, type: type, minute: 10);

void main() {
  final today = DateTime(2026, 11, 24, 19, 30);

  group('resultFor: cómo le fue a un equipo (G, E o P)', () {
    test('gana, empata o pierde según su lado del marcador', () {
      final homeWin = matchOf(date: today, status: MatchStatus.finished, homeScore: 3, awayScore: 1);

      expect(resultFor('home', homeWin), MatchResult.win);
      expect(resultFor('away', homeWin), MatchResult.loss);
      expect(resultFor('home', matchOf(date: today, homeScore: 2, awayScore: 2)), MatchResult.draw);
    });

    test('sin marcador, o si el equipo no juega, no hay resultado', () {
      expect(resultFor('home', matchOf(date: today)), isNull);
      expect(resultFor('otro', matchOf(date: today, homeScore: 1, awayScore: 0)), isNull);
    });
  });

  group('matchRowPhaseOf', () {
    test('en juego manda sobre el marcador', () {
      final live = matchOf(date: today, status: MatchStatus.inProgress, homeScore: 1, awayScore: 0);

      expect(matchRowPhaseOf(live), MatchRowPhase.live);
    });

    test('con marcador está terminado y sin él, por jugar', () {
      expect(matchRowPhaseOf(matchOf(date: today, status: MatchStatus.finished, homeScore: 1, awayScore: 0)), MatchRowPhase.finished);
      expect(matchRowPhaseOf(matchOf(date: today)), MatchRowPhase.upcoming);
      expect(matchRowPhaseOf(matchOf(date: today, status: MatchStatus.postponed)), MatchRowPhase.upcoming);
    });
  });

  group('losingSideOf', () {
    test('el que marcó menos pierde y su fila se atenúa', () {
      expect(losingSideOf(matchOf(date: today, homeScore: 3, awayScore: 1)), MatchSide.away);
      expect(losingSideOf(matchOf(date: today, homeScore: 0, awayScore: 2)), MatchSide.home);
    });

    test('un empate o un partido sin marcador no tiene perdedor', () {
      expect(losingSideOf(matchOf(date: today, homeScore: 1, awayScore: 1)), isNull);
      expect(losingSideOf(matchOf(date: today)), isNull);
    });
  });

  group('isMatchToday', () {
    test('solo cuenta el día, no la hora', () {
      expect(isMatchToday(matchOf(date: DateTime(2026, 11, 24, 8)), today), isTrue);
      expect(isMatchToday(matchOf(date: DateTime(2026, 11, 25, 8)), today), isFalse);
    });
  });

  group('MatchCountdown', () {
    test('reparte lo que falta en días, horas y minutos', () {
      final countdown = MatchCountdown.until(DateTime(2026, 11, 28, 15, 45), DateTime(2026, 11, 24, 19, 34));

      expect((countdown.days, countdown.hours, countdown.minutes), (3, 20, 11));
    });

    test('con un día o más se escribe «d h»', () {
      final description = const MatchCountdown(days: 3, hours: 20, minutes: 11).description;

      expect(description.key, LocaleKeys.match_ticket_days_hours);
      expect(description.args, {'days': '3', 'hours': '20'});
    });

    test('con horas se escribe «h min» y con solo minutos, «min»', () {
      final hours = const MatchCountdown(days: 0, hours: 5, minutes: 12).description;
      final minutes = const MatchCountdown(days: 0, hours: 0, minutes: 12).description;

      expect(hours.key, LocaleKeys.match_ticket_hours_minutes);
      expect(hours.args, {'hours': '5', 'minutes': '12'});
      expect(minutes.key, LocaleKeys.match_ticket_minutes);
      expect(minutes.args, {'minutes': '12'});
    });

    test('un partido que ya empezó no falta nada, nunca un número negativo', () {
      final countdown = MatchCountdown.until(DateTime(2026, 11, 24, 18), DateTime(2026, 11, 24, 19));

      expect((countdown.days, countdown.hours, countdown.minutes), (0, 0, 0));
    });

    test('los segundos no cuentan', () {
      final countdown = MatchCountdown.until(DateTime(2026, 11, 24, 20, 0, 59), DateTime(2026, 11, 24, 19));

      expect((countdown.hours, countdown.minutes), (1, 0));
    });
  });

  group('timelineSideOf', () {
    final match = matchOf(date: today);

    test('los eventos del local van a la izquierda y los del visitante a la derecha', () {
      expect(timelineSideOf(_eventOf('home'), match), TimelineSide.home);
      expect(timelineSideOf(_eventOf('away', type: MatchEventType.yellowCard), match), TimelineSide.away);
    });

    test('un equipo que no es el local va a la derecha', () {
      expect(timelineSideOf(_eventOf('otro'), match), TimelineSide.away);
    });
  });
}
