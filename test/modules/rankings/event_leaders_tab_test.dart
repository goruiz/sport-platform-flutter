import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/modules/rankings/data/datasource/player_stats_service.dart';
import 'package:sport_platform/modules/rankings/data/models/player_stats_model.dart';
import 'package:sport_platform/modules/rankings/presentation/widgets/event_leaders_tab.dart';

import '../../support/real_translations.dart';

class _FakePlayerStatsService extends PlayerStatsService {
  final List<PlayerStatsModel> stats;

  _FakePlayerStatsService(this.stats);

  @override
  Future<List<PlayerStatsModel>> getByEvent(String eventId) async => stats;
}

const _myTeamId = 'mi-equipo';

const _allStats = [
  PlayerStatsModel(playerId: 'ana', playerName: 'Ana Pérez', teamId: _myTeamId, teamName: 'Tigres', goals: 3, matchesPlayed: 8),
  PlayerStatsModel(playerId: 'luis', playerName: 'Luis Soto', teamId: _myTeamId, teamName: 'Tigres', goals: 1),
  PlayerStatsModel(playerId: 'eva', playerName: 'Eva Ruiz', teamId: 'rival', teamName: 'Leones', goals: 5),
  PlayerStatsModel(playerId: 'ivo', playerName: 'Ivo Paz', teamId: 'rival', teamName: 'Leones', goals: 1),
];

Future<void> _openLeaders(
  WidgetTester tester, {
  String? myPlayerId = 'ana',
  String? myTeamId = _myTeamId,
  List<PlayerStatsModel> stats = _allStats,
}) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  getIt.registerSingleton<PlayerStatsService>(_FakePlayerStatsService(stats));
  await pumpWithRealTranslations(
    tester,
    home: (_) => Scaffold(body: EventLeadersTab(eventId: 'liga', myPlayerId: myPlayerId, myTeamId: myTeamId)),
  );
  await _pumpFrames(tester);
}

/// Alterna fotogramas con turnos del bucle real: la lectura nace en `initState` y `pumpAndSettle` no la espera.
Future<void> _pumpFrames(WidgetTester tester, {int frames = 8}) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(initRealTranslations);
  tearDown(getIt.reset);

  testWidgets('quien tiene equipo ve el selector y, por defecto, a todos los jugadores del torneo', (tester) async {
    await _openLeaders(tester);

    expect(find.text('Todo el evento'), findsOneWidget);
    expect(find.text('Mi equipo'), findsOneWidget);
    expect(find.text('Eva Ruiz'), findsOneWidget);
    expect(find.text('Luis Soto'), findsOneWidget);
  });

  testWidgets('los tres primeros van al podio y el resto en la lista con su puesto', (tester) async {
    await _openLeaders(tester);

    // Eva 5, Ana 3, Ivo 1 y Luis 1 (empatan: gana el nombre): el cuarto puesto es de Luis.
    expect(find.text('Eva Ruiz'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Luis Soto'), findsOneWidget);
  });

  testWidgets('dice en qué puesto está el jugador de la cuenta y lo reconoce con «(Tú)»', (tester) async {
    await _openLeaders(tester);

    expect(find.text('Tú estás en el puesto 2'), findsOneWidget);
    expect(find.text('Ana Pérez (Tú)'), findsOneWidget);
    expect(find.text('Luis Soto (Tú)'), findsNothing);
  });

  testWidgets('«Mi equipo» deja solo a los compañeros y ya no dice el puesto', (tester) async {
    await _openLeaders(tester);

    await tester.tap(find.text('Mi equipo'));
    await _pumpFrames(tester);

    expect(find.text('Eva Ruiz'), findsNothing);
    expect(find.text('Luis Soto'), findsOneWidget);
    expect(find.textContaining('Tú estás en el puesto'), findsNothing);
  });

  testWidgets('si su equipo aún no tiene datos, «Mi equipo» lo explica en vez de mostrar otros jugadores', (tester) async {
    await _openLeaders(tester, stats: const [PlayerStatsModel(playerId: 'eva', playerName: 'Eva Ruiz', teamId: 'rival', goals: 5)]);

    await tester.tap(find.text('Mi equipo'));
    await _pumpFrames(tester);

    expect(find.text('Eva Ruiz'), findsNothing);
    expect(find.text('Los jugadores de tu equipo aparecerán cuando se registren goles y tarjetas.'), findsOneWidget);
  });

  testWidgets('quien aún no tiene equipo no ve el selector y sigue viendo a todo el torneo', (tester) async {
    await _openLeaders(tester, myTeamId: null, myPlayerId: null);

    expect(find.text('Mi equipo'), findsNothing);
    expect(find.text('Eva Ruiz'), findsOneWidget);
    expect(find.textContaining('Tú estás en el puesto'), findsNothing);
  });

  testWidgets('las asistencias y las tarjetas cambian el listado', (tester) async {
    await _openLeaders(
      tester,
      stats: const [
        PlayerStatsModel(playerId: 'ana', playerName: 'Ana Pérez', teamId: _myTeamId, goals: 3),
        PlayerStatsModel(playerId: 'eva', playerName: 'Eva Ruiz', teamId: 'rival', assists: 4),
        PlayerStatsModel(playerId: 'ivo', playerName: 'Ivo Paz', teamId: 'rival', yellowCards: 2),
      ],
    );

    await tester.tap(find.text('Asistencias'));
    await _pumpFrames(tester);
    expect(find.text('Eva Ruiz'), findsOneWidget);
    expect(find.text('Ana Pérez (Tú)'), findsNothing);

    await tester.tap(find.text('Tarjetas'));
    await _pumpFrames(tester);
    expect(find.text('Ivo Paz'), findsOneWidget);
    expect(find.text('Eva Ruiz'), findsNothing);
  });
}
