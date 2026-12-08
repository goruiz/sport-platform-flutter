import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_theme.dart';
import 'package:sport_platform/modules/events/shared/data/models/championship_model.dart';
import 'package:sport_platform/modules/events/shared/presentation/widgets/championship_round_card.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_display_rules.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_row.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_scoreboard.dart';
import 'package:sport_platform/shared/enums/match_status.dart';

import '../../support/builders.dart';
import '../../support/real_translations.dart';

/// Un cruce que terminó empatado y se definió en una tanda de penales: el marcador sigue empatado, los penales se dicen aparte.
void main() {
  setUpAll(initRealTranslations);

  final date = DateTime(2026, 12, 6, 17, 0);
  final now = DateTime(2026, 12, 6, 12, 0);

  MatchModel shootout() => matchOf(
        date: date,
        status: MatchStatus.finished,
        homeScore: 2,
        awayScore: 2,
        homePenaltyScore: 4,
        awayPenaltyScore: 3,
      );

  group('MatchModel: tanda de penales', () {
    const json = {
      'id': 'm1',
      'homeTeamId': 'home',
      'awayTeamId': 'away',
      'matchDate': '2026-12-06T17:00:00',
      'status': 'FINISHED',
      'homeScore': 2,
      'awayScore': 2,
      'createdAt': '2026-11-01T09:00:00',
    };

    test('lee los penales que manda el backend', () {
      final match = MatchModel.fromJson({...json, 'homePenaltyScore': 4, 'awayPenaltyScore': 3});

      expect(match.homePenaltyScore, 4);
      expect(match.awayPenaltyScore, 3);
      expect(match.hasPenaltyShootout, isTrue);
    });

    test('un partido sin penales (el backend manda null) no tiene tanda', () {
      final match = MatchModel.fromJson({...json, 'homePenaltyScore': null, 'awayPenaltyScore': null});

      expect(match.hasPenaltyShootout, isFalse);
      expect(MatchModel.fromJson(json).hasPenaltyShootout, isFalse);
    });

    test('con un solo valor, o sin marcador, tampoco hay tanda que mostrar', () {
      expect(MatchModel.fromJson({...json, 'homePenaltyScore': 4}).hasPenaltyShootout, isFalse);
      final withoutScore = {...json, 'homePenaltyScore': 4, 'awayPenaltyScore': 3}
        ..remove('homeScore')
        ..remove('awayScore');
      expect(MatchModel.fromJson(withoutScore).hasPenaltyShootout, isFalse);
    });

    test('los penales no cambian el marcador: sigue siendo un empate', () {
      expect(shootout().homeScore, shootout().awayScore);
    });

    test('copyWith conserva los penales y deja cambiarlos', () {
      final copy = shootout().copyWith(homePenaltyScore: 5);

      expect(copy.homePenaltyScore, 5);
      expect(copy.awayPenaltyScore, 3);
    });
  });

  group('penaltyShootoutOf', () {
    test('un partido definido en penales dice cuántos metió cada lado', () {
      final description = penaltyShootoutOf(shootout());

      expect(description?.key, LocaleKeys.match_row_penalties);
      expect(description?.args, {'home': '4', 'away': '3'});
    });

    test('un partido sin tanda no tiene nada que decir', () {
      expect(penaltyShootoutOf(matchOf(date: date, status: MatchStatus.finished, homeScore: 1, awayScore: 0)), isNull);
    });
  });

  group('TieModel.penaltyShootout', () {
    LegModel leg({required String home, required String away, int? homePenalties, int? awayPenalties}) => LegModel(
          matchId: 'm-$home',
          homeTeamId: home,
          awayTeamId: away,
          homeScore: 1,
          awayScore: 1,
          homePenaltyScore: homePenalties,
          awayPenaltyScore: awayPenalties,
        );

    test('en un partido único, los penales del local son los del equipo A cuando A juega de local', () {
      final tie = TieModel(
        tieNumber: 1,
        teamAId: 'a',
        teamBId: 'b',
        legs: [leg(home: 'a', away: 'b', homePenalties: 5, awayPenalties: 4)],
      );

      expect(tie.penaltyShootout, (teamA: 5, teamB: 4));
    });

    test('en la vuelta de un cruce de ida y vuelta, el equipo A es el visitante y sus penales se leen del otro lado', () {
      final tie = TieModel(
        tieNumber: 1,
        teamAId: 'a',
        teamBId: 'b',
        legs: [
          leg(home: 'a', away: 'b'),
          leg(home: 'b', away: 'a', homePenalties: 3, awayPenalties: 5),
        ],
      );

      expect(tie.penaltyShootout, (teamA: 5, teamB: 3));
    });

    test('un cruce que no llegó a penales no tiene tanda', () {
      final tie = TieModel(tieNumber: 1, teamAId: 'a', teamBId: 'b', legs: [leg(home: 'a', away: 'b')]);

      expect(tie.penaltyShootout, isNull);
      expect(const TieModel(tieNumber: 2, bye: true).penaltyShootout, isNull);
    });

    test('lee los penales de cada partido del cruce', () {
      final parsed = LegModel.fromJson({
        'matchId': 'm1',
        'homeTeamId': 'a',
        'awayTeamId': 'b',
        'homeScore': 1,
        'awayScore': 1,
        'homePenaltyScore': 4,
        'awayPenaltyScore': 2,
      });

      expect(parsed.hasPenaltyShootout, isTrue);
      expect((parsed.homePenaltyScore, parsed.awayPenaltyScore), (4, 2));
    });
  });

  for (final (modeName, theme) in [('claro', AppTheme.light), ('oscuro', AppTheme.dark)]) {
    group('en modo $modeName', () {
      Future<void> pump(WidgetTester tester, Widget child, {Locale locale = const Locale('es')}) => pumpWithRealTranslations(
            tester,
            theme: theme,
            locale: locale,
            home: (_) => Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child)),
          );

      testWidgets('la fila de un partido definido en penales los escribe entre paréntesis junto a cada marcador', (tester) async {
        await pump(tester, MatchRow(match: shootout(), homeName: 'Los Halcones', awayName: 'Tigres', now: now));

        expect(find.text('(4)'), findsOneWidget);
        expect(find.text('(3)'), findsOneWidget);
        expect(find.text('2'), findsNWidgets(2));
      });

      testWidgets('la fila de un partido sin penales no escribe nada entre paréntesis', (tester) async {
        final match = matchOf(date: date, status: MatchStatus.finished, homeScore: 2, awayScore: 2);
        await pump(tester, MatchRow(match: match, homeName: 'Los Halcones', awayName: 'Tigres', now: now));

        expect(find.textContaining('('), findsNothing);
      });

      testWidgets('el marcador de un partido definido en penales los dice debajo del resultado', (tester) async {
        await pump(tester, MatchScoreboard(match: shootout(), homeName: 'Los Halcones', awayName: 'Tigres', large: true));

        expect(find.text('2 – 2'), findsOneWidget);
        expect(find.text('Penales: 4 – 3'), findsOneWidget);
      });

      testWidgets('el marcador de un partido sin penales no dice nada de penales', (tester) async {
        final match = matchOf(date: date, status: MatchStatus.finished, homeScore: 2, awayScore: 1);
        await pump(tester, MatchScoreboard(match: match, homeName: 'Los Halcones', awayName: 'Tigres', large: true));

        expect(find.textContaining('Penales'), findsNothing);
      });

      for (final (languageCode, expected) in [('en', 'Penalties: 4 – 3'), ('fr', 'Tirs au but : 4 – 3'), ('de', 'Elfmeter: 4 – 3')]) {
        testWidgets('el marcador dice los penales en $languageCode', (tester) async {
          await pump(
            tester,
            MatchScoreboard(match: shootout(), homeName: 'Los Halcones', awayName: 'Tigres', large: true),
            locale: Locale(languageCode),
          );

          expect(find.text(expected), findsOneWidget);
        });
      }

      testWidgets('en un teléfono angosto, con nombres largos y penales de dos cifras, nada se desborda', (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final longShootout = matchOf(
          date: date,
          status: MatchStatus.finished,
          homeScore: 10,
          awayScore: 10,
          homePenaltyScore: 12,
          awayPenaltyScore: 11,
        );

        await pump(
          tester,
          Column(
            children: [
              MatchRow(match: longShootout, homeName: 'Sociedad Deportiva Atlético San Carlos de Pomasqui', awayName: 'Club Deportivo Universitario de Quito', now: now),
              const SizedBox(height: 16),
              MatchScoreboard(match: longShootout, homeName: 'Sociedad Deportiva Atlético San Carlos de Pomasqui', awayName: 'Club Deportivo Universitario de Quito', large: true),
            ],
          ),
          locale: const Locale('de'),
        );

        // Un desborde de una fila o de una columna haría fallar la prueba con su excepción.
        expect(tester.takeException(), isNull);
        expect(find.text('(12)'), findsOneWidget);
        expect(find.text('(11)'), findsOneWidget);
        expect(find.text('Elfmeter: 12 – 11'), findsOneWidget);
      });

      testWidgets('el cruce de una eliminatoria definido en penales los escribe junto a los goles de cada equipo', (tester) async {
        final championship = ChampionshipModel.fromJson(_knockoutWithShootout);

        await pump(tester, ChampionshipRoundCard(round: championship.rounds.single, championship: championship));

        expect(find.text('Tigres'), findsOneWidget);
        expect(find.text('Leones'), findsOneWidget);
        expect(find.text('(5)'), findsOneWidget);
        expect(find.text('(3)'), findsOneWidget);
        // Los goles del cruce siguen empatados: los penales no los cambian.
        expect(find.text('2'), findsNWidgets(2));
      });
    });
  }
}

/// La respuesta de GET /events/{id}/championship de una final que terminó 2 – 2 y se decidió por penales (5 – 3).
const _knockoutWithShootout = <String, dynamic>{
  'eventId': 'event-1',
  'formatName': 'Copa',
  'structure': 'KNOCKOUT',
  'scheduleConfigured': true,
  'groupsDrawn': false,
  'teamsAdvancingPerTable': null,
  'championTeamId': 't1',
  'nextStep': {'action': 'FINISHED', 'pendingMatches': 0, 'registeredTeams': 2, 'requiredTeams': 2},
  'phases': [
    {'phase': 'KNOCKOUT', 'status': 'FINISHED'},
  ],
  'teams': [
    {'teamId': 't1', 'teamName': 'Tigres', 'groupNumber': null, 'seed': 1},
    {'teamId': 't2', 'teamName': 'Leones', 'groupNumber': null, 'seed': 2},
  ],
  'tables': [],
  'rounds': [
    {
      'phase': 'KNOCKOUT',
      'roundNumber': 1,
      'ties': [
        {
          'tieNumber': 1,
          'stage': 'KNOCKOUT',
          'teamAId': 't1',
          'teamBId': 't2',
          'bye': false,
          'teamAGoals': 2,
          'teamBGoals': 2,
          'winnerTeamId': 't1',
          'needsTiebreak': false,
          'legs': [
            {
              'matchId': 'm1',
              'homeTeamId': 't1',
              'awayTeamId': 't2',
              'homeScore': 2,
              'awayScore': 2,
              'homePenaltyScore': 5,
              'awayPenaltyScore': 3,
              'legNumber': 1,
              'matchDate': '2026-12-06T17:00:00',
            },
          ],
        },
      ],
    },
  ],
};
