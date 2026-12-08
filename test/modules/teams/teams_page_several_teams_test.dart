import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/modules/players/data/datasource/players_service.dart';
import 'package:sport_platform/modules/teams/data/datasource/teams_service.dart';
import 'package:sport_platform/modules/players/data/models/player_model.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/modules/teams/presentation/pages/teams_page.dart';
import 'package:sport_platform/modules/teams/data/providers/active_team_notifier.dart';
import 'package:sport_platform/modules/matches/data/datasource/matches_service.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/rankings/data/datasource/player_stats_service.dart';
import 'package:sport_platform/modules/rankings/data/models/player_stats_model.dart';
import 'package:sport_platform/modules/users/data/providers/account_capabilities_notifier.dart';

import '../../support/fake_capabilities.dart';
import '../../support/real_translations.dart';

/// Un jugador puede jugar en varios equipos, uno por organización: la pantalla los ofrece en una fila de fichas (el último
/// al que entró primero), muestra el detalle del elegido y ese equipo pasa a ser el activo de toda la app.
const _tigres = TeamModel(id: 'team-1', name: 'Los Tigres');
const _pumas = TeamModel(id: 'team-2', name: 'Los Pumas');

PlayerModel _member(String name, {bool isCaptain = false}) =>
    PlayerModel(id: name.toLowerCase(), firstName: name, lastName: 'Gómez', email: '${name.toLowerCase()}@email.com', isCaptain: isCaptain);

/// El backend de mentira: Ana es capitana de Los Tigres (el último al que entró) y jugadora de Los Pumas; al abandonar uno
/// se queda con el otro.
class _FakePlayersService extends PlayersService {
  final List<PlayerTeam> _teams;
  final List<({String playerId, String? teamId})> left = [];

  _FakePlayersService({List<PlayerTeam>? teams})
      : _teams = List.of(
          teams ??
              const [
                PlayerTeam(teamId: 'team-1', teamName: 'Los Tigres', isCaptain: true),
                PlayerTeam(teamId: 'team-2', teamName: 'Los Pumas'),
              ],
        );

  @override
  Future<PlayerModel?> getCurrent() async => PlayerModel(
        id: 'ana',
        firstName: 'Ana',
        lastName: 'Pérez',
        email: 'ana@email.com',
        teamId: _teams.isEmpty ? null : _teams.first.teamId,
        teamName: _teams.isEmpty ? null : _teams.first.teamName,
        teams: List.of(_teams),
      );

  @override
  Future<List<PlayerModel>> getByTeamId(String teamId) async => switch (teamId) {
        'team-1' => [_member('Ana', isCaptain: true), _member('Luis')],
        'team-2' => [_member('Ana'), _member('Eva', isCaptain: true)],
        _ => [_member('Ana')],
      };

  @override
  Future<PlayerModel> removeFromTeam(String playerId, {String? teamId}) async {
    left.add((playerId: playerId, teamId: teamId));
    _teams.removeWhere((team) => team.teamId == teamId);
    return (await getCurrent())!;
  }
}

/// Solo conoce Los Tigres y Los Pumas: cualquier otro id es un equipo que ya no existe.
class _FakeTeamsService extends TeamsService {
  @override
  Future<TeamModel?> getById(String id) async => switch (id) {
        'team-1' => _tigres,
        'team-2' => _pumas,
        _ => null,
      };
}

/// El rendimiento lee los partidos y las estadísticas del equipo: aquí no hay ninguno jugado.
class _FakeMatchesService extends MatchesService {
  @override
  Future<List<MatchModel>> getMine() async => const [];
}

class _FakePlayerStatsService extends PlayerStatsService {
  @override
  Future<List<PlayerStatsModel>> getByEvent(String eventId) async => const [];
}

const _menuItem = MenuItemModel(id: 'menu-teams', name: 'Equipo');

Future<void> _openTeamsPage(WidgetTester tester, _FakePlayersService players) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  getIt.registerSingleton<PlayersService>(players);
  getIt.registerSingleton<TeamsService>(_FakeTeamsService());
  getIt.registerSingleton<ActiveTeamNotifier>(ActiveTeamNotifier());
  getIt.registerSingleton<AccountCapabilitiesNotifier>(capabilitiesNotifierOf());
  getIt.registerSingleton<MatchesService>(_FakeMatchesService());
  getIt.registerSingleton<PlayerStatsService>(_FakePlayerStatsService());
  await pumpWithRealTranslations(tester, home: (_) => const TeamsPage(item: _menuItem));
  await tester.pumpAndSettle();
}

Finder _chip(String teamId) => find.byKey(ValueKey('team-chip-$teamId'));

Finder _detail(String teamId) => find.byKey(ValueKey('team-detail-$teamId'));

Future<void> _selectTeam(WidgetTester tester, String teamId) async {
  await tester.tap(_chip(teamId));
  await tester.pumpAndSettle();
}

/// Avanza la pantalla alternando fotogramas con turnos del bucle real. La primera lectura de la pantalla nace en
/// `initState`, que `pumpWithRealTranslations` ejecuta en la zona de tiempo real: una segunda lectura (tras abandonar un
/// equipo) espera lo que esa zona dejó pendiente, y `pumpAndSettle` no le da el turno.
Future<void> _settleAfterReload(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await tester.pumpAndSettle();
}

Future<void> _tapLeaveButton(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, 'Abandonar equipo'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(initRealTranslations);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(getIt.reset);

  testWidgets('quien juega en varios equipos ve una ficha por equipo y el detalle del último al que entró', (tester) async {
    await _openTeamsPage(tester, _FakePlayersService());

    expect(_chip('team-1'), findsOneWidget);
    expect(_chip('team-2'), findsOneWidget);
    expect(find.textContaining('La app muestra la información del equipo que elijas'), findsOneWidget);
    expect(_detail('team-1'), findsOneWidget);
    expect(_detail('team-2'), findsNothing);
    expect(find.text('Luis Gómez'), findsOneWidget);
    expect(find.text('Eva Gómez'), findsNothing);
    // Una sola acción de abandonar: la del equipo elegido.
    expect(find.widgetWithText(TextButton, 'Abandonar equipo'), findsOneWidget);
  });

  testWidgets('la tarjeta del equipo dice quién es su capitán, o que lo es la persona', (tester) async {
    await _openTeamsPage(tester, _FakePlayersService());

    // En Los Tigres la capitana es Ana, la persona de la cuenta.
    expect(find.text('Eres el capitán'), findsOneWidget);
    expect(find.text('2 jugadores'), findsOneWidget);

    await _selectTeam(tester, 'team-2');

    expect(find.text('Capitán: Eva Gómez'), findsOneWidget);
    expect(find.text('Eres el capitán'), findsNothing);
  });

  testWidgets('elegir otra ficha cambia el detalle y el equipo activo de toda la app, que se guarda en el dispositivo', (tester) async {
    await _openTeamsPage(tester, _FakePlayersService());
    final activeTeam = getIt<ActiveTeamNotifier>();
    expect(activeTeam.activeTeamId, 'team-1');

    await _selectTeam(tester, 'team-2');

    expect(_detail('team-2'), findsOneWidget);
    expect(_detail('team-1'), findsNothing);
    expect(find.text('Eva Gómez'), findsOneWidget);
    expect(find.text('Luis Gómez'), findsNothing);
    expect(activeTeam.activeTeamId, 'team-2');
    expect((await SharedPreferences.getInstance()).getString('active_team_id'), 'team-2');
  });

  testWidgets('al volver a abrir la pantalla se ve el equipo que se había elegido', (tester) async {
    SharedPreferences.setMockInitialValues({'active_team_id': 'team-2'});

    await _openTeamsPage(tester, _FakePlayersService());

    expect(_detail('team-2'), findsOneWidget);
    expect(find.text('Eva Gómez'), findsOneWidget);
  });

  testWidgets('un equipo guardado que ya no es suyo se ignora: se ve el último al que entró', (tester) async {
    SharedPreferences.setMockInitialValues({'active_team_id': 'team-que-dejo'});

    await _openTeamsPage(tester, _FakePlayersService());

    expect(_detail('team-1'), findsOneWidget);
  });

  testWidgets('la ficha de un equipo del que es capitán lleva una estrella', (tester) async {
    await _openTeamsPage(tester, _FakePlayersService());
    final captainStar = find.byIcon(Icons.star_rounded);

    expect(find.descendant(of: _chip('team-1'), matching: captainStar), findsOneWidget);
    expect(find.descendant(of: _chip('team-2'), matching: captainStar), findsNothing);
  });

  testWidgets('un lector de pantalla lee la ficha con su equipo y dice que está elegida', (tester) async {
    final semantics = tester.ensureSemantics();
    await _openTeamsPage(tester, _FakePlayersService());

    final selected = tester.getSemantics(_chip('team-1'));
    expect(selected.label, allOf(contains('Los Tigres'), contains('Capitán')));
    expect(selected.flagsCollection.isSelected, Tristate.isTrue);
    semantics.dispose();
  });

  testWidgets('en la plantilla de cada equipo su capitán va primero y la persona se reconoce con «Tú»', (tester) async {
    await _openTeamsPage(tester, _FakePlayersService());
    await _selectTeam(tester, 'team-2');

    // En Los Pumas la capitana es Eva, y va antes que Ana, que es quien mira.
    expect(tester.getTopLeft(find.text('Eva Gómez')).dy, lessThan(tester.getTopLeft(find.text('Ana Gómez (Tú)')).dy));
  });

  testWidgets('«Rendimiento» abre la sección con cómo le va al equipo, sin salir de la pantalla', (tester) async {
    await _openTeamsPage(tester, _FakePlayersService());
    expect(find.text('Plantilla'), findsOneWidget);
    expect(find.text('Rendimiento'), findsOneWidget);

    await tester.tap(find.text('Rendimiento'));
    await _settleAfterReload(tester);

    // Sin partidos jugados: lo explica en vez de dejar la sección vacía, y la plantilla ya no se ve.
    expect(find.text('Sin resultados todavía'), findsOneWidget);
    expect(find.text('Luis Gómez'), findsNothing);
    expect(find.widgetWithText(TextButton, 'Abandonar equipo'), findsNothing);

    await tester.tap(find.text('Plantilla'));
    await tester.pumpAndSettle();
    expect(find.text('Luis Gómez'), findsOneWidget);
  });

  testWidgets('con un solo equipo no hay nada que elegir: sin fichas ni aviso, solo su tarjeta y su plantilla', (tester) async {
    await _openTeamsPage(tester, _FakePlayersService(teams: const [PlayerTeam(teamId: 'team-1', teamName: 'Los Tigres')]));

    expect(_chip('team-1'), findsNothing);
    expect(find.textContaining('La app muestra la información'), findsNothing);
    expect(find.text('Los Tigres'), findsOneWidget);
    expect(find.text('Luis Gómez'), findsOneWidget);
  });

  testWidgets('un equipo que ya no existe se omite y los demás se ven', (tester) async {
    await _openTeamsPage(
      tester,
      _FakePlayersService(
        teams: const [
          PlayerTeam(teamId: 'team-3', teamName: 'Los Fantasmas'),
          PlayerTeam(teamId: 'team-2', teamName: 'Los Pumas'),
        ],
      ),
    );

    expect(find.text('Los Fantasmas'), findsNothing);
    expect(_detail('team-2'), findsOneWidget);
    // Y el equipo activo de la app es uno que sí se ve.
    expect(getIt<ActiveTeamNotifier>().activeTeamId, 'team-2');
    expect(find.text('Aún no tienes un equipo'), findsNothing);
  });

  testWidgets('abandonar saca solo del equipo elegido, y la pantalla sigue con el otro', (tester) async {
    final players = _FakePlayersService();
    await _openTeamsPage(tester, players);
    await _selectTeam(tester, 'team-2');

    await _tapLeaveButton(tester);
    expect(find.text('¿Abandonar Los Pumas?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Abandonar'));
    await _settleAfterReload(tester);

    expect(players.left, [(playerId: 'ana', teamId: 'team-2')]);
    // No queda como quien no tiene equipo: le queda Los Tigres, ya sin fichas, y pasa a ser el activo.
    expect(find.text('Aún no tienes un equipo'), findsNothing);
    expect(_detail('team-1'), findsOneWidget);
    expect(find.text('Los Pumas'), findsNothing);
    expect(_chip('team-1'), findsNothing);
    expect(getIt<ActiveTeamNotifier>().activeTeamId, 'team-1');
  });

  testWidgets('el aviso de la capitanía depende del equipo que se abandona', (tester) async {
    await _openTeamsPage(tester, _FakePlayersService());

    // Capitana de Los Tigres: lo avisa.
    await _tapLeaveButton(tester);
    expect(find.textContaining('También dejarás de ser el capitán.'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    // Jugadora de Los Pumas: no.
    await _selectTeam(tester, 'team-2');
    await _tapLeaveButton(tester);
    expect(find.textContaining('También dejarás de ser el capitán.'), findsNothing);
  });

  testWidgets('si abandona el último equipo que le quedaba, la pantalla queda como la de quien no tiene equipo', (tester) async {
    final players = _FakePlayersService(teams: const [PlayerTeam(teamId: 'team-1', teamName: 'Los Tigres', isCaptain: true)]);
    await _openTeamsPage(tester, players);

    await _tapLeaveButton(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Abandonar'));
    await _settleAfterReload(tester);

    expect(players.left, [(playerId: 'ana', teamId: 'team-1')]);
    expect(find.text('Aún no tienes un equipo'), findsOneWidget);
    expect(getIt<ActiveTeamNotifier>().activeTeamId, isNull);
  });
}
