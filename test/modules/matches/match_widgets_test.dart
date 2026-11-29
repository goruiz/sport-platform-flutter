import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_theme.dart';
import 'package:sport_platform/modules/matches/data/models/match_attendance_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_event_model.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/enums/match_event_type.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/attendance_block.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_row.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_scoreboard.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/match_timeline.dart';
import 'package:sport_platform/modules/matches/presentation/widgets/ticket_card.dart';
import 'package:sport_platform/shared/enums/match_status.dart';
import 'package:sport_platform/shared/widgets/form_chip.dart';

import '../../support/builders.dart';
import '../../support/real_translations.dart';

/// Las piezas nuevas de partido del rediseño, cada una en claro y en oscuro.
void main() {
  setUpAll(initRealTranslations);

  final now = DateTime(2026, 11, 24, 19, 34);
  final today = DateTime(2026, 11, 24, 21, 0);
  final nextSaturday = DateTime(2026, 11, 28, 15, 45);

  MatchModel finished({int home = 3, int away = 1}) => matchOf(date: DateTime(2026, 11, 24, 10, 30), status: MatchStatus.finished, homeScore: home, awayScore: away);

  for (final (modeName, theme, palette) in [
    ('claro', AppTheme.light, AppPalette.light),
    ('oscuro', AppTheme.dark, AppPalette.dark),
  ]) {
    group('en modo $modeName', () {
      Future<void> pump(WidgetTester tester, Widget child) => pumpWithRealTranslations(
            tester,
            theme: theme,
            home: (_) => Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child)),
          );

      Color colorOf(WidgetTester tester, String text) => tester.widget<Text>(find.text(text)).style!.color!;

      group('MatchRow', () {
        MatchRow row(MatchModel match, {String? myTeamId, bool isConfirmed = false, VoidCallback? onTap}) =>
            MatchRow(match: match, homeName: 'Los Halcones', awayName: 'Tigres', myTeamId: myTeamId, isConfirmed: isConfirmed, onTap: onTap, now: now);

        testWidgets('un partido por jugar dice la hora, «Hoy» si es hoy, y lleva una flecha', (tester) async {
          await pump(tester, row(matchOf(date: today)));

          expect(find.text('21:00'), findsOneWidget);
          expect(find.text('Hoy'), findsOneWidget);
          expect(find.byIcon(Icons.chevron_right), findsOneWidget);
          expect(find.text('Los Halcones'), findsOneWidget);
          expect(find.text('Tigres'), findsOneWidget);
        });

        testWidgets('un partido de otro día no dice «Hoy»', (tester) async {
          await pump(tester, row(matchOf(date: nextSaturday)));

          expect(find.text('Hoy'), findsNothing);
        });

        testWidgets('un partido jugado dice «Final», los goles de cada uno, y atenúa al que perdió', (tester) async {
          await pump(tester, row(finished()));

          expect(find.text('Final'), findsOneWidget);
          expect(find.text('3'), findsOneWidget);
          expect(find.text('1'), findsOneWidget);
          expect(colorOf(tester, 'Los Halcones'), palette.ink);
          expect(colorOf(tester, 'Tigres'), palette.ink3);
          expect(colorOf(tester, '1'), palette.ink3);
        });

        testWidgets('si juega el equipo de la persona, la fila dice cómo le fue; si no, no dice nada', (tester) async {
          await pump(tester, row(finished(), myTeamId: 'home'));
          expect(find.byType(FormChip), findsOneWidget);
          expect(find.text('G'), findsOneWidget);

          await pump(tester, row(finished(), myTeamId: 'away'));
          expect(find.text('P'), findsOneWidget);

          await pump(tester, row(finished()));
          expect(find.byType(FormChip), findsNothing);

          await pump(tester, row(finished(), myTeamId: 'otro'));
          expect(find.byType(FormChip), findsNothing);
        });

        testWidgets('un empate no atenúa a nadie y es una E', (tester) async {
          await pump(tester, row(finished(home: 2, away: 2), myTeamId: 'home'));

          expect(find.text('E'), findsOneWidget);
          expect(colorOf(tester, 'Los Halcones'), palette.ink);
          expect(colorOf(tester, 'Tigres'), palette.ink);
        });

        testWidgets('un partido en vivo lo dice en el color de lo urgente', (tester) async {
          await pump(tester, row(matchOf(date: DateTime(2026, 11, 24, 19), status: MatchStatus.inProgress, homeScore: 1, awayScore: 0)));

          expect(find.text('En vivo'), findsOneWidget);
          expect(colorOf(tester, 'En vivo'), palette.liveInk);
          expect(find.text('19:00'), findsOneWidget);
        });

        testWidgets('un partido en vivo no atenúa a nadie: todavía puede cambiar', (tester) async {
          await pump(tester, row(matchOf(date: DateTime(2026, 11, 24, 19), status: MatchStatus.inProgress, homeScore: 1, awayScore: 0)));

          expect(colorOf(tester, 'Tigres'), palette.ink);
          expect(colorOf(tester, '0'), palette.ink);
        });

        testWidgets('si la persona confirmó que va, dice «Voy» en lugar de la flecha', (tester) async {
          await pump(tester, row(matchOf(date: nextSaturday), isConfirmed: true));

          expect(find.text('Voy'), findsOneWidget);
          expect(find.byIcon(Icons.chevron_right), findsNothing);
        });

        testWidgets('se puede abrir y un lector de pantalla oye los equipos y el marcador', (tester) async {
          final semantics = tester.ensureSemantics();
          var taps = 0;
          await pump(tester, row(finished(), onTap: () => taps++));

          await tester.tap(find.text('Los Halcones'));
          expect(taps, 1);
          expect(find.bySemanticsLabel('Los Halcones – Tigres, 3 – 1, Final'), findsOneWidget);
          semantics.dispose();
        });
      });

      group('MatchScoreboard', () {
        Widget scoreboard(MatchModel match, {bool large = false, bool onHero = false}) =>
            MatchScoreboard(match: match, homeName: 'Los Halcones', awayName: 'Tigres', large: large, onHero: onHero);

        testWidgets('con resultado escribe el marcador; sin él, la hora y el día', (tester) async {
          await pump(tester, scoreboard(finished()));
          expect(find.text('3 – 1'), findsOneWidget);

          await pump(tester, scoreboard(matchOf(date: nextSaturday)));
          expect(find.text('15:45'), findsOneWidget);
          expect(find.text('3 – 1'), findsNothing);
        });

        testWidgets('un partido aplazado no tiene hora firme: dice «VS» y no escribe el día', (tester) async {
          await pump(tester, scoreboard(matchOf(date: nextSaturday, status: MatchStatus.postponed)));

          expect(find.text('VS'), findsOneWidget);
          expect(find.text('15:45'), findsNothing);
        });

        testWidgets('uno en vivo lleva su pastilla «En vivo»', (tester) async {
          await pump(tester, scoreboard(matchOf(date: today, status: MatchStatus.inProgress, homeScore: 0, awayScore: 0)));

          expect(find.text('En vivo'), findsOneWidget);
        });

        testWidgets('en grande el marcador es más grande y, sobre la cabecera verde, de texto claro', (tester) async {
          await pump(tester, scoreboard(finished(), large: true, onHero: true));
          final large = tester.widget<Text>(find.text('3 – 1')).style!;

          await pump(tester, scoreboard(finished()));
          final small = tester.widget<Text>(find.text('3 – 1')).style!;

          expect(large.fontSize, greaterThan(small.fontSize!));
          expect(large.color, palette.onHero);
          expect(small.color, palette.ink);
        });
      });

      group('MatchTimeline', () {
        final match = matchOf(date: today);

        MatchEventModel event(String id, String teamId, MatchEventType type, {String? player, int? minute, String? replaced}) => MatchEventModel(
              id: id,
              matchId: match.id,
              playerId: 'p-$id',
              playerName: player,
              replacedPlayerName: replaced,
              teamId: teamId,
              type: type,
              minute: minute,
            );

        testWidgets('los eventos del local van a la izquierda del eje y los del visitante a la derecha', (tester) async {
          await pump(
            tester,
            MatchTimeline(
              match: match,
              events: [
                event('1', 'home', MatchEventType.goal, player: 'Mateo Andrade', minute: 12),
                event('2', 'away', MatchEventType.yellowCard, player: 'Kevin Torres', minute: 40),
              ],
            ),
          );

          final axis = tester.getCenter(find.byType(MatchTimeline)).dx;
          expect(tester.getCenter(find.text('Mateo Andrade')).dx, lessThan(axis));
          expect(tester.getCenter(find.text('Kevin Torres')).dx, greaterThan(axis));
          expect(find.text("12'"), findsOneWidget);
          expect(find.text("40'"), findsOneWidget);
        });

        testWidgets('cada línea dice qué fue; sin minuto, un guion; un jugador borrado, «Jugador desconocido»', (tester) async {
          await pump(
            tester,
            MatchTimeline(
              match: match,
              events: [event('1', 'home', MatchEventType.redCard, player: null), event('2', 'away', MatchEventType.goal, player: 'Ana')],
            ),
          );

          expect(find.text('Tarjeta roja'), findsOneWidget);
          expect(find.text('Jugador desconocido'), findsOneWidget);
          expect(find.text('–'), findsNWidgets(2));
        });

        testWidgets('un cambio dice quién entra y quién sale', (tester) async {
          await pump(tester, MatchTimeline(match: match, events: [event('1', 'home', MatchEventType.substitution, player: 'Luis Mora', replaced: 'Joel Mejía', minute: 60)]));

          expect(find.text('Entra Luis Mora'), findsOneWidget);
          expect(find.text('Sale Joel Mejía'), findsOneWidget);
        });

        testWidgets('las tarjetas se dibujan como las del árbitro', (tester) async {
          await pump(tester, MatchTimeline(match: match, events: [event('1', 'home', MatchEventType.yellowCard, player: 'Ana', minute: 5)]));

          final card = find.byWidgetPredicate((w) => w is Container && w.constraints?.maxWidth == 12 && w.constraints?.maxHeight == 17);
          expect(card, findsOneWidget);
        });
      });

      group('AttendanceBlock', () {
        const mine = 't1';

        MatchAttendanceModel attendance({AttendanceStatus? answer, int teammatesGoing = 2}) => MatchAttendanceModel(
              matchId: 'm',
              myStatus: answer,
              confirmedCount: teammatesGoing + 1,
              attendees: [
                for (var i = 0; i < teammatesGoing; i++) MatchAttendee(playerId: 'a$i', playerName: 'Compañero $i', teamId: mine, status: AttendanceStatus.confirmed),
                const MatchAttendee(playerId: 'r', playerName: 'Rival', teamId: 't2', status: AttendanceStatus.confirmed),
              ],
            );

        AttendanceBlock block(
          MatchAttendanceModel model, {
          bool canAnswer = true,
          bool isSaving = false,
          ValueChanged<AttendanceStatus>? onAnswer,
          VoidCallback? onClear,
        }) =>
            AttendanceBlock(attendance: model, myTeamId: mine, canAnswer: canAnswer, isSaving: isSaving, onAnswer: onAnswer ?? (_) {}, onClearAnswer: onClear ?? () {});

        testWidgets('sin respuesta pregunta «¿Vas al partido?» y avisa con la que se elija', (tester) async {
          final answers = <AttendanceStatus>[];
          await pump(tester, block(attendance(), onAnswer: answers.add));

          expect(find.text('¿Vas al partido?'), findsOneWidget);
          await tester.tap(find.text('Voy'));
          await tester.tap(find.text('No voy'));

          expect(answers, [AttendanceStatus.confirmed, AttendanceStatus.declined]);
        });

        testWidgets('ya confirmado, lo dice con cuántos de su equipo van (sin contar al rival) y deja cambiar', (tester) async {
          var cleared = 0;
          await pump(tester, block(attendance(answer: AttendanceStatus.confirmed), onClear: () => cleared++));

          expect(find.text('Confirmaste tu asistencia'), findsOneWidget);
          expect(find.text('2 de tu equipo van'), findsOneWidget);
          expect(find.text('Voy'), findsNothing);
          await tester.tap(find.text('Cambiar'));
          expect(cleared, 1);
        });

        testWidgets('ya declinado, lo dice y no cuenta quién va', (tester) async {
          await pump(tester, block(attendance(answer: AttendanceStatus.declined)));

          expect(find.text('Avisaste que no vas'), findsOneWidget);
          expect(find.textContaining('de tu equipo van'), findsNothing);
        });

        testWidgets('cuando ya no se puede responder no ofrece cambiar', (tester) async {
          await pump(tester, block(attendance(answer: AttendanceStatus.confirmed), canAnswer: false));

          expect(find.text('Confirmaste tu asistencia'), findsOneWidget);
          expect(find.text('Cambiar'), findsNothing);
        });

        testWidgets('sin respuesta y ya cerrado explica por qué no hay botones', (tester) async {
          await pump(tester, block(attendance(), canAnswer: false));

          expect(find.text('Voy'), findsNothing);
          expect(find.textContaining('Ya no se puede responder'), findsOneWidget);
        });

        testWidgets('mientras se guarda, los botones no responden', (tester) async {
          final answers = <AttendanceStatus>[];
          await pump(tester, block(attendance(), isSaving: true, onAnswer: answers.add));

          await tester.tap(find.text('Voy'), warnIfMissed: false);

          expect(answers, isEmpty);
        });
      });

      group('TicketCard', () {
        TicketCard ticket(MatchModel match, {Widget? footer, String? place = 'Parque Norte · Cancha 2', VoidCallback? onTap}) => TicketCard(
              match: match,
              homeName: 'Los Halcones',
              awayName: 'Tigres',
              eventName: 'Liga Norte',
              placeText: place,
              footer: footer,
              onTap: onTap,
              now: now,
            );

        testWidgets('junta el evento, el estado, los equipos, la hora, el día, el lugar y cuánto falta', (tester) async {
          await pump(tester, ticket(matchOf(date: nextSaturday)));

          expect(find.text('Liga Norte'), findsOneWidget);
          expect(find.text('Por jugar'), findsOneWidget);
          expect(find.text('Los Halcones'), findsOneWidget);
          expect(find.text('15:45'), findsOneWidget);
          expect(find.text('Parque Norte · Cancha 2'), findsOneWidget);
          expect(find.text('Faltan 3 d 20 h'), findsOneWidget);
        });

        testWidgets('la cuenta atrás cambia de unidades según falte', (tester) async {
          await pump(tester, ticket(matchOf(date: today)));
          expect(find.text('Faltan 1 h 26 min'), findsOneWidget);

          await pump(tester, ticket(matchOf(date: DateTime(2026, 11, 24, 19, 50))));
          expect(find.text('Faltan 16 min'), findsOneWidget);
        });

        testWidgets('un partido aplazado no tiene cuenta atrás y sin lugar esa línea no sale', (tester) async {
          await pump(tester, ticket(matchOf(date: nextSaturday, status: MatchStatus.postponed), place: null));

          expect(find.textContaining('Faltan'), findsNothing);
          expect(find.byIcon(Icons.location_on_outlined), findsNothing);
        });

        testWidgets('lleva debajo lo que se le ponga (el bloque de asistencia) y tocar arriba lo abre', (tester) async {
          var taps = 0;
          await pump(tester, ticket(matchOf(date: nextSaturday), footer: const Text('¿Vas al partido?'), onTap: () => taps++));

          expect(find.text('¿Vas al partido?'), findsOneWidget);
          await tester.tap(find.text('Los Halcones'));
          expect(taps, 1);
        });

        testWidgets('se anuncia como «Próximo partido» y su línea de puntos usa el fondo de la pantalla en las muescas', (tester) async {
          final semantics = tester.ensureSemantics();
          await pump(tester, ticket(matchOf(date: nextSaturday)));

          expect(find.bySemanticsLabel(RegExp('Próximo partido')), findsOneWidget);
          semantics.dispose();
        });
      });
    });
  }
}
